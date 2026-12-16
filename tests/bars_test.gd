extends SceneTree
## Headless check of the enemy posture bar and the boss bar.
## Run: godot --headless --fixed-fps 60 --path <project> -s res://tests/bars_test.gd

var _fails := 0


func _initialize() -> void:
	var scene: Node = load("res://scenes/dev/test_map.tscn").instantiate()
	root.add_child(scene)
	var enemy: Enemy = scene.get_node("Enemy")
	var boss: Boss = scene.get_node("Boss")
	var bar: BossBar = scene.get_node("BossBar")
	await _frames(3)

	# enemy posture bar: hidden at 0, grows with posture, hidden again after reset
	var back: Control = enemy._bar_fill.get_parent()
	_check(not back.visible, "enemy posture bar hidden at 0")
	enemy.on_parried(30.0)
	_check(back.visible and is_equal_approx(enemy._bar_fill.size.x, 12.0), "enemy bar at half (%.1f)" % enemy._bar_fill.size.x)
	enemy.reset()
	_check(not back.visible, "enemy bar hidden after reset")

	# boss bar: hidden until engaged, follows hp and posture, hidden on death
	_check(not bar._root.visible, "boss bar hidden before the fight")
	boss.state = Boss.State.CHASE
	await _frames(2)
	_check(bar._root.visible, "boss bar shown when engaged")
	var hit := HitData.new()
	hit.damage = 75.0
	hit.posture_damage = 50.0
	boss.get_node("Hurtbox").receive_hit(hit)
	_check(is_equal_approx(bar._hp_fill.size.x, BossBar.WIDTH * 0.75), "boss hp bar at 75%% (%.1f)" % bar._hp_fill.size.x)
	_check(is_equal_approx(bar._posture_fill.size.x, BossBar.WIDTH * 0.5), "boss posture bar at 50%%")
	hit.damage = 999.0
	boss.get_node("Hurtbox").receive_hit(hit)
	await _frames(2)
	_check(not bar._root.visible, "boss bar hidden when defeated")

	print("RESULT: ", "PASS" if _fails == 0 else "FAIL")
	quit(_fails)


func _frames(n: int) -> void:
	for i in n:
		await physics_frame


func _check(ok: bool, msg: String) -> void:
	print(("ok   " if ok else "FAIL ") + msg)
	if not ok:
		_fails += 1
