class_name Boss
extends CharacterBody2D
## Placeholder boss: three attack patterns and a simple second phase at half hp.
## Phase 2 is faster and adds a sweep->slam combo. Numbers are proposals; tune by playing.
## Sprites are drawn in Pixelorama: idle, windup/active frames for each pattern, stagger and death.

signal died
signal hp_changed(value: float, maximum: float)
signal phase_changed(phase: int)
signal posture_changed(value: float, maximum: float)
signal posture_broken

enum State { IDLE, CHASE, WINDUP, ACTIVE, RECOVER, STAGGER, DEAD }

const MAX_HP := 300.0
const MAX_POSTURE := 100.0
const POSTURE_REGEN_PER_SEC := 12.0
const POSTURE_REGEN_DELAY := 120
const SPEED := 45.0
const SIGHT := 220.0
const STAGGER := 120 # frames
const PHASE2_AT := 0.5 # hp fraction
const PHASE2_SPEEDUP := 0.7 # windup/recover multiplier
const HITBOX_Y := -24.0
## windup/active/recover in frames; reach/size place the hitbox; dash is px/s while active.
const PATTERNS := {
	"slam": {"windup": 40, "active": 6, "recover": 40, "damage": 25.0, "posture": 20.0, "reach": 34.0, "size": Vector2(36, 36), "dash": 0.0, "parry": true},
	"sweep": {"windup": 24, "active": 10, "recover": 30, "damage": 15.0, "posture": 12.0, "reach": 26.0, "size": Vector2(64, 28), "dash": 0.0, "parry": true},
	"charge": {"windup": 30, "active": 24, "recover": 50, "damage": 20.0, "posture": 15.0, "reach": 22.0, "size": Vector2(32, 32), "dash": 200.0, "parry": false},
}
const COMBO := ["sweep", "slam"] # phase 2 only

@export var target_path: NodePath

var hp := MAX_HP
var posture := 0.0
var phase := 1
var state := State.IDLE
var rng := RandomNumberGenerator.new()
var current: StringName = &""

var _target: Node2D
var _frames_left := 0
var _posture_idle := 0
var _dir := Vector2.DOWN
var _chain: Array = []
var _spawn := Vector2.ZERO

@onready var _hitbox: Hitbox = $Hitbox
@onready var _hurtbox: Hurtbox = $Hurtbox
@onready var _body: AnimatedSprite2D = $Body
@onready var _shape: CollisionShape2D = $Hitbox/CollisionShape2D


func _ready() -> void:
	add_to_group(&"resettable")
	_spawn = global_position
	_hurtbox.hit_received.connect(_on_hit)
	_target = get_node(target_path) if not target_path.is_empty() else get_tree().get_first_node_in_group(&"player") as Node2D
	_shape.shape = RectangleShape2D.new()


func _physics_process(delta: float) -> void:
	if state == State.DEAD:
		return
	if not is_instance_valid(_target): # the player may be ready after us, or gone
		_target = get_tree().get_first_node_in_group(&"player") as Node2D
	_regen_posture(delta)
	match state:
		State.IDLE:
			if _dist() <= SIGHT:
				state = State.CHASE
		State.CHASE:
			_chase()
		State.WINDUP:
			_tick(State.ACTIVE, PATTERNS[current]["active"], func(): _hitbox.start())
		State.ACTIVE:
			var dash: float = PATTERNS[current]["dash"]
			if dash > 0.0:
				velocity = _dir * dash
				move_and_slide()
			_tick(State.RECOVER, _scaled(PATTERNS[current]["recover"]), func(): _hitbox.stop())
		State.RECOVER:
			_tick(State.CHASE, 0, _next_in_chain)
		State.STAGGER:
			_tick(State.CHASE, 0, func(): _set_posture(0.0))
	if _body.animation != _anim():
		_body.play(_anim())
	_body.modulate = Color(1, 0.6, 0.6) if state == State.STAGGER else Color.WHITE


