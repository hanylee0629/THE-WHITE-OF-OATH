class_name TestMap
extends TileMapLayer
## Builds the test room from an ASCII layout so it is easy to edit by hand.
## '#' wall, '.' floor, ',' cracked floor, 'x' bloodstain. Tiles: assets/tiles/test_tiles.png.

const LAYOUT := [
	"####################",
	"#..................#",
	"#....,.............#",
	"#.........##.......#",
	"#.........##....x..#",
	"#..,...............#",
	"#..................#",
	"#.......,..........#",
	"#.....####.........#",
	"#..................#",
	"#...x.........,....#",
	"####################",
]
const TILES := {"#": Vector2i(2, 0), ".": Vector2i(0, 0), ",": Vector2i(1, 0), "x": Vector2i(3, 0)}
const TILE := 32


func _ready() -> void:
	for y in LAYOUT.size():
		for x in LAYOUT[y].length():
			set_cell(Vector2i(x, y), 0, TILES[LAYOUT[y][x]])
	# center the room on the origin so the player (0,0) starts inside it
	position = -Vector2(LAYOUT[0].length(), LAYOUT.size()) * TILE / 2.0
