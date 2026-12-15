extends SceneTree
## Headless check for player light/heavy attacks against a dummy.
## Run: godot --headless --fixed-fps 60 --path <project> -s res://tests/player_attack_test.gd

var _fails := 0


func _initialize() -> void:
	var scene: Node = load("res://scenes/dev/combat_test.tscn").instantiate()
	root.add_child(scene)
	var player: Player = scene.get_node("Player")
	var dummy = scene.get_node("Dummy")
	await _frames(2)

	# face right
	Input.action_press("move_right")
	await _frames(2)
	Input.action_release("move_right")
	await _frames(1)
	var pos := player.position

	# light attack: no damage during windup, one hit after the active frames start
	await _press("attack_light")
	_check(player.state == Player.State.ATTACK, "light attack starts")
	_check(player.animation_name() == "attack_light_side", "attack animation name")
	var sprite: AnimatedSprite2D = player.get_node("Sprite")
	_check(sprite.animation == &"attack_light_side" and sprite.is_playing(), "light attack sprite plays")
	await _frames(2)
	_check(dummy.hp == 100.0, "no damage during windup")
	await _frames(12)
	_check(dummy.hp == 90.0, "light attack hits once (hp=%.0f)" % dummy.hp)
	_check(dummy.hit_count == 1, "one hit per swing (count=%d)" % dummy.hit_count)
	_check(dummy.last_hit.knockback.x > 0.0, "knockback points away from player")
	_check(dummy.last_hit.hitstun == 12 and dummy.last_hit.posture_damage == 8.0, "hit data carries hitstun and posture")
	_check(player.position == pos, "cannot move during swing")
	await _frames(20)
	_check(player.state == Player.State.FREE, "returns to free after swing")
	_check(sprite.animation == &"idle_side", "sprite returns to idle after swing")
	var frames := sprite.sprite_frames
	for d in ["down", "up", "side"]:
		_check(frames.get_frame_count("attack_light_" + d) == 5, "attack_light_%s has 5 frames" % d)
		_check(frames.get_frame_texture("attack_light_" + d, 0).get_size() == Vector2(96, 144), "attack_light_%s frame is 96x144" % d)
	var total := 0.0
	for i in frames.get_frame_count(&"attack_light_down"):
		total += frames.get_frame_duration(&"attack_light_down", i)
	_check(is_equal_approx(total / frames.get_animation_speed(&"attack_light_down"), 0.4), "attack sprite lasts 0.4s like the animation")
	for d in ["down", "up", "side"]:
		_check(frames.get_frame_count("attack_heavy_" + d) == 7, "attack_heavy_%s has 7 frames" % d)
		_check(frames.get_frame_texture("attack_heavy_" + d, 0).get_size() == Vector2(96, 144), "attack_heavy_%s frame is 96x144" % d)
	total = 0.0
	for i in frames.get_frame_count(&"attack_heavy_down"):
		total += frames.get_frame_duration(&"attack_heavy_down", i)
	_check(is_equal_approx(total / frames.get_animation_speed(&"attack_heavy_down"), 0.6), "heavy sprite lasts 0.6s like the animation")

	# heavy attack
	dummy.hp = 100.0
	dummy.hit_count = 0
	await _press("attack_heavy")
	_check(sprite.animation == &"attack_heavy_side" and sprite.is_playing(), "heavy attack sprite plays")
	await _frames(40)
	_check(dummy.hp == 75.0 and dummy.hit_count == 1, "heavy attack hits once for 25 (hp=%.0f)" % dummy.hp)
	_check(dummy.last_hit.hitstun == 24, "heavy hitstun")
	await _frames(10)
	_check(player.state == Player.State.FREE, "free after heavy")

	# facing away: no hit
	dummy.hp = 100.0
	dummy.hit_count = 0
	Input.action_press("move_left")
	await _frames(2)
	Input.action_release("move_left")
	await _press("attack_light")
	await _frames(30)
	_check(dummy.hit_count == 0, "no hit when facing away")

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
