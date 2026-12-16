class_name Hud
extends CanvasLayer
## Screen-space health and stamina bars. Point `player_path` at a Player (or call bind()).

const BAR_SIZE := Vector2(96, 6)
const BACK := Color("1a1311")
const HP_COLOR := Color("b33a2a")
const STAMINA_COLOR := Color("c9ac84")
const EXHAUSTED_COLOR := Color("7a1a1a")

@export var player_path: NodePath

var _hp_fill: ColorRect
var _stamina_fill: ColorRect


func _ready() -> void:
	_hp_fill = _make_bar(Vector2(8, 8), HP_COLOR)
	_stamina_fill = _make_bar(Vector2(8, 18), STAMINA_COLOR)
	if not player_path.is_empty():
		bind(get_node(player_path) as Player)


func bind(player: Player) -> void:
	player.hp_changed.connect(_on_hp)
	player.stamina.changed.connect(_on_stamina)
	player.stamina.exhausted_changed.connect(func(e: bool): _stamina_fill.color = EXHAUSTED_COLOR if e else STAMINA_COLOR)
	_on_hp(player.hp, Player.MAX_HP)
	_on_stamina(player.stamina.value, Stamina.MAX)


func _make_bar(pos: Vector2, color: Color) -> ColorRect:
	var back := ColorRect.new()
	back.color = BACK
	back.position = pos
	back.size = BAR_SIZE + Vector2(2, 2)
	add_child(back)
	var fill := ColorRect.new()
	fill.color = color
	fill.position = Vector2(1, 1)
	fill.size = BAR_SIZE
	back.add_child(fill)
	return fill


func _on_hp(value: float, maximum: float) -> void:
	_hp_fill.size.x = BAR_SIZE.x * clampf(value / maximum, 0.0, 1.0)


func _on_stamina(value: float, maximum: float) -> void:
	_stamina_fill.size.x = BAR_SIZE.x * clampf(value / maximum, 0.0, 1.0)
