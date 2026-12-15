class_name Stamina
extends Node
## Stamina pool. Spending pauses regeneration; hitting zero causes exhaustion
## until it recovers past EXHAUST_RECOVER_AT. Numbers are proposals (docs/DECISIONS.md).

signal changed(value: float, maximum: float)
signal exhausted_changed(exhausted: bool)

const MAX := 100.0
const REGEN_PER_SEC := 40.0
const REGEN_DELAY := 45 # physics frames before regen starts after spending
const EXHAUST_DELAY := 90 # same, after hitting zero
const EXHAUST_RECOVER_AT := 30.0

var value := MAX
var exhausted := false

var _delay := 0


## Any action may start while stamina is above zero, even if it costs more than is left.
func can_act() -> bool:
	return not exhausted and value > 0.0


func refill() -> void:
	value = MAX
	_delay = 0
	if exhausted:
		exhausted = false
		exhausted_changed.emit(false)
	changed.emit(value, MAX)


func spend(cost: float) -> void:
	value = maxf(value - cost, 0.0)
	_delay = REGEN_DELAY
	if value == 0.0 and not exhausted:
		exhausted = true
		_delay = EXHAUST_DELAY
		exhausted_changed.emit(true)
	changed.emit(value, MAX)


func _physics_process(delta: float) -> void:
	if _delay > 0:
		_delay -= 1
		return
	if value >= MAX:
		return
	value = minf(value + REGEN_PER_SEC * delta, MAX)
	if exhausted and value >= EXHAUST_RECOVER_AT:
		exhausted = false
		exhausted_changed.emit(false)
	changed.emit(value, MAX)
