extends Node2D
## المرحلة 1: توليد عالم 96×96 — عشب، ممرات ترابية، بركة برملة حواف،
## أشجار وصخور وشجيرات وأزهار، وحدود من الأشجار، ثم إسقاط اللاعب.

const WORLD_SIZE := Vector2i(96, 96)
const TILE_SIZE := 16
const SPAWN := Vector2i(48, 51)
const POND_CENTER := Vector2(20.0, 70.0)
const POND_RADII := Vector2(7.0, 5.0)

const PlayerScene := preload("res://scenes/player.tscn")
const PropScene := preload("res://scenes/prop.tscn")
const PROPS_TEX := preload("res://assets/sprites/props.png")

const ATLAS := {
        "grass_0": Vector2i(0, 0),
        "grass_1": Vector2i(1, 0),
        "grass_2": Vector2i(2, 0),
        "grass_3": Vector2i(3, 0),
        "path_0": Vector2i(0, 1),
        "path_1": Vector2i(1, 1),
        "sand": Vector2i(2, 1),
        "soil": Vector2i(3, 1),
        "water_0": Vector2i(0, 2),
        "water_1": Vector2i(1, 2),
        "stone": Vector2i(2, 2),
        "wood": Vector2i(3, 2),
}

const PROP_DEFS := {
        "tree": {"region": Rect2(0, 0, 16, 32), "radius": 4.0, "offset": Vector2(0, -2)},
        "rock": {"region": Rect2(16, 0, 16, 32), "radius": 5.0, "offset": Vector2(0, -3)},
        "bush": {"region": Rect2(32, 0, 16, 32), "radius": 5.0, "offset": Vector2(0, -3)},
        "flower": {"region": Rect2(48, 0, 16, 32), "radius": 0.0, "offset": Vector2(0, 0)},
}

const GRASS_WEIGHTS := [0, 0, 0, 0, 0, 0, 0, 1, 1, 2, 2, 3]

var rng := RandomNumberGenerator.new()
var blocked := {}  # Vector2i -> true: خلايا مشغولة بعناصر

@onready var ground: TileMapLayer = $Ground
@onready var entities: Node2D = $Entities
@onready var day_tint: CanvasModulate = $DayTint


func _ready() -> void:
        rng.seed = 1337
        _paint_ground()
        _spawn_props()
        _spawn_player()


func _process(_delta: float) -> void:
        day_tint.color = GameClock.tint_color()


func _is_pond(x: int, y: int, grow: float = 0.0) -> bool:
        var dx := (float(x) + 0.5 - POND_CENTER.x) / (POND_RADII.x + grow)
        var dy := (float(y) + 0.5 - POND_CENTER.y) / (POND_RADII.y + grow)
        return dx * dx + dy * dy <= 1.0


func _is_path(x: int, y: int) -> bool:
        var on_h := (y == 48 or y == 49) and x >= 6 and x <= 89
        var on_v := (x == 48 or x == 49) and y >= 6 and y <= 89
        return on_h or on_v


func _paint_ground() -> void:
        for y in range(WORLD_SIZE.y):
                for x in range(WORLD_SIZE.x):
                        var atlas: Vector2i
                        if _is_pond(x, y):
                                atlas = ATLAS["water_0"] if (x + y) % 2 == 0 else ATLAS["water_1"]
                        elif _is_pond(x, y, 1.15):
                                atlas = ATLAS["sand"]
                        elif _is_path(x, y):
                                atlas = ATLAS["path_0"] if rng.randf() < 0.8 else ATLAS["path_1"]
                        else:
                                var variant: int = GRASS_WEIGHTS[rng.randi() % GRASS_WEIGHTS.size()]
                                atlas = ATLAS["grass_%d" % variant]
                        ground.set_cell(Vector2i(x, y), 0, atlas)


func _spawn_props() -> void:
        _ring_border()
        for i in range(220):
                var cell := Vector2i(rng.randi_range(2, WORLD_SIZE.x - 3), rng.randi_range(2, WORLD_SIZE.y - 3))
                if _is_path(cell.x, cell.y) or _is_pond(cell.x, cell.y, 1.6) or blocked.has(cell):
                        continue
                if Vector2(cell).distance_to(Vector2(SPAWN)) < 4.0:
                        continue
                var roll := rng.randf()
                if roll < 0.30:
                        _place("tree", cell)
                elif roll < 0.42:
                        _place("rock", cell)
                elif roll < 0.60:
                        _place("bush", cell)
                else:
                        _place("flower", cell)
        for i in range(60):
                var cell := Vector2i(rng.randi_range(2, WORLD_SIZE.x - 3), rng.randi_range(2, WORLD_SIZE.y - 3))
                if _is_path(cell.x, cell.y) or _is_pond(cell.x, cell.y, 1.6) or blocked.has(cell):
                        continue
                if rng.randf() < 0.4:
                        _place("flower", cell)


func _ring_border() -> void:
        for x in range(WORLD_SIZE.x):
                _place("tree", Vector2i(x, 0))
                _place("tree", Vector2i(x, WORLD_SIZE.y - 1))
        for y in range(WORLD_SIZE.y):
                _place("tree", Vector2i(0, y))
                _place("tree", Vector2i(WORLD_SIZE.x - 1, y))


func _place(kind: String, cell: Vector2i) -> void:
        if blocked.has(cell):
                return
        blocked[cell] = true
        var def: Dictionary = PROP_DEFS[kind]
        var prop: Node2D = PropScene.instantiate()
        prop.position = Vector2(cell.x * TILE_SIZE + 8, cell.y * TILE_SIZE + TILE_SIZE)
        entities.add_child(prop)
        prop.setup(PROPS_TEX, def["region"], def["radius"], def["offset"])


func _spawn_player() -> void:
        var player: CharacterBody2D = PlayerScene.instantiate()
        var spawn_pos := Vector2(SPAWN.x * TILE_SIZE + 8, SPAWN.y * TILE_SIZE + 8)
        if GameState.player_spawn != Vector2.ZERO:
                spawn_pos = GameState.player_spawn
        player.position = spawn_pos
        entities.add_child(player)
        var cam: Camera2D = player.get_node("Camera2D")
        cam.limit_left = 0
        cam.limit_top = 0
        cam.limit_right = WORLD_SIZE.x * TILE_SIZE
        cam.limit_bottom = WORLD_SIZE.y * TILE_SIZE
        cam.reset_smoothing()
