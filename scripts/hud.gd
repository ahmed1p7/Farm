extends CanvasLayer
## واجهة اللعبة: ساعة اليوم + الإصدار + FPS + إشعارات + عصا لمس + زر تفاعل
## + زر إيقاف مؤقت للهاتف.
##
## تكيّف الشاشة (هذا هو الإصلاح الرئيسي):
##   - كل العناصر توضع داخل "المنطقة الآمنة" — المنطقة الخالية من النوتش
##     (كاميرا الثقب/الشق) والحواف المنحنية وشريط النظام، عبر
##     DisplayServer.get_display_safe_area() وتُعاد عند كل تغيّر حجم/دوران.
##   - العناصر مثبّتة بحواسط Anchors على حواف الشاشة، فتعمل على أي حجم،
##     أي نسبة أبعاد (20:9، 19.5:9، 16:9) وأي اتجاه (عمودي أو أفقي).
##   - تعمل دائمًا (حتى أثناء الإيقاف المؤقت) لتدير زر الإيقاف وEsc.

const MARGIN := 8.0
const JOY_SIZE := 76.0     # مربع عصا التحكم (نصف قطر 30 + حلقة 4 ×2)
const BTN_A_SIZE := 48.0   # زر التفاعل: نسيج 32×32 مرفوع ×1.5 لسهولة اللمس

var _safe: Control
var time_label: Label
var version_label: Label
var fps_label: Label
var toast_label: Label
var _toast_tween: Tween
var _joy: Control
var _btn: TouchScreenButton


func _ready() -> void:
        process_mode = Node.PROCESS_MODE_ALWAYS

        # الجذر الآمن: حوافّه تُحسب من منطقة الشاشة الآمنة عند كل تغيير.
        _safe = Control.new()
        _safe.name = "SafeRoot"
        _safe.set_anchors_preset(Control.PRESET_FULL_RECT)
        _safe.mouse_filter = Control.MOUSE_FILTER_IGNORE
        _safe.theme = UiTheme.get_theme()
        add_child(_safe)

        var panel := PanelContainer.new()
        panel.add_theme_stylebox_override("panel", UiTheme.make_panel_style())
        panel.position = Vector2(MARGIN, MARGIN)
        _safe.add_child(panel)

        time_label = Label.new()
        time_label.text = GameClock.get_label()
        panel.add_child(time_label)

        # عمود أعلى اليسار (RTL: أعلى اليمين بصريًا يبقى ثابتًا مع اللغة):
        # الإصدار ثم زر الإيقاف المؤقت ثم FPS — مثبت بأعلى يمين الشاشة.
        var right := VBoxContainer.new()
        right.anchor_left = 1.0
        right.anchor_right = 1.0
        right.offset_left = -96.0
        right.offset_right = -6.0
        right.offset_top = 4.0
        right.add_theme_constant_override("separation", 3)
        _safe.add_child(right)

        version_label = Label.new()
        version_label.text = "v%s" % UpdateChecker.current_version
        version_label.add_theme_font_size_override("font_size", 8)
        version_label.add_theme_color_override("font_color", Color(1, 1, 1, 0.7))
        version_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
        right.add_child(version_label)

        # زر الإيقاف المؤقت: مهم للهاتف — لا يوجد Esc هناك.
        var pause_btn := Button.new()
        pause_btn.text = "II"
        pause_btn.custom_minimum_size = Vector2(30, 16)
        pause_btn.add_theme_font_size_override("font_size", 8)
        pause_btn.pressed.connect(toggle_pause)
        right.add_child(pause_btn)

        fps_label = Label.new()
        fps_label.add_theme_font_size_override("font_size", 8)
        fps_label.add_theme_color_override("font_color", Color(1, 1, 1, 0.55))
        fps_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
        right.add_child(fps_label)

        # الإشعارات: عرض كامل مع لف الأسطر، تحت الساعة ومنطقة آمنة.
        toast_label = Label.new()
        toast_label.add_theme_color_override("font_color", Color(1.0, 0.95, 0.75))
        toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        toast_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
        toast_label.anchor_left = 0.0
        toast_label.anchor_right = 1.0
        toast_label.offset_left = 12.0
        toast_label.offset_right = -12.0
        toast_label.offset_top = 54.0
        toast_label.offset_bottom = 120.0
        toast_label.visible = false
        toast_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
        _safe.add_child(toast_label)

        # عصا التحكم أسفل اليسار — تعمل باللمس وبالماوس (محاكاة اللمس).
        _joy = preload("res://scripts/virtual_joystick.gd").new()
        _joy.anchor_top = 1.0
        _joy.anchor_bottom = 1.0
        _joy.offset_left = MARGIN
        _joy.offset_top = -JOY_SIZE - MARGIN
        _joy.offset_right = JOY_SIZE + MARGIN
        _joy.offset_bottom = -MARGIN
        _safe.add_child(_joy)

        # زر التفاعل أسفل اليمين — لمس فقط.
        var is_touch := DisplayServer.is_touchscreen_available()
        _btn = TouchScreenButton.new()
        _btn.texture_normal = load("res://assets/ui/button_a.png")
        _btn.action = "interact"
        _btn.scale = Vector2(1.5, 1.5)  # 32 → 48 بكسل تصميمي ≈ هدف لمس مريح
        _btn.visibility_mode = TouchScreenButton.VISIBILITY_TOUCHSCREEN_ONLY
        _safe.add_child(_btn)
        if not is_touch:
                _btn.visible = false

        var viewport := get_viewport()
        viewport.size_changed.connect(_layout)
        _layout()

        GameClock.minute_changed.connect(_on_minute_changed)
        GameClock.day_started.connect(_on_day_started)
        EventBus.toast.connect(_on_toast)


