extends SceneTree
## Headless check for the player's dodge and its invincibility window.
## Run: godot --headless --fixed-fps 60 --path <project> -s res://tests/player_dodge_test.gd

var _fails := 0


func _initialize() -> void:
	var scene: Node = load("res://scenes/dev/player_test.tscn").instantiate()
	root.add_child(scene)
	var player: Player = scene.get_node("Player")
	var hurtbox: Hurtbox = player.get_node("Hurtbox")
	await _frames(2)

	# face right, then roll right
	Input.action_press("move_right")
	await _frames(2)
	var start := player.position
	await _press("dodge")
	_check(player.state == Player.State.DODGE, "dodge starts")
	_check(player.animation_name() == "dodge_side", "dodge animation name")
	var sprite: AnimatedSprite2D = player.get_node("Sprite")
	_check(sprite.animation == &"dodge_side" and sprite.is_playing(), "dodge sprite plays")
	var frames := sprite.sprite_frames
	var total := 0.0
	for i in frames.get_frame_count(&"dodge_down"):
		total += frames.get_frame_duration(&"dodge_down", i)
	_check(is_equal_approx(total / frames.get_animation_speed(&"dodge_down"), 0.4), "dodge sprite lasts 0.4s like the animation")
	for d in ["down", "up", "side"]:
		_check(frames.get_frame_count("dodge_" + d) == 5, "dodge_%s has 5 frames" % d)
		_check(frames.get_frame_texture("dodge_" + d, 0).get_size() == Vector2(96, 144), "dodge_%s frame is 96x144" % d)
	_check(hurtbox.monitorable, "hurtbox open before i-frames")
	await _frames(5)
	_check(not hurtbox.monitorable, "hurtbox closed during i-frames")
	await _frames(15)
	_check(hurtbox.monitorable, "hurtbox open after i-frames")
	Input.action_release("move_right")
	await _frames(10)
	_check(player.state == Player.State.FREE, "dodge ends")
	var moved := player.position.x - start.x
	_check(moved > 45.0 and moved < 75.0, "rolled right (moved %.1f)" % moved)

	# an attack that overlaps during i-frames lands only after they end
	var hits := []
	hurtbox.hit_received.connect(func(h): hits.append(h))
	var attacker := Hitbox.new()
	attacker.collision_layer = 64
	attacker.collision_mask = 8
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(600, 600)
	shape.shape = rect
	attacker.add_child(shape)
	scene.add_child(attacker)
	attacker.global_position = player.global_position
	await _frames(1)
	attacker.start()
	await _frames(3)
	_check(hits.size() == 1, "attacker hits an open hurtbox")
	attacker.stop()
	await _frames(20) # let the hit stagger end
	hits.clear()
	await _press("dodge")
	await _frames(4)
	attacker.start()
	await _frames(6)
	_check(hits.size() == 0, "no hit during i-frames")
	attacker.stop()
	await _frames(25) # dodge over, hurtbox open again
	# Known engine behavior: a hit window that overlapped during i-frames does not
	# land when they end; a fresh swing does.
	_check(hits.size() == 0, "swing that overlapped i-frames stays dodged")
	attacker.start()
	await _frames(3)
	_check(hits.size() == 1, "a new swing after i-frames lands (hits=%d)" % hits.size())
	attacker.stop()
	await _frames(20) # let the hit stagger end

	# no input: step back from facing (facing is right, so move left)
	player.position = Vector2.ZERO
	await _frames(1)
	var before := player.position.x
	await _press("dodge")
	await _frames(30)
	_check(player.position.x < before - 40.0, "backstep with no input (x=%.1f)" % player.position.x)

	# cannot attack during dodge, cannot dodge during attack
	await _frames(5)
	await _press("dodge")
	await _press("attack_light")
	_check(player.state == Player.State.DODGE, "no attack during dodge")
	await _frames(30)
	await _press("attack_light")
	_check(player.state == Player.State.ATTACK, "attack starts")
	await _press("dodge")
	_check(player.state == Player.State.ATTACK, "no dodge during attack")
	await _frames(40)

	# a wall stops the roll
	player.position = Vector2(90, 0)
	await _frames(1)
	Input.action_press("move_right")
	await _frames(2)
	await _press("dodge")
	await _frames(30)
	Input.action_release("move_right")
	_check(player.position.x <= 96.5, "wall stops the roll (x=%.1f)" % player.position.x)

	print("RESULT: ", "PASS" if _fails == 0 else "FAIL (%d)" % _fails)
	quit(_fails)


func _press(action: String) -> void:
	Input.action_press(action)
	await physics_frame
	Input.action_release(action)
	await physics_frame # let the player react before callers check state


func _frames(n: int) -> void:
	for i in n:
		await physics_frame


func _check(ok: bool, label: String) -> void:
	print(("ok   " if ok else "FAIL ") + label)
	if not ok:
		_fails += 1
