class_name Player
extends CharacterBody2D
## Top-down player: movement, light/heavy attacks, and dodge.
## Visuals are placeholders until real sprites exist.

enum State { FREE, ATTACK, DODGE }

const SPEED := 90.0 # px/s on the 640x360 viewport (about 2.8 tiles/s)
const DODGE_SPEED := 180.0
const DODGE_COST := 25.0
const HITBOX_REACH := 22.0
# Starting values; tune by playtest. Timing lives in the animations (HIT_SPEC).
const ATTACKS := {
	"light": {"anim": &"attack_light", "damage": 10.0, "posture": 8.0, "knockback": 60.0, "hitstun": 12, "stamina": 15.0},
	"heavy": {"anim": &"attack_heavy", "damage": 25.0, "posture": 25.0, "knockback": 140.0, "hitstun": 24, "stamina": 30.0},
}

var facing := Vector2.DOWN # always one of the four cardinal directions
var state := State.FREE

var _current_anim := &""
var _dodge_dir := Vector2.ZERO
var _dodge_moving := false

@onready var stamina: Stamina = $Stamina
@onready var _marker: Polygon2D = $FacingMarker
@onready var _hitbox: Hitbox = $Hitbox
@onready var _hurtbox: Hurtbox = $Hurtbox
@onready var _anim: AnimationPlayer = $AnimationPlayer


func _ready() -> void:
	_anim.animation_finished.connect(_on_animation_finished)


func _physics_process(_delta: float) -> void:
	match state:
		State.ATTACK:
			velocity = Vector2.ZERO # committed to the swing
		State.DODGE:
			velocity = _dodge_dir * DODGE_SPEED if _dodge_moving else Vector2.ZERO
			move_and_slide()
		State.FREE:
			var input := Input.get_vector("move_left", "move_right", "move_up", "move_down")
			velocity = input * SPEED
			move_and_slide()
			if input != Vector2.ZERO:
				facing = _cardinal(input)
			# Presses while exhausted are dropped, not buffered.
			if stamina.can_act():
				if Input.is_action_just_pressed("dodge"):
					_dodge(input)
				elif Input.is_action_just_pressed("attack_light"):
					_attack("light")
				elif Input.is_action_just_pressed("attack_heavy"):
					_attack("heavy")
	_marker.position = Vector2(0, -24) + facing * 14.0


## Animation name for the current state; 4 directions with side mirrored via is_flipped().
func animation_name() -> String:
	var dir := "side" if facing.x != 0.0 else ("up" if facing.y < 0.0 else "down")
	if state != State.FREE:
		return "%s_%s" % [_current_anim, dir]
	var motion := "walk" if velocity != Vector2.ZERO else "idle"
	return "%s_%s" % [motion, dir]


func is_flipped() -> bool:
	return facing.x < 0.0


## Called by the dodge animation to start and stop the roll's movement.
func set_dodge_motion(moving: bool) -> void:
	_dodge_moving = moving


func _attack(kind: String) -> void:
	var a: Dictionary = ATTACKS[kind]
	stamina.spend(a["stamina"])
	state = State.ATTACK
	_current_anim = a["anim"]
	_hitbox.damage = a["damage"]
	_hitbox.posture_damage = a["posture"]
	_hitbox.knockback_force = a["knockback"]
	_hitbox.hitstun = a["hitstun"]
	_hitbox.position = Vector2(0, -20) + facing * HITBOX_REACH
	_anim.play(_current_anim)


# Rolls toward the input; with no input, steps back from the facing direction.
func _dodge(input: Vector2) -> void:
	_dodge_dir = input.normalized() if input != Vector2.ZERO else -facing
	stamina.spend(DODGE_COST)
	state = State.DODGE
	_current_anim = &"dodge"
	_anim.play(_current_anim)


func _on_animation_finished(_name: StringName) -> void:
	_hitbox.stop()
	_hurtbox.set_active(true)
	_dodge_moving = false
	state = State.FREE


# Ties on exact diagonals resolve to horizontal.
func _cardinal(v: Vector2) -> Vector2:
	if absf(v.x) >= absf(v.y):
		return Vector2(signf(v.x), 0.0)
	return Vector2(0.0, signf(v.y))
