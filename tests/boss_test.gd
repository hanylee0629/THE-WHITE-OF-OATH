extends SceneTree
## Headless check of the boss: patterns, parryable vs not, phase 2, posture break, death.
## Run: godot --headless --fixed-fps 60 --path <project> -s res://tests/boss_test.gd

var _fails := 0


func _initialize() -> void:
	var scene: Node = load("res://scenes/dev/player_test.tscn").instantiate()
	root.add_child(scene)
	var player: Player = scene.get_node("Player")
	var boss: Boss = load("res://scenes/enemy/boss.tscn").instantiate()
	scene.add_child(boss)
	boss.rng.seed = 1
	boss.global_position = player.global_position + Vector2(-400, 0)
	await _frames(3)
	var sprite: AnimatedSprite2D = boss.get_node("Body")
	_check(sprite.sprite_frames.get_frame_count(&"idle") == 2 and sprite.sprite_frames.get_frame_texture(&"idle", 0).get_size() == Vector2(64, 80), "idle sprite loads (2 frames of 64x80)")
	_check(boss.state == Boss.State.IDLE, "idle when the player is far")

	# a slam hurts the player and cannot be dodged by standing still
	boss.global_position = player.global_position + Vector2(-30, 0)
	boss.start_pattern(&"slam")
	_check(boss.state == Boss.State.WINDUP, "slam starts with a windup")
	var seen := {}
	for i in 60:
		await _frames(1)
		seen[sprite.animation] = true
	_check(seen.has(&"slam_windup") and seen.has(&"slam_active"), "slam plays its windup and active frames (%s)" % [seen.keys()])
	for n in Boss.PATTERNS:
		_check(sprite.sprite_frames.has_animation(n + "_windup") and sprite.sprite_frames.has_animation(n + "_active"), n + " has windup and active frames")
	_check(player.hp < Player.MAX_HP, "slam hurts the player (hp=%.0f)" % player.hp)

	# charge cannot be parried; slam and sweep can
	_check(Boss.PATTERNS["charge"]["parry"] == false, "charge is unparryable")
	_check(Boss.PATTERNS["slam"]["parry"] and Boss.PATTERNS["sweep"]["parry"], "slam and sweep are parryable")

	# a hit does not stagger it, but crossing half hp enters phase 2
	await _frames(100)
	var phases := []
	boss.phase_changed.connect(func(p): phases.append(p))
	boss.state = Boss.State.IDLE
	boss.global_position = player.global_position + Vector2(-400, 0)
	var hit := HitData.new()
	hit.damage = 100.0
	hit.posture_damage = 5.0
	boss.get_node("Hurtbox").receive_hit(hit)
	_check(boss.state == Boss.State.IDLE, "a hit does not interrupt the boss")
	_check(boss.phase == 1 and phases.is_empty(), "still phase 1 above half hp (hp=%.0f)" % boss.hp)
	hit.damage = 60.0
	boss.get_node("Hurtbox").receive_hit(hit)
	_check(boss.phase == 2 and phases == [2], "phase 2 at half hp (hp=%.0f)" % boss.hp)
	boss.start_pattern(&"slam")
	_check(boss._frames_left == int(Boss.PATTERNS["slam"]["windup"] * Boss.PHASE2_SPEEDUP), "phase 2 windups are faster")

	# parry posture damage breaks it
	boss.state = Boss.State.IDLE
	var broke := []
	boss.posture_broken.connect(func(): broke.append(true))
	boss.on_parried(Boss.MAX_POSTURE)
	_check(boss.state == Boss.State.STAGGER and broke.size() == 1, "posture break staggers")
	await _frames(1)
	_check(sprite.animation == &"stagger", "stagger plays its sprite (%s)" % sprite.animation)
	await _frames(Boss.STAGGER + 2)
	_check(boss.state != Boss.State.STAGGER and boss.posture == 0.0, "stagger ends, posture resets")

	# death
	var died := []
	boss.died.connect(func(): died.append(true))
	hit.damage = 999.0
	boss.get_node("Hurtbox").receive_hit(hit)
	_check(boss.state == Boss.State.DEAD and died.size() == 1, "dies at 0 hp")
	boss.get_node("Hurtbox").receive_hit(hit)
	_check(died.size() == 1, "dead boss ignores hits")
	await _frames(60)
	_check(sprite.animation == &"death" and sprite.sprite_frames.get_frame_count(&"death") == 4, "death plays its 4 frames")
	_check(sprite.frame == 3 and not sprite.is_playing(), "the corpse holds the last death frame")

	print("RESULT: ", "PASS" if _fails == 0 else "FAIL")
	quit(_fails)


func _frames(n: int) -> void:
	for i in n:
		await physics_frame


func _check(ok: bool, msg: String) -> void:
	print(("ok   " if ok else "FAIL ") + msg)
	if not ok:
		_fails += 1