## Windup and active frames per pattern ("slam_windup", ...); everything else shows idle.
func _anim() -> StringName:
	match state:
		State.WINDUP:
			return StringName(current + "_windup")
		State.ACTIVE:
			return StringName(current + "_active")
		State.STAGGER:
			return &"stagger"
	return &"idle"


## Called by the Player when it parries this boss's attack.
func on_parried(posture_damage: float) -> void:
	_add_posture(posture_damage)


## Starts a pattern now (also used by tests). Aims at the target.
func start_pattern(pattern_name: StringName) -> void:
	current = pattern_name
	var p: Dictionary = PATTERNS[pattern_name]
	if _target:
		_dir = (_target.global_position - global_position).normalized()
	_hitbox.position = Vector2(0, HITBOX_Y) + _dir * p["reach"]
	(_shape.shape as RectangleShape2D).size = p["size"]
	_hitbox.damage = p["damage"]
	_hitbox.posture_damage = p["posture"]
	_hitbox.can_parry = p["parry"]
	state = State.WINDUP
	_frames_left = _scaled(p["windup"])


## Called when the player rests at a checkpoint. A living boss resets to full; a defeated one stays down.
func reset() -> void:
	if state == State.DEAD:
		return
	hp = MAX_HP
	hp_changed.emit(hp, MAX_HP)
	phase = 1
	_set_posture(0.0)
	_chain.clear()
	_hitbox.stop()
	state = State.IDLE
	velocity = Vector2.ZERO
	global_position = _spawn


func _chase() -> void:
	if _target == null:
		return
	var to := _target.global_position - global_position
	var dist := to.length()
	if dist > SIGHT * 1.5:
		state = State.IDLE
		return
	if dist > 90.0:
		start_pattern(&"charge")
		return
	if dist <= 44.0:
		if phase == 2 and rng.randf() < 0.4:
			_chain = COMBO.duplicate()
			_next_in_chain()
		else:
			start_pattern([&"slam", &"sweep"][rng.randi() % 2])
		return
	velocity = to.normalized() * SPEED
	move_and_slide()


func _next_in_chain() -> void:
	if _chain.is_empty():
		return
	start_pattern(StringName(_chain.pop_front()))


func _scaled(frames: int) -> int:
	return maxi(int(frames * (PHASE2_SPEEDUP if phase == 2 else 1.0)), 1)


func _tick(next: State, next_frames: int, on_end: Callable = Callable()) -> void:
	_frames_left -= 1
	if _frames_left > 0:
		return
	state = next
	_frames_left = next_frames
	if on_end.is_valid():
		on_end.call()


func _on_hit(hit: HitData) -> void:
	if state == State.DEAD:
		return
	hp = maxf(hp - hit.damage, 0.0)
	hp_changed.emit(hp, MAX_HP)
	if hp == 0.0:
		_die()
		return
	if phase == 1 and hp <= MAX_HP * PHASE2_AT:
		phase = 2
		phase_changed.emit(phase)
	_add_posture(hit.posture_damage)
	# no hit stun: bosses keep attacking unless the posture breaks


func _add_posture(amount: float) -> void:
	if state == State.DEAD:
		return
	_posture_idle = 0
	_set_posture(minf(posture + amount, MAX_POSTURE))
	if posture >= MAX_POSTURE and state != State.STAGGER:
		_hitbox.stop()
		_chain.clear()
		state = State.STAGGER
		_frames_left = STAGGER
		posture_broken.emit()


func _set_posture(value: float) -> void:
	posture = value
	posture_changed.emit(posture, MAX_POSTURE)


func _regen_posture(delta: float) -> void:
	if state == State.STAGGER or posture <= 0.0:
		return
	_posture_idle += 1
	if _posture_idle > POSTURE_REGEN_DELAY:
		_set_posture(maxf(posture - POSTURE_REGEN_PER_SEC * delta, 0.0))


func _die() -> void:
	state = State.DEAD
	_hitbox.stop()
	_hurtbox.set_active(false)
	collision_layer = 0
	_body.modulate = Color.WHITE
	_body.play(&"death") # holds the last frame, the heap of armor
	died.emit()


func _dist() -> float:
	return INF if _target == null else global_position.distance_to(_target.global_position)
