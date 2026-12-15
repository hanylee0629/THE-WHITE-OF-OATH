class_name HitData
extends RefCounted
## What an attack hands to the target's Hurtbox. See docs/HIT_SPEC.md.

var damage := 0.0
var posture_damage := 0.0
var knockback := Vector2.ZERO
var hitstun := 0 # frames at 60fps
var can_parry := true
var attacker: Node
