extends Node2D
## Dev-only target that records hits so attacks can be checked.

var hp := 100.0
var last_hit: HitData
var hit_count := 0


func _ready() -> void:
	$Hurtbox.hit_received.connect(_on_hit)


func _on_hit(hit: HitData) -> void:
	hp -= hit.damage
	last_hit = hit
	hit_count += 1
