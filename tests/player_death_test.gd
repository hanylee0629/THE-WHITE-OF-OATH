extends SceneTree
## Headless check for taking hits, death, checkpoints, and respawn.
## Run: godot --headless --fixed-fps 60 --path <project> -s res://tests/player_death_test.gd

var _fails := 0


func _initialize() -> void:
	var scene: Node = load("res://scenes/dev/player_test.tscn").instantiate()
	root.add_child(scene)
	var player: Player = scene.get_node("Player")
	await _frames(2)
	var start := player.global_position

	# an enemy hitbox that can be re-fired on the player
	var enemy := Hitbox.new()
	enemy.collision_layer = 64
	enemy.collision_mask = 8
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(600, 600)
	shape.shape = rect
	enemy.add_child(shape)
	scene.add_child(enemy)
	enemy.global_position = player.global_position + Vector2(-100, 0) # hits come from the left
	enemy.hitstun = 12
	enemy.knockback_force = 100.0
	await _frames(1)

	_check(player.hp == 100.0, "starts at full hp")

	# a hit costs hp, staggers, and knocks the player away
	await _hit(enemy, 30.0)
	_check(player.hp == 70.0, "hit costs hp (hp=%.0f)" % player.hp)
	_check(player.state == Player.State.HIT, "hit staggers")
	_check(player.animation_name().begins_with("hit_"), "hit animation name")
	var sprite: AnimatedSprite2D = player.get_node("Sprite")
	_check(sprite.animation.begins_with("hit_") and sprite.is_playing(), "hit sprite plays")
	var frames := sprite.sprite_frames
	for d in ["down", "up", "side"]:
		_check(frames.get_frame_count("hit_" + d) == 2, "hit_%s has 2 frames" % d)
		_check(frames.get_frame_texture("hit_" + d, 0).get_size() == Vector2(96, 144), "hit_%s frame is 96x144" % d)
	await _frames(20)
	_check(player.state == Player.State.FREE, "stagger ends")
	_check(player.global_position.x > start.x + 2.0, "knocked away from the hit (x=%.1f)" % player.global_position.x)
	enemy.stop()
	await _frames(2)

	# a hit interrupts an attack
	await _press("attack_light")
	_check(player.state == Player.State.ATTACK, "attack started")
	await _hit(enemy, 10.0)
	_check(player.state == Player.State.HIT and player.hp == 60.0, "hit interrupts attack (hp=%.0f)" % player.hp)
	await _frames(40)
	_check(player.state == Player.State.FREE, "free again after interrupted attack")

	# i-frames dodge the hit
	enemy.stop()
	await _frames(2)
	await _press("dodge")
	await _frames(5)
	await _hit(enemy, 10.0)
	_check(player.hp == 60.0, "dodge i-frames avoid the hit (hp=%.0f)" % player.hp)
	await _frames(40)
	enemy.stop()
	await _frames(2)

	# a checkpoint restores hp and stamina and sets the respawn point
	var cp: Checkpoint = load("res://scenes/world/checkpoint.tscn").instantiate()
	scene.add_child(cp)
	cp.global_position = player.global_position
	player.stamina.spend(40.0)
	await _frames(3)
	await _press("interact")
	_check(player.hp == 100.0 and player.stamina.value == 100.0, "rest restores hp and stamina")
	_check(player.respawn_position.is_equal_approx(cp.global_position), "rest sets respawn point")

	# a lethal hit kills; input is ignored; respawn at the checkpoint with full hp
	var died_count := [0]
	var respawn_count := [0]
	player.died.connect(func(): died_count[0] += 1)
	player.respawned.connect(func(): respawn_count[0] += 1)
	Input.action_press("move_right")
	await _frames(30)
	Input.action_release("move_right")
	_check(player.global_position.x > cp.global_position.x + 20.0, "walked away from checkpoint")
	enemy.global_position = player.global_position + Vector2(-100, 0)
	await _frames(1)
	await _hit(enemy, 500.0)
	_check(player.state == Player.State.DEAD and player.hp == 0.0, "lethal hit kills")
	_check(died_count[0] == 1, "died signal")
	_check(sprite.animation.begins_with("death_"), "death sprite plays (%s)" % sprite.animation)
	_check(frames.get_frame_count(&"death_down") == 6 and not frames.has_animation(&"death_up"), "death has 6 frames, down only")
	var dtotal := 0.0
	for i in frames.get_frame_count(&"death_down"):
		dtotal += frames.get_frame_duration(&"death_down", i)
	_check(is_equal_approx(dtotal / frames.get_animation_speed(&"death_down"), 2.0), "death sprite lasts 2s (the respawn delay)")
	var dead_at := player.global_position
	await _press("attack_light")
	Input.action_press("move_left")
	await _frames(5)
	Input.action_release("move_left")
	_check(player.state == Player.State.DEAD and player.global_position == dead_at, "no input while dead")
	await _hit(enemy, 10.0)
	_check(died_count[0] == 1, "no double death")
	await _frames(Player.RESPAWN_DELAY + 5)
	_check(player.state == Player.State.FREE, "respawned")
	_check(respawn_count[0] == 1, "respawned signal")
	_check(player.global_position.is_equal_approx(cp.global_position), "respawns at the checkpoint")
	_check(player.hp == 100.0 and player.stamina.value == 100.0, "full hp and stamina after respawn")
	enemy.stop()
	await _frames(2)
	await _hit(enemy, 10.0)
	_check(player.hp == 90.0, "can be hit again after respawn")

	print("RESULT: ", "PASS" if _fails == 0 else "FAIL (%d)" % _fails)
	quit(_fails)


# Fires a fresh swing; the hit lands a frame or two later.
func _hit(enemy: Hitbox, damage: float) -> void:
	enemy.damage = damage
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
