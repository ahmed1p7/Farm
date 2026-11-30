extends Control
## عصا التحكم الافتراضية: تعمل باللمس على الهاتف وبالماوس على الكمبيوتر.
##
## تستقبل الأحداث عبر _input مباشرة (وليس _gui_input) مع اختبار نطاق يدوي —
## بهذا يصل كل حدث لمس مضمونًا مهما تغيّرت طبقات الواجهة أو ترتيب بنائها.
## تسجل نفسها في مجموعة virtual_joystick ويقرأ اللاعب output/is_active.

const RADIUS := 30.0
const DEADZONE := 0.15

var output := Vector2.ZERO
var is_active := false

var _touch_index := -1
var _center := Vector2.ZERO
var _thumb := Vector2.ZERO
const _grab_radius := RADIUS + 14.0


func _ready() -> void:
        add_to_group("virtual_joystick")
        mouse_filter = Control.MOUSE_FILTER_IGNORE
        _recalc()
        resized.connect(_on_resized)


func _on_resized() -> void:
        _recalc()


func _recalc() -> void:
        _center = size * 0.5
        _thumb = _center
        queue_redraw()


func _process(_delta: float) -> void:
        # حماية: لو فُقد حدث إفلات الماوس لأي سبب نُصفّر العصا يدويًا
        if _touch_index == -2 and not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
                _release(-2)


func _input(event: InputEvent) -> void:
        if event is InputEventScreenTouch:
                if event.pressed:
                        _press(event.index, event.position)
                else:
                        _release(event.index)
        elif event is InputEventScreenDrag and event.index == _touch_index:
                _drag(event.position)
        elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
                if event.pressed:
                        _press(-2, event.position)
                else:
                        _release(-2)
        elif event is InputEventMouseMotion and _touch_index == -2:
                if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
                        _drag(event.position)


func _press(index: int, pos: Vector2) -> void:
        if _touch_index != -1:
                return
        var from_center := pos - global_position - _center
        if from_center.length() <= _grab_radius:
                _touch_index = index
                _drag(pos)


func _release(index: int) -> void:
        if index != _touch_index:
                return
        _touch_index = -1
        is_active = false
        output = Vector2.ZERO
        _thumb = _center
        queue_redraw()


func _drag(pos: Vector2) -> void:
        var v := pos - global_position - _center
        if v.length() > RADIUS:
                v = v.normalized() * RADIUS
        _thumb = _center + v
        var raw := v / RADIUS
        if raw.length() < DEADZONE:
                raw = Vector2.ZERO
        output = raw
        is_active = raw != Vector2.ZERO
        queue_redraw()


func _draw() -> void:
        draw_circle(_center, RADIUS + 4.0, Color(0.10, 0.11, 0.17, 0.50))
        draw_arc(_center, RADIUS + 4.0, 0.0, TAU, 40, Color(0.58, 0.66, 0.78, 0.7), 1.0, true)
        draw_circle(_thumb, 11.0, Color(0.92, 0.95, 0.98, 0.85))
