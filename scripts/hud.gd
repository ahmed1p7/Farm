extends CanvasLayer
## واجهة اللعبة: ساعة اليوم + إصدار اللعبة + أزرار اللمس للهاتف.

var time_label: Label
var version_label: Label
var _joy: Control
var _btn: TouchScreenButton


func _ready() -> void:
	var root := Control.new()
	root.name = "Root"
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.theme = UiTheme.get_theme()
	add_child(root)

	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", UiTheme.make_panel_style())
	panel.position = Vector2(4, 4)
	root.add_child(panel)

	time_label = Label.new()
	time_label.text = GameClock.get_label()
	panel.add_child(time_label)

	version_label = Label.new()
	version_label.text = "v%s" % UpdateChecker.current_version
	version_label.add_theme_font_size_override("font_size", 8)
	version_label.add_theme_color_override("font_color", Color(1, 1, 1, 0.7))
	version_label.anchor_left = 1.0
	version_label.anchor_right = 1.0
	version_label.offset_left = -100.0
	version_label.offset_right = -4.0
	version_label.offset_top = 6.0
	version_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	root.add_child(version_label)

	# أزرار اللمس (تظهر على الهاتف فقط)
	var is_touch := DisplayServer.is_touchscreen_available()

	_joy = preload("res://scripts/virtual_joystick.gd").new()
	_joy.anchor_top = 1.0
	_joy.anchor_bottom = 1.0
	_joy.offset_left = 8.0
	_joy.offset_top = -76.0
	_joy.offset_right = 76.0
	_joy.offset_bottom = -8.0
	_joy.visible = is_touch
	root.add_child(_joy)

	_btn = TouchScreenButton.new()
	_btn.texture_normal = load("res://assets/ui/button_a.png")
	_btn.action = "interact"
	_btn.visibility_mode = TouchScreenButton.VISIBILITY_TOUCHSCREEN_ONLY
	root.add_child(_btn)
	if not is_touch:
		_btn.visible = false

	var viewport := get_viewport()
	viewport.size_changed.connect(_layout_touch)
	_layout_touch()

	GameClock.minute_changed.connect(_on_minute_changed)
	GameClock.day_started.connect(_on_minute_changed)


func _layout_touch() -> void:
	if _btn == null:
		return
	var vs := get_viewport().get_visible_rect().size
	_btn.position = Vector2(vs.x - 44.0, vs.y - 44.0)


func _on_minute_changed(_day: int, _hour: int, _minute: int) -> void:
	time_label.text = GameClock.get_label()
