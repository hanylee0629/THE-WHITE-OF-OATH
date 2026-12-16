extends SceneTree
## Headless check that the HUD bars follow hp and stamina.
## Run: godot --headless --fixed-fps 60 --path <project> -s res://tests/hud_test.gd

var _fails := 0


func _initialize() -> void:
	var scene: Node = load("res://scenes/dev/player_test.tscn").instantiate()
	root.add_child(scene)
	var player: Player = scene.get_node("Player")
	var hud: Hud = scene.get_node("Hud")
	await process_frame
	await process_frame
	_check(hud._hp_fill.size.x == Hud.BAR_SIZE.x, "hp bar starts full")
	_check(hud._stamina_fill.size.x == Hud.BAR_SIZE.x, "stamina bar starts full")
	player.hp_changed.emit(50.0, 100.0)
	_check(is_equal_approx(hud._hp_fill.size.x, Hud.BAR_SIZE.x / 2.0), "hp bar halves at 50")
	player.stamina.spend(25.0)
	_check(is_equal_approx(hud._stamina_fill.size.x, Hud.BAR_SIZE.x * 0.75), "stamina bar at 75%%")
	player.stamina.exhausted_changed.emit(true)
	_check(hud._stamina_fill.color == Hud.EXHAUSTED_COLOR, "exhausted color")
	print("RESULT: ", "PASS" if _fails == 0 else "FAIL")
	quit(_fails)


func _check(ok: bool, msg: String) -> void:
	print(("ok   " if ok else "FAIL ") + msg)
	if not ok:
		_fails += 1
