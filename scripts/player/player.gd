class_name Player
extends CharacterBody2D
## Top-down player: movement and light/heavy attacks. Visuals are placeholders until real sprites exist.

enum State { FREE, ATTACK }

const SPEED := 90.0 # px/s on the 640x360 viewport (about 2.8 tiles/s)
const HITBOX_REACH := 22.0
# Starting values; tune by playtest. Timing lives in the attack animations (HIT_SPEC).
const ATTACKS := {
	"light": {"anim": &"attack_light", "damage": 10.0, "posture": 8.0, "knockback": 60.0, "hitstun": 12},
	"heavy": {"anim": &"attack_heavy", "damage": 25.0, "posture": 25.0, "knockback": 140.0, "hitstun": 24},
}

var facing := Vector2.DOWN # always one of the four cardinal directions
var state := State.FREE

var _current_anim := &""

@onready var _marker: Polygon2D = $FacingMarker
@onready var _hitbox: Hitbox = $Hitbox
@onready var _anim: AnimationPlayer = $AnimationPlayer


func _ready() -> void:
	_anim.animation_finished.connect(_on_animation_finished)


func _physics_process(_delta: float) -> void:
	if state == State.ATTACK:
		velocity = Vector2.ZERO # committed to the swing
	else:
		var input := Input.get_vector("move_left", "move_right", "move_up", "move_down")
		velocity = input * SPEED
		move_and_slide()
		if input != Vector2.ZERO:
			facing = _cardinal(input)
		if Input.is_action_just_pressed("attack_light"):
			_attack("light")
		elif Input.is_action_just_pressed("attack_heavy"):
			_attack("heavy")
	_marker.position = Vector2(0, -24) + facing * 14.0


## Animation name for the current state; 4 directions with side mirrored via is_flipped().
func animation_name() -> String:
	var dir := "side" if facing.x != 0.0 else ("up" if facing.y < 0.0 else "down")
	if state == State.ATTACK:
		return "%s_%s" % [_current_anim, dir]
	var motion := "walk" if velocity != Vector2.ZERO else "idle"
	return "%s_%s" % [motion, dir]


func is_flipped() -> bool:
	return facing.x < 0.0


func _attack(kind: String) -> void:
	var a: Dictionary = ATTACKS[kind]
	state = State.ATTACK
	_current_anim = a["anim"]
	_hitbox.damage = a["damage"]
	_hitbox.posture_damage = a["posture"]
	_hitbox.knockback_force = a["knockback"]
	_hitbox.hitstun = a["hitstun"]
	_hitbox.position = Vector2(0, -20) + facing * HITBOX_REACH
	_anim.play(_current_anim)


func _on_animation_finished(_name: StringName) -> void:
	_hitbox.stop()
	state = State.FREE


# Ties on exact diagonals resolve to horizontal.
func _cardinal(v: Vector2) -> Vector2:
	if absf(v.x) >= absf(v.y):
		return Vector2(signf(v.x), 0.0)
	return Vector2(0.0, signf(v.y))
