class_name Player
extends CharacterBody2D
## Top-down player: movement, attacks, dodge, stamina, taking hits, death, and respawn.
## Visuals are placeholders until real sprites exist.

signal hp_changed(value: float, maximum: float)
signal died
signal respawned
signal parried(hit: HitData)

enum State { FREE, ATTACK, DODGE, HIT, DEAD, PARRY }

const MAX_HP := 100.0
const SPEED := 90.0 # px/s on the 640x360 viewport (about 2.8 tiles/s)
const DODGE_SPEED := 180.0
const DODGE_COST := 25.0
const PARRY_COST := 15.0
const PARRY_HITSTOP_SECONDS := 0.07 # placeholder, tune by feel
const PARRY_HITSTOP_SCALE := 0.05
const PARRY_POSTURE_DAMAGE := 30.0 # sent to the parried attacker's on_parried()
const HITBOX_REACH := 30.0
const HITBOX_Y := -30.0 # hitbox center height above the feet
const BUFFER_FRAMES := 9 # about 0.15s a press is remembered during another action; placeholder, tune by feel
const ACTIONS := [&"dodge", &"parry", &"attack_light", &"attack_heavy"] # same-frame priority
const RESPAWN_DELAY := 120 # physics frames between death and respawn
const CELL := Vector2i(96, 144) # sprite frame size, feet at (48,100) (docs/SPRITE_SPEC.md)
# Strips: frames across, directions down (down, up, side). Rows not drawn yet fall back to down.
const SHEETS := {
	"idle": {"path": "res://assets/sprites/player/player_idle.png", "frames": 4, "fps": 4.0},
	"walk": {"path": "res://assets/sprites/player/player_walk.png", "frames": 6, "fps": 10.0},
	# fps 60 with durations in game frames, so the sprite lasts as long as the 0.4s animation
	"attack_light": {"path": "res://assets/sprites/player/player_attack_light.png", "frames": 5, "fps": 60.0,
			"durations": [3, 3, 3, 3, 12], "loop": false},
	# 36 game frames = the 0.6s animation: 15 windup, 9 active (hitbox 15-24), 12 recovery
	"attack_heavy": {"path": "res://assets/sprites/player/player_attack_heavy.png", "frames": 7, "fps": 60.0,
			"durations": [4, 5, 6, 3, 3, 3, 12], "loop": false},
	# 24 game frames = the 0.4s animation: crouch, then tumble while invincible (3-15), then recover
	"dodge": {"path": "res://assets/sprites/player/player_dodge.png", "frames": 5, "fps": 60.0,
			"durations": [3, 5, 5, 5, 6], "loop": false},
	# 24 game frames = the 0.4s animation: raise (0-3), hold the guard during the parry window (3-12), lower
	"parry": {"path": "res://assets/sprites/player/player_parry.png", "frames": 3, "fps": 60.0,
			"durations": [3, 9, 12], "loop": false},
	# hit holds its last frame until the stagger ends (stagger length varies per attack)
	"hit": {"path": "res://assets/sprites/player/player_hit.png", "frames": 2, "fps": 60.0,
			"durations": [4, 8], "loop": false},
	# 120 game frames = RESPAWN_DELAY, then stays on the last frame; one row, other directions use it
	"death": {"path": "res://assets/sprites/player/player_death.png", "frames": 6, "fps": 60.0,
			"durations": [8, 12, 12, 12, 16, 60], "loop": false},
}
const DIRS := ["down", "up", "side"]
# Starting values; tune by playtest. Timing lives in the animations (HIT_SPEC).
const ATTACKS := {
	"light": {"anim": &"attack_light", "damage": 10.0, "posture": 8.0, "knockback": 60.0, "hitstun": 12, "stamina": 15.0},
	"heavy": {"anim": &"attack_heavy", "damage": 25.0, "posture": 25.0, "knockback": 140.0, "hitstun": 24, "stamina": 30.0},
}

var facing := Vector2.DOWN # always one of the four cardinal directions
var state := State.FREE
var hp := MAX_HP
var respawn_position := Vector2.ZERO

var _current_anim := &""
var _dodge_dir := Vector2.ZERO
var _dodge_moving := false
var _parry_active := false
var _knockback := Vector2.ZERO
var _hitstun_total := 1
var _hitstun_left := 0
var _dead_left := 0
var _buffered := &""
var _buffer_left := 0

