extends SceneTree
## Headless check for player movement.
## Run: godot --headless --fixed-fps 60 --path <project> -s res://tests/player_movement_test.gd

var _fails := 0


func _initialize() -> void:
	var scene: Node = load("res://scenes/dev/player_test.tscn").instantiate()
	root.add_child(scene)
	var player: Player = scene.get_node("Player")
	await _frames(2)

	# idle
	_check(player.animation_name() == "idle_down", "starts idle facing down")
	var sprite: AnimatedSprite2D = player.get_node("Sprite")
	_check(sprite.animation == &"idle_down" and sprite.is_playing(), "idle sprite plays")
	_check(sprite.sprite_frames.get_frame_count(&"walk_down") == 6, "walk strip sliced into 6 frames")
	for n in ["idle_down", "idle_up", "idle_side", "walk_down", "walk_up", "walk_side"]:
		_check(sprite.sprite_frames.has_animation(n), "has " + n)
		# new art and the padded legacy sheets must share one frame size so the feet stay put
		_check(sprite.sprite_frames.get_frame_texture(n, 0).get_size() == Vector2(96, 144), n + " frame is 96x144")

	# moves right and faces side
	var start := player.position
	Input.action_press("move_right")
	await _frames(30)
	Input.action_release("move_right")
	_check(player.position.x > start.x + 30.0, "moves right")
	_check(player.animation_name() == "walk_side" or player.animation_name() == "idle_side", "faces side")
	_check(not player.is_flipped(), "right is not flipped")

	# left is mirrored
	Input.action_press("move_left")
	await _frames(5)
	_check(sprite.animation == &"walk_side", "side walk sprite plays")
	_check(sprite.flip_h, "sprite mirrored when facing left")
	Input.action_release("move_left")
	_check(player.is_flipped(), "left is flipped")

	# diagonal is not faster than straight
	player.position = Vector2.ZERO
	await _frames(1)
	Input.action_press("move_down")
	Input.action_press("move_left")
	await _frames(60)
	Input.action_release("move_down")
	Input.action_release("move_left")
	var dist := player.position.length()
	_check(dist < Player.SPEED * 1.05 and dist > Player.SPEED * 0.9, "diagonal speed is normalized (%.1f)" % dist)

	# wall (layer World) blocks the player
	player.position = Vector2.ZERO
	await _frames(1)
	Input.action_press("move_right")
	await _frames(180)
	Input.action_release("move_right")
	_check(player.position.x < 120.0, "wall blocks movement (x=%.1f)" % player.position.x)

	print("RESULT: ", "PASS" if _fails == 0 else "FAIL (%d)" % _fails)
	quit(_fails)


func _frames(n: int) -> void:
	for i in n:
		await physics_frame


func _check(ok: bool, label: String) -> void:
	print(("ok   " if ok else "FAIL ") + label)
	if not ok:
		_fails += 1
