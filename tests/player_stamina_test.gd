extends SceneTree
## Headless check for stamina spending, regeneration, and exhaustion.
## Run: godot --headless --fixed-fps 60 --path <project> -s res://tests/player_stamina_test.gd

var _fails := 0


func _initialize() -> void:
	var scene: Node = load("res://scenes/dev/player_test.tscn").instantiate()
	root.add_child(scene)
	var player: Player = scene.get_node("Player")
	await _frames(2)
	var st: Stamina = player.stamina

	_check(st.value == 100.0, "starts full")

	# light attack costs 15 and pauses regeneration
	await _press("attack_light")
	_check(st.value == 85.0, "light attack costs 15 (value=%.1f)" % st.value)
	await _wait_free(player)
	_check(st.value == 85.0, "no regen during the delay (value=%.1f)" % st.value)
	await _frames(40)
	_check(st.value > 85.0, "regen after the delay (value=%.1f)" % st.value)
	await _frames(120)
	_check(st.value == 100.0, "regen caps at max")

	# dodge costs 25
	await _press("dodge")
	_check(st.value == 75.0, "dodge costs 25 (value=%.1f)" % st.value)
	await _wait_free(player)

	# heavy attacks drain it: 100 -> 70 -> 40 -> 10 -> 0 (allowed while above zero)
	st.value = 100.0
	var exhausted_events := []
	st.exhausted_changed.connect(func(e): exhausted_events.append(e))
	for i in 3:
		await _press("attack_heavy")
		await _wait_free(player)
	_check(st.value == 10.0 and not st.exhausted, "three heavies leave 10 (value=%.1f)" % st.value)
	await _press("attack_heavy")
	_check(st.value == 0.0 and st.exhausted, "spending past zero clamps and exhausts")
	_check(exhausted_events == [true], "exhausted signal fired once")
	await _wait_free(player)

	# exhausted: attack and dodge are ignored
	await _press("attack_light")
	_check(player.state == Player.State.FREE, "no attack while exhausted")
	await _press("dodge")
	_check(player.state == Player.State.FREE, "no dodge while exhausted")
	_check(st.value == 0.0, "no spend while exhausted")

	# still exhausted shortly after regen starts, recovered once past the threshold
	await _frames(55)
	_check(st.exhausted, "still exhausted while below the threshold (value=%.1f)" % st.value)
	await _frames(60)
	_check(not st.exhausted and st.value >= Stamina.EXHAUST_RECOVER_AT, "recovers (value=%.1f)" % st.value)
	_check(exhausted_events == [true, false], "recovery signal fired")
	await _press("attack_light")
	_check(player.state == Player.State.ATTACK, "can act again")

	print("RESULT: ", "PASS" if _fails == 0 else "FAIL (%d)" % _fails)
	quit(_fails)


func _wait_free(player: Player) -> void:
	var guard := 0
	while player.state != Player.State.FREE and guard < 200:
		await physics_frame
		guard += 1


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
