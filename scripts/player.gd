extends CharacterBody2D
## اللاعب: حركة رباعية (لوحة مفاتيح + عصا افتراضية) وحركة مشي 4 إطارات.

const SPEED := 70.0
const ANIM_FPS := 9.0
const ROW := {"down": 0, "side": 1, "up": 2}

var facing := "down"
var _anim_time := 0.0
var _joystick: Node = null

@onready var sprite: Sprite2D = $Sprite2D


func _ready() -> void:
	add_to_group("player")
	_joystick = get_tree().get_first_node_in_group("virtual_joystick")
	GameState.player_spawn = global_position


func _physics_process(delta: float) -> void:
	var dir := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if _joystick != null and _joystick.is_active:
		dir = _joystick.output
	velocity = dir * SPEED
	move_and_slide()
	_animate(delta, dir)


func _animate(delta: float, dir: Vector2) -> void:
	var moving := dir.length_squared() > 0.01
	if moving:
		if absf(dir.x) >= absf(dir.y):
			facing = "side"
		elif dir.y < 0.0:
			facing = "up"
		else:
			facing = "down"
	var frame_index := 0
	if moving:
		_anim_time += delta * ANIM_FPS
		frame_index = 1 + (int(_anim_time) % 3)
	else:
		_anim_time = 0.0
		frame_index = 0
	sprite.frame = ROW[facing] * 4 + frame_index
	sprite.flip_h = facing == "side" and dir.x < 0.0