@onready var stamina: Stamina = $Stamina
var _hitstops := 0
@onready var _sprite: AnimatedSprite2D = $Sprite
@onready var _marker: Polygon2D = $FacingMarker
@onready var _hitbox: Hitbox = $Hitbox
@onready var _hurtbox: Hurtbox = $Hurtbox
@onready var _anim: AnimationPlayer = $AnimationPlayer


func _ready() -> void:
	add_to_group(&"player")
	respawn_position = global_position
	_sprite.sprite_frames = _build_frames()
	_sprite.play(&"idle_down")
	_anim.animation_finished.connect(_on_animation_finished)
	_hurtbox.hit_received.connect(_on_hit)
	parried.connect(_spawn_spark)
	parried.connect(_hitstop)


func _physics_process(_delta: float) -> void:
	if state != State.DEAD:
		_read_buffer()
	match state:
		State.ATTACK, State.PARRY:
			velocity = Vector2.ZERO # committed to the swing or parry
		State.DODGE:
			velocity = _dodge_dir * DODGE_SPEED if _dodge_moving else Vector2.ZERO
			move_and_slide()
		State.HIT:
			velocity = _knockback * (float(_hitstun_left) / _hitstun_total) # fades out
			move_and_slide()
			_hitstun_left -= 1
			if _hitstun_left <= 0:
				state = State.FREE
		State.DEAD:
			velocity = Vector2.ZERO
			_dead_left -= 1
			if _dead_left <= 0:
				_respawn()
		State.FREE:
			var input := Input.get_vector("move_left", "move_right", "move_up", "move_down")
			velocity = input * SPEED
			move_and_slide()
			if input != Vector2.ZERO:
				facing = _cardinal(input)
			var action := _buffered
			_buffered = &""
			# Presses while exhausted are dropped, not kept for later.
			if action != &"" and stamina.can_act():
				match action:
					&"dodge": _dodge(input)
					&"parry": _parry()
					&"attack_light": _attack("light")
					&"attack_heavy": _attack("heavy")
	_marker.position = Vector2(0, -32) + facing * 14.0
	_update_sprite()


## Remembers the latest action press for BUFFER_FRAMES so a press just before an action ends still counts.
func _read_buffer() -> void:
	for a in ACTIONS:
		if Input.is_action_just_pressed(a):
			_buffered = a
			_buffer_left = BUFFER_FRAMES
			return
	_buffer_left -= 1
	if _buffer_left <= 0:
		_buffered = &""


## Animation name for the current state; 4 directions with side mirrored via is_flipped().
func animation_name() -> String:
	if state != State.FREE:
		return "%s_%s" % [_current_anim, _dir()]
	var motion := "walk" if velocity != Vector2.ZERO else "idle"
	return "%s_%s" % [motion, _dir()]


func is_flipped() -> bool:
	return facing.x < 0.0


func _dir() -> String:
	return "side" if facing.x != 0.0 else ("up" if facing.y < 0.0 else "down")


# Slices the strips into "<motion>_<dir>" animations.
func _build_frames() -> SpriteFrames:
	var sf := SpriteFrames.new()
	sf.remove_animation(&"default")
	for motion in SHEETS:
		var s: Dictionary = SHEETS[motion]
		var tex: Texture2D = load(s["path"])
		for row in tex.get_height() / CELL.y:
			var n := "%s_%s" % [motion, DIRS[row]]
			sf.add_animation(n)
			sf.set_animation_speed(n, s["fps"])
			sf.set_animation_loop(n, s.get("loop", true))
			for i in s["frames"]:
				var f := AtlasTexture.new()
				f.atlas = tex
				f.region = Rect2(i * CELL.x, row * CELL.y, CELL.x, CELL.y)
				sf.add_frame(n, f, s["durations"][i] if s.has("durations") else 1.0)
	return sf


# A missing direction falls back to down (death is drawn down only); a state with no art shows idle.
func _update_sprite() -> void:
	var n := animation_name()
	if not _sprite.sprite_frames.has_animation(n):
		n = n.get_slice("_", 0) + "_down"
		if not _sprite.sprite_frames.has_animation(n):
			n = "idle_" + _dir()
	if _sprite.animation != n:
		_sprite.play(n)
	_sprite.flip_h = is_flipped()


## Called by the dodge animation to start and stop the roll's movement.
func set_dodge_motion(moving: bool) -> void:
	_dodge_moving = moving


## Called by the parry animation to open and close the parry window.
func set_parry_window(active: bool) -> void:
	_parry_active = active


## Called by a checkpoint: makes it the respawn point and restores hp and stamina.
func rest_at(point: Vector2) -> void:
	respawn_position = point
	_restore()


func _restore() -> void:
	hp = MAX_HP
	stamina.refill()
	hp_changed.emit(hp, MAX_HP)


