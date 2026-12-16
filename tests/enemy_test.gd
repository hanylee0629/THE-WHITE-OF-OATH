extends SceneTree
## Headless check of the basic enemy: chase, attack, hit, posture break, death.
## Run: godot --headless --fixed-fps 60 --path <project> -s res://tests/enemy_test.gd

var _fails := 0


func _initialize() -> void:
	var scene: Node = load("res://scenes/dev/player_test.tscn").instantiate()
	root.add_child(scene)
	var player: Player = scene.get_node("Player")
	var enemy: Enemy = load("res://scenes/enemy/enemy.tscn").instantiate()
	scene.add_child(enemy)
	enemy.global_position = player.global_position + Vector2(-100, 0)
	await _frames(2)
	var sprite: AnimatedSprite2D = enemy.get_node("Body")
	_check(sprite.sprite_frames.get_frame_count(&"idle") == 2 and sprite.sprite_frames.get_frame_texture(&"idle", 0).get_size() == Vector2(32, 48), "idle sprite loads (2 frames of 32x48)")

	for pair in [[Enemy.State.HIT, &"hit"], [Enemy.State.STAGGER, &"stagger"]]:
		enemy.state = pair[0]
		_check(enemy._anim() == pair[1] and sprite.sprite_frames.has_animation(pair[1]), "%s animation exists and is picked" % pair[1])
	enemy.state = Enemy.State.IDLE

	# far away: idle
	enemy.global_position = player.global_position + Vector2(-400, 0)
	await _frames(5)
	_check(enemy.state == Enemy.State.IDLE, "idle when the player is far")
	_check(sprite.animation == &"idle", "plays idle when not chasing")

	# in sight: chases, closes in, winds up, and hits the player
	enemy.global_position = player.global_position + Vector2(-100, 0)
	await _frames(5)
	_check(enemy.state == Enemy.State.CHASE, "chases when the player is near")
	_check(sprite.animation == &"walk", "plays walk while chasing")
	var seen := {}
	for i in 120:
		await _frames(1)
		seen[sprite.animation] = true
	_check(seen.has(&"windup") and seen.has(&"strike"), "plays windup and strike while attacking (%s)" % [seen.keys()])
	_check(player.hp < Player.MAX_HP, "enemy attack hurts the player (hp=%.0f)" % player.hp)

	# the player's own attack damages it and interrupts it
	enemy.state = Enemy.State.IDLE
	var hp_before := enemy.hp
	var hit := HitData.new()
	hit.damage = 10.0
	hit.posture_damage = 8.0
	hit.hitstun = 12
	hit.knockback = Vector2(-60, 0)
	enemy.get_node("Hurtbox").receive_hit(hit)
	_check(enemy.hp == hp_before - 10.0, "damage applied")
	_check(enemy.state == Enemy.State.HIT, "stunned by a hit")
	_check(is_equal_approx(enemy.posture, 8.0), "posture rises with a hit (%.1f)" % enemy.posture)
	await _frames(20)
	_check(enemy.state != Enemy.State.HIT, "recovers from hit stun")

	# parry: posture damage breaks it, then it recovers
	var broke := []
	enemy.posture_broken.connect(func(): broke.append(true))
	enemy.on_parried(Enemy.MAX_POSTURE)
	_check(enemy.state == Enemy.State.STAGGER and broke.size() == 1, "posture break staggers")
	await _frames(Enemy.STAGGER + 2)
	_check(enemy.state != Enemy.State.STAGGER and enemy.posture == 0.0, "stagger ends, posture resets")

	# posture drains back on its own
	enemy.state = Enemy.State.IDLE
	enemy.global_position = player.global_position + Vector2(-400, 0)
	enemy.on_parried(20.0)
	await _frames(Enemy.POSTURE_REGEN_DELAY + 60)
	_check(enemy.posture < 20.0, "posture regenerates (%.1f)" % enemy.posture)

	# death
	var died := []
	enemy.died.connect(func(): died.append(true))
	var kill := HitData.new()
	kill.damage = 999.0
	enemy.get_node("Hurtbox").receive_hit(kill)
	_check(enemy.state == Enemy.State.DEAD and died.size() == 1, "dies at 0 hp")
	_check(sprite.animation == &"death" and sprite.sprite_frames.get_frame_count(&"death") == 4, "death animation plays")
	await _frames(60)
	_check(sprite.frame == 3 and not sprite.is_playing(), "death animation holds the last frame")
	var hp_dead := enemy.hp
	enemy.get_node("Hurtbox").receive_hit(kill)
	_check(enemy.hp == hp_dead and died.size() == 1, "dead enemy ignores hits")

	print("RESULT: ", "PASS" if _fails == 0 else "FAIL")
	quit(_fails)


func _frames(n: int) -> void:
	for i in n:
		await physics_frame


func _check(ok: bool, msg: String) -> void:
	print(("ok   " if ok else "FAIL ") + msg)
	if not ok:
		_fails += 1
