extends SceneTree
## Headless check that resting at a checkpoint resets enemies but a defeated boss stays down.
## Run: godot --headless --fixed-fps 60 --path <project> -s res://tests/respawn_test.gd

var _fails := 0


func _initialize() -> void:
	var scene: Node = load("res://scenes/dev/test_map.tscn").instantiate()
	root.add_child(scene)
	var player: Player = scene.get_node("Player")
	var cp: Checkpoint = scene.get_node("Checkpoint")
	var enemy: Enemy = scene.get_node("Enemy")
	var boss: Boss = scene.get_node("Boss")
	await _frames(3)
	var enemy_spawn := enemy.global_position
	var boss_spawn := boss.global_position

	# kill the enemy and hurt the boss, then move them
	var hit := HitData.new()
	hit.damage = 999.0
	enemy.get_node("Hurtbox").receive_hit(hit)
	_check(enemy.state == Enemy.State.DEAD, "enemy is dead")
	enemy.global_position += Vector2(50, 0)
	hit = HitData.new()
	hit.damage = 200.0
	hit.posture_damage = 30.0
	boss.get_node("Hurtbox").receive_hit(hit)
	boss.global_position += Vector2(30, 0)
	_check(boss.phase == 2 and boss.hp < Boss.MAX_HP, "boss is hurt and in phase 2")

	# rest at the checkpoint
	player.global_position = cp.global_position
	await _frames(3)
	Input.action_press("interact")
	await _frames(2)
	Input.action_release("interact")
	_check(enemy.state == Enemy.State.IDLE and enemy.hp == Enemy.MAX_HP, "enemy respawns with full hp")
	_check(enemy.global_position == enemy_spawn, "enemy returns to its spawn")
	_check(enemy.collision_layer == 4 and enemy.get_node("Hurtbox").monitorable, "enemy can be hit and blocks again")
	_check(boss.hp == Boss.MAX_HP and boss.phase == 1 and boss.global_position == boss_spawn, "living boss resets")

	# a defeated boss stays down
	hit = HitData.new()
	hit.damage = 999.0
	boss.get_node("Hurtbox").receive_hit(hit)
	_check(boss.state == Boss.State.DEAD, "boss is defeated")
	await _frames(70) # let the player's interact cooldown pass if any
	Input.action_press("interact")
	await _frames(2)
	Input.action_release("interact")
	_check(boss.state == Boss.State.DEAD and boss.hp == 0.0, "defeated boss stays down")

	print("RESULT: ", "PASS" if _fails == 0 else "FAIL")
	quit(_fails)


func _frames(n: int) -> void:
	for i in n:
		await physics_frame


func _check(ok: bool, msg: String) -> void:
	print(("ok   " if ok else "FAIL ") + msg)
	if not ok:
		_fails += 1
