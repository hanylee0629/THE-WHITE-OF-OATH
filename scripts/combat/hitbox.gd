class_name Hitbox
extends Area2D
## Attack volume. Animations call start() and stop() on the active frames.
## Each start() lets every Hurtbox be hit at most once.

@export var damage := 10.0
@export var posture_damage := 10.0
@export var knockback_force := 60.0
@export var hitstun := 12
@export var can_parry := true

var _hit: Array[Hurtbox] = []


func _ready() -> void:
	monitoring = false
	area_entered.connect(_on_area_entered)


func start() -> void:
	_hit.clear()
	set_deferred("monitoring", true)


func stop() -> void:
	set_deferred("monitoring", false)


func _on_area_entered(area: Area2D) -> void:
	var hurtbox := area as Hurtbox
	if hurtbox == null or hurtbox in _hit:
		return
	_hit.append(hurtbox)
	var attacker := owner as Node2D
	var hit := HitData.new()
	hit.damage = damage
	hit.posture_damage = posture_damage
	hit.hitstun = hitstun
	hit.can_parry = can_parry
	hit.attacker = attacker
	var origin := attacker.global_position if attacker else global_position
	hit.knockback = (hurtbox.global_position - origin).normalized() * knockback_force
	hurtbox.receive_hit(hit)
