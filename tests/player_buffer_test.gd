extends SceneTree
## Headless check for the player's input buffer: presses just before an action ends still count.
## Run: godot --headless --fixed-fps 60 --path <project> -s res://tests/player_buffer_test.gd

var _fails := 0


func _initialize() -> void:
	var scene: Node = load("res://scenes/dev/combat_test.tscn").instantiate()
	root.add_child(scene)
	var player: Player = scene.get_node("Player")
	var anim: AnimationPlayer = player.get_node("AnimationPlayer")
	await _frames(2)

	# a light attack pressed near the end of a light attack chains into a second swing
	await _press("attack_light")
	_check(player.state == Player.State.ATTACK, "first swing starts")
	await _frames(16) # the 24-frame swing has a few frames left
	await _press("attack_light")
	_check(player.state == Player.State.ATTACK and anim.current_animation == "attack_light", "still in the first swing when pressed")
	var second := false
	for i in 12:
		await _frames(1)
		if player.state == Player.State.ATTACK and anim.current_animation_position < 0.05:
			second = true
	_check(second, "buffered press starts a second swing")
	await _frames(30)
	_check(player.state == Player.State.FREE, "back to free")

	# a dodge buffered during a swing comes out as a dodge
	await _press("attack_light")
	await _frames(17)
	await _press("dodge")
	var dodged := false
	for i in 12:
		await _frames(1)
		dodged = dodged or player.state == Player.State.DODGE
	_check(dodged, "buffered dodge comes out after the swing")
	await _frames(40)

	# a press made too early is forgotten
	await _press("attack_light")
	await _frames(2)
	await _press("attack_heavy")
	await _frames(30)
	_check(player.state == Player.State.FREE, "a press far before the end is dropped (state=%d)" % player.state)

	print("RESULT: ", "PASS" if _fails == 0 else "FAIL")
	quit(1 if _fails else 0)


func _press(action: String) -> void:
	Input.action_press(action)
	await physics_frame
	Input.action_release(action)
	await physics_frame


func _frames(n: int) -> void:
	for i in n:
		await physics_frame


func _check(ok: bool, label: String) -> void:
	if not ok:
		_fails += 1
	print("ok   " if ok else "FAIL ", label)
