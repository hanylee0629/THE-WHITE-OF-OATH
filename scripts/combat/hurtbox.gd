class_name Hurtbox
extends Area2D
## The part of a character that can be hit. The owner decides what a hit does.

signal hit_received(hit: HitData)


func receive_hit(hit: HitData) -> void:
	hit_received.emit(hit)


## Animations call this to open and close invincibility windows.
func set_active(active: bool) -> void:
	set_deferred("monitorable", active)
