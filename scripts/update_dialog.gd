extends Control
## نافذة "يتوفر تحديث جديد!": تُفتح عند فحص الإصدار إن وُجد إصدار أحدث.

var _info := {}

var _body: Label


func _ready() -> void:
	visible = false
	set_anchors_preset(Control.PRESET_FULL_RECT)
	theme = UiTheme.get_theme()
	mouse_filter = Control.MOUSE_FILTER_STOP

	var dim := ColorRect.new()
	dim.color = Color(0.0, 0.0, 0.0, 0.55)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(dim)

	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", UiTheme.make_panel_style(Color(0.13, 0.15, 0.22, 0.97)))
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.custom_minimum_size = Vector2(230, 0)
	panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	panel.grow_vertical = Control.GROW_DIRECTION_BOTH
	add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 6)
	panel.add_child(vbox)

	var title := Label.new()
	title.text = "يتوفر تحديث جديد!"
	title.add_theme_font_size_override("font_size", 13)
	title.add_theme_color_override("font_color", Color(1.0, 0.85, 0.45))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(title)

	_body = Label.new()
	_body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vbox.add_child(_body)

	var buttons := HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons.add_theme_constant_override("separation", 8)
	vbox.add_child(buttons)

	var download := Button.new()
	download.text = "تحميل الآن"
	download.custom_minimum_size = Vector2(90, 22)
	download.pressed.connect(_on_download_pressed)
	buttons.add_child(download)

	var later := Button.new()
	later.text = "لاحقًا"
	later.custom_minimum_size = Vector2(60, 22)
	later.pressed.connect(_on_later_pressed)
	buttons.add_child(later)


func open(info: Dictionary) -> void:
	_info = info
	_body.text = "الإصدار الحالي: %s\nالإصدار الجديد: %s\nافتح صفحة الإصدارات ونزّل ملف APK الجديد." % [
		UpdateChecker.current_version, info.get("version", "?")
	]
	visible = true


func _on_download_pressed() -> void:
	var url := String(_info.get("apk_url", ""))
	if url.is_empty():
		url = String(_info.get("url", ""))
	if not url.is_empty():
		OS.shell_open(url)
	visible = false


func _on_later_pressed() -> void:
	visible = false
