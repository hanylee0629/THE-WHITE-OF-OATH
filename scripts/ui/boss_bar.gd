class_name BossBar
extends CanvasLayer
## Bottom-center boss health and posture bars. Shown while the boss is engaged, hidden when it is
## idle (not yet fought, or reset) or defeated.

const WIDTH := 400.0
const HEIGHT := 8.0
const POS := Vector2(120, 328)
const BACK := Color("1a1311")
const HP_COLOR := Color("b33a2a")
const POSTURE_COLOR := Color("e0792a")

@export var boss_path: NodePath

var _boss: Boss
var _root: Control
var _hp_fill: ColorRect
var _posture_fill: ColorRect


func _ready() -> void:
	_root = Control.new()
	add_child(_root)
	_hp_fill = _make_bar(POS, HEIGHT, HP_COLOR)
	_posture_fill = _make_bar(POS + Vector2(0, HEIGHT + 4), 4.0, POSTURE_COLOR)
	_root.visible = false
	if not boss_path.is_empty():
		bind(get_node(boss_path) as Boss)


func bind(boss: Boss) -> void:
	_boss = boss
	boss.hp_changed.connect(func(v: float, m: float): _hp_fill.size.x = WIDTH * clampf(v / m, 0.0, 1.0))
	boss.posture_changed.connect(func(v: float, m: float): _posture_fill.size.x = WIDTH * clampf(v / m, 0.0, 1.0))
	_hp_fill.size.x = WIDTH * boss.hp / Boss.MAX_HP
	_posture_fill.size.x = WIDTH * boss.posture / Boss.MAX_POSTURE


func _process(_delta: float) -> void:
	if _boss:
		_root.visible = _boss.state != Boss.State.IDLE and _boss.state != Boss.State.DEAD


func _make_bar(pos: Vector2, height: float, color: Color) -> ColorRect:
	var back := ColorRect.new()
	back.color = BACK
	back.position = pos
	back.size = Vector2(WIDTH + 2, height + 2)
	_root.add_child(back)
	var fill := ColorRect.new()
	fill.color = color
	fill.position = Vector2(1, 1)
	fill.size = Vector2(WIDTH, height)
	back.add_child(fill)
	return fill