func _layout() -> void:
        if _safe == null:
                return
        _apply_safe_area()
        if _btn != null:
                # أسفل يمين المنطقة الآمنة بهامش مريح للإبهام.
                var s := _safe.size
                var inset := BTN_A_SIZE + 10.0
                _btn.position = Vector2(s.x - inset, s.y - inset)


func _apply_safe_area() -> void:
        ## يحسب حواف المنطقة الآمنة (بالنقاط التصميمية) ويطبقها على الجذر.
        if _safe == null:
                return
        var win := Vector2(DisplayServer.window_get_size())
        var vis := get_viewport().get_visible_rect().size
        if win.x <= 0.0 or win.y <= 0.0 or vis.x <= 0.0 or vis.y <= 0.0:
                return
        var scale := maxf(win.x / vis.x, win.y / vis.y)
        if scale <= 0.0:
                return
        var area := DisplayServer.get_display_safe_area()
        if area.size.x <= 0.0 or area.size.y <= 0.0:
                return  # لا معلومات حواف (وضع اختبار/خادم) — الشاشة كلها آمنة
        # على سطح المكتب قد تعيد الدالة حدود الشاشة كاملة وليس النافذة؛
        # نقبل دائمًا تقاطعها مع النافذة الفعلية فقط.
        var clipped := area.intersection(Rect2i(Vector2i.ZERO, Vector2i(win)))
        if clipped.size.x <= 0 or clipped.size.y <= 0:
                return
        var l := clipped.position.x / scale
        var t := clipped.position.y / scale
        var r := (win.x - clipped.end.x) / scale
        var b := (win.y - clipped.end.y) / scale
        _safe.offset_left = l
        _safe.offset_top = t
        _safe.offset_right = -r
        _safe.offset_bottom = -b


func toggle_pause() -> void:
        get_tree().paused = not get_tree().paused
        EventBus.toast.emit("إيقاف مؤقت" if get_tree().paused else "استئناف")


func _process(_delta: float) -> void:
        if fps_label != null:
                fps_label.text = "%d FPS" % Engine.get_frames_per_second()
        if InputMap.has_action("pause") and Input.is_action_just_pressed("pause"):
                toggle_pause()


func _on_minute_changed(_day: int, _hour: int, _minute: int) -> void:
        time_label.text = GameClock.get_label()


func _on_day_started(_day: int) -> void:
        time_label.text = GameClock.get_label()


func _on_toast(message: String) -> void:
        toast_label.text = message
        toast_label.modulate.a = 1.0
        toast_label.visible = true
        if _toast_tween != null and _toast_tween.is_valid():
                _toast_tween.kill()
        _toast_tween = create_tween()
        _toast_tween.tween_interval(1.8)
        _toast_tween.tween_property(toast_label, "modulate:a", 0.0, 0.7)
        _toast_tween.tween_callback(toast_label.hide)
