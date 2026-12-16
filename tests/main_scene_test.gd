extends SceneTree
## Headless check that the main scene (F5) opens the test map with everything in it.
## Run: godot --headless --fixed-fps 60 --path <project> -s res://tests/main_scene_test.gd

var _fails := 0


func _initialize() -> void:
	var main_path: String = ProjectSettings.get_setting("application/run/main_scene")
	var scene: Node = load(main_path).instantiate()
	root.add_child(scene)
	await physics_frame
	await physics_frame
	for n in ["Player", "Enemy", "Boss", "Checkpoint", "Hud", "BossBar", "Tiles"]:
		_check(scene.find_child(n, true, false) != null, "main scene has " + n)
	_check(get_nodes_in_group(&"player").size() == 1, "exactly one player")

	# the enemies must find the player even though some of them are ready before it
	var player: Node2D = scene.find_child("Player", true, false)
	var enemy = scene.find_child("Enemy", true, false)
	var boss = scene.find_child("Boss", true, false)
	enemy.global_position = player.global_position + Vector2(-60, 0)
	for i in 10:
		await physics_frame
	_check(enemy.state != Enemy.State.IDLE, "enemy notices the player in the main scene (%s)" % Enemy.State.keys()[enemy.state])
	boss.global_position = player.global_position + Vector2(0, -60)
	for i in 10:
		await physics_frame
	_check(boss.state != Boss.State.IDLE, "boss notices the player in the main scene (%s)" % Boss.State.keys()[boss.state])
	print("RESULT: ", "PASS" if _fails == 0 else "FAIL")
	quit(_fails)


func _check(ok: bool, msg: String) -> void:
	print(("ok   " if ok else "FAIL ") + msg)
	if not ok:
		_fails += 1
