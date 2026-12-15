class_name Player
extends CharacterBody2D
## Top-down player movement. Visuals are placeholders until real sprites exist.

const SPEED := 90.0 # px/s on the 640x360 viewport (about 2.8 tiles/s)

var facing := Vector2.DOWN # always one of the four cardinal directions

@onready var _marker: Polygon2D = $FacingMarker


func _physics_process(_delta: float) -> void:
	var input := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = input * SPEED
	move_and_slide()
	if input != Vector2.ZERO:
		facing = _cardinal(input)
	_marker.position = Vector2(0, -24) + facing * 14.0


## Animation name for the current state; 4 directions with side mirrored via is_flipped().
func animation_name() -> String:
	var state := "walk" if velocity != Vector2.ZERO else "idle"
	var dir := "side" if facing.x != 0.0 else ("up" if facing.y < 0.0 else "down")
	return "%s_%s" % [state, dir]


func is_flipped() -> bool:
	return facing.x < 0.0


# Ties on exact diagonals resolve to horizontal.
func _cardinal(v: Vector2) -> Vector2:
	if absf(v.x) >= absf(v.y):
		return Vector2(signf(v.x), 0.0)
	return Vector2(0.0, signf(v.y))
