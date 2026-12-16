class_name Checkpoint
extends Area2D
## Rest point. Standing in range and pressing interact sets the respawn point
## and restores hp and stamina. Resting also calls reset() on every node in the "resettable" group
## (enemies respawn; a defeated boss stays down).

signal rested(player: Player)

var _player: Player


func _ready() -> void:
	body_entered.connect(func(b): if b is Player: _player = b)
	body_exited.connect(func(b): if b == _player: _player = null)


func _physics_process(_delta: float) -> void:
	if _player and _player.state == Player.State.FREE and Input.is_action_just_pressed("interact"):
		_player.rest_at(global_position)
		rested.emit(_player)
		get_tree().call_group(&"resettable", "reset")
