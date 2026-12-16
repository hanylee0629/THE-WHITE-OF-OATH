class_name Enemy
extends CharacterBody2D
## Basic melee enemy: idle -> chase -> windup -> attack -> recover, with hit stun,
## a posture gauge, and death. All numbers are proposals; tune by playing.
## Placeholder polygon body: real sprites are drawn in Pixelorama later.

signal died
signal posture_changed(value: float, maximum: float)
signal posture_broken

enum State { IDLE, CHASE, WINDUP, ATTACK, RECOVER, HIT, STAGGER, DEAD }

const MAX_HP := 60.0
const MAX_POSTURE := 60.0
const POSTURE_REGEN_PER_SEC := 15.0
const POSTURE_REGEN_DELAY := 90 # frames after the last posture damage
const SPEED := 50.0
const SIGHT := 140.0
const ATTACK_RANGE := 30.0
const WINDUP := 24 # frames
const ACTIVE := 6
const RECOVER := 30
const STAGGER := 90 # frames vulnerable after the posture breaks
const HITBOX_Y := -20.0

@export var target_path: NodePath

var hp := MAX_HP
var posture := 0.0
var state := State.IDLE
var _target: Node2D
var _frames_left := 0
var _posture_idle := 0
var _knockback := Vector2.ZERO
var _spawn := Vector2.ZERO
var _layer := 0

@onready var _hitbox: Hitbox = $Hitbox
@onready var _hurtbox: Hurtbox = $Hurtbox
@onready var _body: AnimatedSprite2D = $Body
var _bar_fill: ColorRect


func _ready() -> void:
	add_to_group(&"resettable")
	_spawn = global_position
	_layer = collision_layer
	_hurtbox.hit_received.connect(_on_hit)
	_make_posture_bar()
	if not target_path.is_empty():
		_target = get_node(target_path)
	else:
		_target = get_tree().get_first_node_in_group(&"player") as Node2D


func _anim() -> StringName:
	match state:
		State.CHASE:
			return &"walk"
		State.WINDUP:
			return &"windup"
		State.ATTACK:
			return &"strike"
		State.HIT:
			return &"hit"
		State.STAGGER:
			return &"stagger"
	return &"idle"


func _physics_process(_delta: float) -> void:
	if state == State.DEAD:
		return
	if not is_instance_valid(_target): # the player may be ready after us, or gone
		_target = get_tree().get_first_node_in_group(&"player") as Node2D
	_regen_posture(_delta)
	match state:
		State.IDLE:
			if _dist() <= SIGHT:
				state = State.CHASE
		State.CHASE:
			_chase()
		State.WINDUP:
			_tick(State.ATTACK, ACTIVE, func(): _hitbox.start())
		State.ATTACK:
			_tick(State.RECOVER, RECOVER, func(): _hitbox.stop())
		State.RECOVER:
			_tick(State.CHASE, 0)
		State.HIT:
			velocity = _knockback
			_knockback = _knockback.move_toward(Vector2.ZERO, 600.0 * _delta)
			move_and_slide()
			_tick(State.CHASE, 0)
		State.STAGGER:
			_tick(State.CHASE, 0, func(): _set_posture(0.0))
	if _body.animation != _anim():
		_body.play(_anim()) # replaying a finished one-shot would restart it
	_body.modulate = Color(1, 0.6, 0.6) if state == State.STAGGER else Color.WHITE


## Called by the Player when it parries this enemy's attack.
func on_parried(posture_damage: float) -> void:
	_add_posture(posture_damage)


## Called when the player rests at a checkpoint: back to full health at the spawn point.
func reset() -> void:
	hp = MAX_HP
	_set_posture(0.0)
	state = State.IDLE
	velocity = Vector2.ZERO
	global_position = _spawn
	collision_layer = _layer
	_hurtbox.set_active(true)
	_hitbox.stop()
	_body.modulate = Color.WHITE


func _chase() -> void:
	if _target == null:
		return
	var to := _target.global_position - global_position
	if to.length() <= ATTACK_RANGE:
		velocity = Vector2.ZERO
		_aim(to)
		state = State.WINDUP
		_frames_left = WINDUP
		return
	if to.length() > SIGHT * 1.5: # lost the player
		state = State.IDLE
		return
	velocity = to.normalized() * SPEED
	move_and_slide()


## Counts down the current state's frames, then moves on; `on_end` runs at the switch.
func _tick(next: State, next_frames: int, on_end: Callable = Callable()) -> void:
	_frames_left -= 1
	if _frames_left > 0:
		return
	state = next
	_frames_left = next_frames
	if on_end.is_valid():
		on_end.call()


func _aim(to: Vector2) -> void:
	var dir := to.normalized()
	_hitbox.position = Vector2(0, HITBOX_Y) + dir * 20.0


func _on_hit(hit: HitData) -> void:
	if state == State.DEAD:
		return
	hp = maxf(hp - hit.damage, 0.0)
	if hp == 0.0:
		_die()
		return
	_hitbox.stop()
	_add_posture(hit.posture_damage)
	if state == State.STAGGER:
		return # already vulnerable: stays staggered, no extra stun
	state = State.HIT
	_frames_left = maxi(hit.hitstun, 1)
	_knockback = hit.knockback


func _add_posture(amount: float) -> void:
	if state == State.DEAD:
		return
	_posture_idle = 0
	_set_posture(minf(posture + amount, MAX_POSTURE))
	if posture >= MAX_POSTURE and state != State.STAGGER:
		_hitbox.stop()
		state = State.STAGGER
		_frames_left = STAGGER
		posture_broken.emit()


func _make_posture_bar() -> void:
	var back := ColorRect.new()
	back.color = Color("1a1311")
	back.position = Vector2(-13, -50)
	back.size = Vector2(26, 4)
	back.visible = false
	add_child(back)
	_bar_fill = ColorRect.new()
	_bar_fill.color = Color("e0792a")
	_bar_fill.position = Vector2(1, 1)
	_bar_fill.size = Vector2(0, 2)
	back.add_child(_bar_fill)


func _set_posture(value: float) -> void:
	posture = value
	_bar_fill.size.x = 24.0 * posture / MAX_POSTURE
	_bar_fill.get_parent().visible = posture > 0.0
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
	_body.play(&"death")
	died.emit()


func _dist() -> float:
	return INF if _target == null else global_position.distance_to(_target.global_position)
