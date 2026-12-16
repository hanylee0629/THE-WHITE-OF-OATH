extends SceneTree
## Headless check for the player's parry window and the on_parried hook.
## Run: godot --headless --fixed-fps 60 --path <project> -s res://tests/player_parry_test.gd

var _fails := 0


func _initialize() -> void:
	var scene: Node = load("res://scenes/dev/player_test.tscn").instantiate()
	root.add_child(scene)
	var player: Player = scene.get_node("Player")
	await _frames(2)

	# an enemy whose Hitbox reports it as the attacker and records on_parried calls
	var enemy_root := Node2D.new()
	var script := GDScript.new()
	script.source_code = "extends Node2D\nvar parried := []\nfunc on_parried(p):\n\tparried.append(p)\n"
	script.reload()
	enemy_root.set_script(script)
	scene.add_child(enemy_root)
	var enemy := Hitbox.new()
	enemy.collision_layer = 64
	enemy.collision_mask = 8
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(600, 600)
	shape.shape = rect
	enemy.add_child(shape)
	enemy_root.add_child(enemy)
	enemy.owner = enemy_root
	enemy_root.global_position = player.global_position + Vector2(-100, 0)
	enemy.damage = 20.0
	await _frames(1)

	var parry_signals := []
	player.parried.connect(func(h): parry_signals.append(h))

	# parry costs stamina and commits the player
	await _press("parry")
	_check(player.state == Player.State.PARRY, "parry starts")
	_check(player.animation_name() == "parry_down", "parry animation name")
	var sprite: AnimatedSprite2D = player.get_node("Sprite")
	_check(sprite.animation == &"parry_down" and sprite.is_playing(), "parry sprite plays")
	var frames := sprite.sprite_frames
	var total := 0.0
	for i in frames.get_frame_count(&"parry_down"):
		total += frames.get_frame_duration(&"parry_down", i)
	_check(is_equal_approx(total / frames.get_animation_speed(&"parry_down"), 0.4), "parry sprite lasts 0.4s like the animation")
	for d in ["down", "up", "side"]:
		_check(frames.get_frame_count("parry_" + d) == 3, "parry_%s has 3 frames" % d)
		_check(frames.get_frame_texture("parry_" + d, 0).get_size() == Vector2(96, 144), "parry_%s frame is 96x144" % d)
	_check(player.stamina.value == 85.0, "parry costs 15 (value=%.0f)" % player.stamina.value)

	# a parryable hit inside the window is parried: no damage, no stagger, attacker notified
	await _frames(5) # the window opens a few frames into the animation
	enemy.start()
	await _frames(4)
	_check(player.hp == 100.0, "no damage when parried (hp=%.0f)" % player.hp)
	_check(player.state == Player.State.PARRY, "still in parry after a parry")
	_check(parry_signals.size() == 1, "parried signal")
	_check(Engine.time_scale < 1.0, "hitstop slows time")
	var spark := player.get_node_or_null("ParrySpark") as AnimatedSprite2D
	_check(spark != null and spark.is_playing(), "spark plays on a parry")
	_check(spark != null and spark.sprite_frames.get_frame_count(&"spark") == 5, "spark has 5 frames")
	await create_timer(0.2, true, false, true).timeout
	_check(Engine.time_scale == 1.0, "hitstop restores time")
	await _frames(14)
	_check(player.get_node_or_null("ParrySpark") == null, "spark removes itself")
	_check(enemy_root.parried == [Player.PARRY_POSTURE_DAMAGE], "attacker told to take posture damage")
	enemy.stop()
	await _frames(30)
	_check(player.state == Player.State.FREE, "parry ends")

	# a hit after the window closes lands
	await _press("parry")
	await _frames(14)
	await _hit(enemy)
	_check(player.hp == 80.0, "hit after the window lands (hp=%.0f)" % player.hp)
	_check(enemy_root.parried.size() == 1, "attacker not notified without a parry")
	enemy.stop()
	await _frames(40)

	# an unparryable hit lands even inside the window
	enemy.can_parry = false
	await _press("parry")
	await _frames(5)
	enemy.start()
	await _frames(4)
	_check(player.hp == 60.0, "unparryable hit lands (hp=%.0f)" % player.hp)
	enemy.stop()
	await _frames(40)
	enemy.can_parry = true

	# the window does not linger after the parry ends
	await _hit(enemy)
	_check(player.hp == 40.0, "no lingering parry window (hp=%.0f)" % player.hp)
	enemy.stop()
	await _frames(40)

	# exhausted: cannot parry
	player.stamina.spend(1000.0)
	await _press("parry")
	_check(player.state == Player.State.FREE, "no parry while exhausted")

	# overlapping hitstops: time stays slowed until the last one ends
	player._hitstop(null)
	await create_timer(0.04, true, false, true).timeout
	player._hitstop(null)
	await create_timer(0.05, true, false, true).timeout # the first one has ended by now
	_check(Engine.time_scale < 1.0, "overlapping hitstops keep time slowed")
	await create_timer(0.1, true, false, true).timeout
	_check(Engine.time_scale == 1.0, "time restores after the last hitstop")

	# the player leaves the tree mid-hitstop: time must not stay slowed
	player._hitstop(null)
	scene.remove_child(player)
	player.queue_free()
	await create_timer(0.2, true, false, true).timeout
	_check(Engine.time_scale == 1.0, "time restores when the player is removed during hitstop")

	print("RESULT: ", "PASS" if _fails == 0 else "FAIL (%d)" % _fails)
	quit(_fails)


# Fires a fresh swing; the hit lands a frame or two later.
func _hit(enemy: Hitbox) -> void:
	enemy.stop()
	await _frames(2)
	enemy.start()
	await _frames(3)


func _press(action: String) -> void:
	Input.action_press(action)
	await physics_frame
	Input.action_release(action)
	await physics_frame


func _frames(n: int) -> void:
	for i in n:
		await physics_frame


func _check(ok: bool, label: String) -> void:
	print(("ok   " if ok else "FAIL ") + label)
	if not ok:
		_fails += 1