func _attack(kind: String) -> void:
	var a: Dictionary = ATTACKS[kind]
	stamina.spend(a["stamina"])
	state = State.ATTACK
	_current_anim = a["anim"]
	_hitbox.damage = a["damage"]
	_hitbox.posture_damage = a["posture"]
	_hitbox.knockback_force = a["knockback"]
	_hitbox.hitstun = a["hitstun"]
	_hitbox.position = Vector2(0, HITBOX_Y) + facing * HITBOX_REACH
	_anim.play(_current_anim)


# Rolls toward the input; with no input, steps back from the facing direction.
func _dodge(input: Vector2) -> void:
	_dodge_dir = input.normalized() if input != Vector2.ZERO else -facing
	stamina.spend(DODGE_COST)
	state = State.DODGE
	_current_anim = &"dodge"
	_anim.play(_current_anim)


func _parry() -> void:
	stamina.spend(PARRY_COST)
	state = State.PARRY
	_current_anim = &"parry"
	_anim.play(_current_anim)


## Freezes the game briefly on a parry; the timer ignores time_scale so it always ends.
## Overlapping hitstops count up so only the last one to end restores time.
func _hitstop(_hit: HitData) -> void:
	_hitstops += 1
	Engine.time_scale = PARRY_HITSTOP_SCALE
	await get_tree().create_timer(PARRY_HITSTOP_SECONDS, true, false, true).timeout
	_hitstops -= 1
	if _hitstops == 0:
		Engine.time_scale = 1.0


# Leaving the tree mid-hitstop would otherwise leave the whole game slowed.
func _exit_tree() -> void:
	if _hitstops > 0:
		_hitstops = 0
		Engine.time_scale = 1.0


## A short burst where the blades meet, 5 frames x 2 game frames, removed when done.
func _spawn_spark(_hit: HitData) -> void:
	var tex: Texture2D = load("res://assets/sprites/effects/parry_spark.png")
	var sf := SpriteFrames.new()
	sf.remove_animation(&"default")
	sf.add_animation(&"spark")
	sf.set_animation_speed(&"spark", 60.0)
	sf.set_animation_loop(&"spark", false)
	for i in 5:
		var f := AtlasTexture.new()
		f.atlas = tex
		f.region = Rect2(i * 64, 0, 64, 64)
		sf.add_frame(&"spark", f, 2.0)
	var spark := AnimatedSprite2D.new()
	spark.name = "ParrySpark"
	spark.sprite_frames = sf
	spark.position = Vector2(0, HITBOX_Y) + facing * HITBOX_REACH
	spark.z_index = 1
	spark.animation_finished.connect(spark.queue_free)
	add_child(spark)
	spark.play(&"spark")


func _on_hit(hit: HitData) -> void:
	if state == State.DEAD:
		return
	if _parry_active and hit.can_parry:
		parried.emit(hit)
		# The attacker decides what a parry does to it (posture damage, stagger).
		if hit.attacker and hit.attacker.has_method("on_parried"):
			hit.attacker.on_parried(PARRY_POSTURE_DAMAGE)
		return
	hp = maxf(hp - hit.damage, 0.0)
	hp_changed.emit(hp, MAX_HP)
	_interrupt()
	if hp == 0.0:
		_die()
		return
	state = State.HIT
	_current_anim = &"hit"
	_knockback = hit.knockback
	_hitstun_total = maxi(hit.hitstun, 1)
	_hitstun_left = _hitstun_total


func _die() -> void:
	state = State.DEAD
	_current_anim = &"death"
	_hurtbox.set_active(false)
	_dead_left = RESPAWN_DELAY
	_buffered = &""
	died.emit()


func _respawn() -> void:
	global_position = respawn_position
	facing = Vector2.DOWN
	_restore()
	_hurtbox.set_active(true)
	state = State.FREE
	respawned.emit()


# Cancels whatever the player was doing when a hit lands.
func _interrupt() -> void:
	_anim.stop()
	_hitbox.stop()
	_hurtbox.set_active(true)
	_dodge_moving = false
	_parry_active = false


func _on_animation_finished(_name: StringName) -> void:
	_hitbox.stop()
	_hurtbox.set_active(true)
	_dodge_moving = false
	_parry_active = false
	state = State.FREE


# Ties on exact diagonals resolve to horizontal.
func _cardinal(v: Vector2) -> Vector2:
	if absf(v.x) >= absf(v.y):
		return Vector2(signf(v.x), 0.0)
	return Vector2(0.0, signf(v.y))
