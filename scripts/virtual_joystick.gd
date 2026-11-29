extends Control
## عصا التحكم الافتراضية للهاتف: تسجل نفسها في مجموعة virtual_joystick
## ويقرأ اللاعب output و is_active منها مباشرة.

const RADIUS := 26.0

var output := Vector2.ZERO
var is_active := false

var _touch_index := -1
var _center := Vector2.ZERO
var _thumb := Vector2.ZERO


func _ready() -> void:
	add_to_group("virtual_joystick")
	mouse_filter = Control.MOUSE_FILTER_STOP
	_center = size * 0.5
	_thumb = _center
	resized.connect(_on_resized)


func _on_resized() -> void:
	_center = size * 0.5
	_thumb = _center
	queue_redraw()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			_touch_index = event.index
			is_active = true
			_update_thumb(event.position)
		elif event.index == _touch_index:
			_release()
	elif event is InputEventScreenDrag:
		if event.index == _touch_index:
			_update_thumb(event.position)


func _update_thumb(pos: Vector2) -> void:
	var v := pos - _center
	if v.length() > RADIUS:
		v = v.normalized() * RADIUS
	_thumb = _center + v
	output = v / RADIUS
	queue_redraw()


func _release() -> void:
	_touch_index = -1
	is_active = false
	output = Vector2.ZERO
	_thumb = _center
	queue_redraw()


func _draw() -> void:
	draw_circle(_center, RADIUS + 3.0, Color(0.10, 0.11, 0.17, 0.55))
	draw_arc(_center, RADIUS + 3.0, 0.0, TAU, 40, Color(0.58, 0.66, 0.78, 0.8), 2.0, true)
	draw_circle(_thumb, 11.0, Color(0.92, 0.95, 0.98, 0.85))
