extends SceneTree
## Headless check of the test map: tiles, wall collision, y-sort.
## Run: godot --headless --fixed-fps 60 --path <project> -s res://tests/test_map_test.gd

var _fails := 0


func _initialize() -> void:
	var scene: Node = load("res://scenes/dev/test_map.tscn").instantiate()
	root.add_child(scene)
	var tiles: TestMap = scene.get_node("Tiles")
	var player: Player = scene.get_node("Player")
	await _frames(3)

	for row in TestMap.LAYOUT:
		_check(row.length() == TestMap.LAYOUT[0].length(), "row width matches: " + row)
	_check(tiles.get_cell_source_id(Vector2i(0, 0)) == 0, "corner is a wall tile")
	_check(tiles.get_cell_atlas_coords(Vector2i(0, 0)) == Vector2i(2, 0), "corner uses the wall tile")
	_check(tiles.get_cell_atlas_coords(Vector2i(10, 6)) != Vector2i(2, 0), "center is open floor")
	_check(tiles.y_sort_enabled and scene.y_sort_enabled, "y-sort is on")

	# walk into the left wall: the wall tiles stop the player
	player.global_position = Vector2(-250, 0)
	Input.action_press("move_left")
	await _frames(90)
	Input.action_release("move_left")
	_check(player.global_position.x > -320.0 + 32.0, "wall blocks the player (x=%.1f)" % player.global_position.x)

	# a wall tile sorts by its bottom edge (y_sort_origin 16 in the tileset)
	var data := tiles.get_cell_tile_data(Vector2i(0, 0))
	_check(data.y_sort_origin == 16, "wall sorts by its bottom edge")

	print("RESULT: ", "PASS" if _fails == 0 else "FAIL")
	quit(_fails)


func _frames(n: int) -> void:
	for i in n:
		await physics_frame


func _check(ok: bool, msg: String) -> void:
	print(("ok   " if ok else "FAIL ") + msg)
	if not ok:
		_fails += 1
