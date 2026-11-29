extends Control
## عصا التحكم الافتراضية: تعمل باللمس على الهاتف وبالماوس على الكمبيوتر.
##
## تستقبل الأحداث عبر _input مباشرة (وليس _gui_input) مع اختبار نطاق يدوي —
## بهذا يصل كل حدث لمس مضمونًا مهما تغيّرت طبقات الواجهة أو ترتيب بنائها.
## تسجل نفسها في مجموعة virtual_joystick ويقرأ اللاعب output/is_active.

const RADIUS := 26.0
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


def _input(event: InputEvent) -> void:
