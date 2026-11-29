extends CharacterBody2D
## اللاعب: حركة رباعية (عصا لمس + لوحة مفاتيح + يد تحكم) مع مشي 4 إطارات.
##
## نظام إدخال ثلاثي الطبقات لضمان عمل التحكم دائمًا:
##   1) عصا اللمس الافتراضية — تُبحث بشكل مؤجل لأن الواجهة (ومنها العصا)
##      تُنشأ بعد لحاق اللاعب بشجرة المشهد (هذا كان سبب تعطل التحكم سابقًا).
##   2) أكشنات InputMap — لوحة مفاتيح + يد تحكم، ويصلحها InputSetup تلقائيًا.
##   3) المفاتيح الفيزيائية الخام — تعمل حتى لو فُقد قسم [input] كليًا.

const SPEED := 70.0
const RUN_MULT := 1.55
const ANIM_FPS := 9.0
const ROW := {"down": 0, "side": 1, "up": 2}

var facing := "down"
var _anim_time := 0.0
var _joystick: Control = null

@onready var sprite: Sprite2D = $Sprite2D


func _ready() -> void:
	add_to_group("player")
	# مهم: لا نبحث عن عصا التحكم هنا! اللاعب يُنشأ قبل الواجهة،
	# لذا يُبحث عنها بشكل مؤجل داخل _physics_process.
	GameState.player_spawn = global_position


func _physics_process(delta: float) -> void:
	var dir := _read_input()
	var speed := SPEED * (RUN_MULT if _is_running() else 1.0)
	velocity = dir.limit_length(1.0) * speed
	move_and_slide()
	_animate(delta, dir)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact"):
		EventBus.toast.emit("لا يوجد ما يُتفاعل معه بعد — الزراعة تأتي في المرحلة 2")


func _read_input() -> Vector2:
	# الطبقة 1: عصا اللمس (بحث مؤجل — تُنشأ العصا بعد اللاعب)
	if _joystick == null:
		_joystick = get_tree().get_first_node_in_group("virtual_joystick")
	if _joystick != null and _joystick.is_active:
		return _joystick.output
	# الطبقة 2: أكشنات InputMap (لوحة مفاتيح / يد تحكم)
	if InputMap.has_action("move_left") and InputMap.has_action("move_right") \
			and InputMap.has_action("move_up") and InputMap.has_action("move_down"):
		var v := Input.get_vector("move_left", "move_right", "move_up", "move_down")
		if v != Vector2.ZERO:
			return v
	# الطبقة 3: مفاتيح فيزيائية خام — شبكة الأمان الأخيرة
	var x := _key(KEY_D) - _key(KEY_A) + _key(KEY_RIGHT) - _key(KEY_LEFT)
	var y := _key(KEY_S) - _key(KEY_W) + _key(KEY_DOWN) - _key(KEY_UP)
	return Vector2(x, y)


func _key(code: Key) -> float:
	return 1.0 if Input.is_physical_key_pressed(code) else 0.0


func _is_running() -> bool:
	if InputMap.has_action("run"):
		return Input.is_action_pressed("run")
	return Input.is_physical_key_pressed(KEY_SHIFT)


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
