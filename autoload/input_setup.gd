extends Node
## InputSetup: شبكة أمان نهائية للتحكم.
## إذا فُقد قسم [input] من project.godot (أشهر سبب لتعطل التحكم بعد نقل
## المشروع أو نسخه يدويًا) تُنشأ كل الأكشنات تلقائيًا عند التشغيل،
## مع إضافة محاور يد التحكم (Left Stick) لأكشنات الحركة.

const KEY_ACTIONS := {
	"move_left": [KEY_A, KEY_LEFT],
	"move_right": [KEY_D, KEY_RIGHT],
	"move_up": [KEY_W, KEY_UP],
	"move_down": [KEY_S, KEY_DOWN],
	"interact": [KEY_E],
	"tool_action": [KEY_SPACE],
	"run": [KEY_SHIFT],
	"pause": [KEY_ESCAPE],
}

const AXIS_ACTIONS := {
	"move_left": [JOY_AXIS_LEFT_X, -1.0],
	"move_right": [JOY_AXIS_LEFT_X, 1.0],
	"move_up": [JOY_AXIS_LEFT_Y, -1.0],
	"move_down": [JOY_AXIS_LEFT_Y, 1.0],
}


func _ready() -> void:
	ensure_all()


func ensure_all() -> void:
	for action in KEY_ACTIONS.keys():
		if not InputMap.has_action(action):
			InputMap.add_action(action)
			for key in KEY_ACTIONS[action]:
				var ev := InputEventKey.new()
				ev.physical_keycode = key
				InputMap.action_add_event(action, ev)
	for action in AXIS_ACTIONS.keys():
		if not InputMap.has_action(action):
			continue
		var axis: int = AXIS_ACTIONS[action][0]
		var value: float = AXIS_ACTIONS[action][1]
		var found := false
		for ev in InputMap.action_get_events(action):
			if ev is InputEventJoypadMotion and ev.axis == axis and signf(ev.axis_value) == signf(value):
				found = true
				break
		if not found:
			var je := InputEventJoypadMotion.new()
			je.axis = axis
			je.axis_value = value
			InputMap.action_add_event(action, je)
