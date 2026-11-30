extends Node
## اختبار آلي شامل لنظام التحكم والحركة والعالم — يعمل بوضع headless:
##   godot --headless --path . res://tests/test_movement.tscn
## يغطي: وجود الأكشنات، إنشاء اللاعب والعصا، الحركة بالأكشنات،
## المفاتيح الخام بدون InputMap، عصا اللمس، اصطدام الماء، مقارنة الإصدارات.

var failures := 0
var _player: CharacterBody2D


func _ready() -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	_test_actions_exist()
	await _test_scene_loads()
	await _test_action_movement()
	await _test_raw_key_fallback()
	await _test_joystick()
	await _test_water_collision()
	_test_version_compare()
	_report()


func _check(ok: bool, label: String) -> void:
	print("[%s] %s" % ["PASS" if ok else "FAIL", label])
	if not ok:
		failures += 1


func _test_actions_exist() -> void:
	for a in ["move_left", "move_right", "move_up", "move_down", "interact", "tool_action", "run", "pause"]:
		_check(InputMap.has_action(a), "الأكشن موجود: %s" % a)


func _test_scene_loads() -> void:
	# اختبار تكاملي: نحمّل المشهد الرئيسي الفعلي كما في اللعبة الحقيقية
	var main: Node = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	add_child(main)
	await get_tree().process_frame
	await get_tree().process_frame
	_player = get_tree().get_first_node_in_group("player") as CharacterBody2D
	_check(_player != null, "اللاعب أُنشئ داخل العالم")
	var joy: Control = get_tree().get_first_node_in_group("virtual_joystick")
	_check(joy != null and joy.size.x > 40.0, "عصا التحكم أُنشئت بحجم صحيح")
	var ground: Node = main.get_node_or_null("World/Ground")
	_check(ground != null, "أرضية العالم موجودة")


func _test_action_movement() -> void:
	var cases := {
		"move_right": Vector2.RIGHT,
		"move_left": Vector2.LEFT,
		"move_up": Vector2.UP,
		"move_down": Vector2.DOWN,
	}
	for action in cases:
		var start: Vector2 = _player.global_position
		Input.action_press(action)
		for i in 40:
			await get_tree().physics_frame
		Input.action_release(action)
		await get_tree().physics_frame
		var moved: Vector2 = _player.global_position - start
		_check(moved.length() > 10.0 and moved.normalized().dot(cases[action]) > 0.7,
			"الحركة تعمل عبر الأكشن: %s (تحرك %.1f بكسل)" % [action, moved.length()])


func _test_raw_key_fallback() -> void:
	# السيناريو الأسوأ: حذف كل أكشنات الحركة — يجب أن تعمل المفاتيح الخام
	for a in ["move_left", "move_right", "move_up", "move_down"]:
		InputMap.erase_action(a)
	var start: Vector2 = _player.global_position
	var ev := InputEventKey.new()
	ev.physical_keycode = KEY_D
	ev.pressed = true
	Input.parse_input_event(ev)
	for i in 40:
		await get_tree().physics_frame
	ev = InputEventKey.new()
	ev.physical_keycode = KEY_D
	ev.pressed = false
	Input.parse_input_event(ev)
	await get_tree().physics_frame
	_check(_player.global_position.x > start.x + 10.0, "المفاتيح الخام تحرك اللاعب بدون InputMap")
	InputSetup.ensure_all()
	_check(InputMap.has_action("move_right"), "InputSetup أعاد بناء الأكشنات")


func _test_joystick() -> void:
	var joy: Control = get_tree().get_first_node_in_group("virtual_joystick")
	_player = get_tree().get_first_node_in_group("player") as CharacterBody2D
	await get_tree().physics_frame
	var center: Vector2 = joy.global_position + joy.size * 0.5
	var touch := InputEventScreenTouch.new()
	touch.pressed = true
	touch.index = 0
	touch.position = center
	Input.parse_input_event(touch)
	var drag := InputEventScreenDrag.new()
	drag.index = 0
	drag.position = center + Vector2(18.0, 0.0)
	Input.parse_input_event(drag)
	await get_tree().process_frame
	await get_tree().physics_frame
	_check(joy.is_active and joy.output.x > 0.5, "العصا تعطي متجه يمين (%.2f, %.2f)" % [joy.output.x, joy.output.y])
	var start: Vector2 = _player.global_position
	for i in 30:
		await get_tree().physics_frame
	_check(_player.global_position.x > start.x + 8.0, "العصا تحرك اللاعب (وضع الهاتف)")
	var rel := InputEventScreenTouch.new()
	rel.pressed = false
	rel.index = 0
	rel.position = center
	Input.parse_input_event(rel)
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame
	_check(not joy.is_active and joy.output == Vector2.ZERO, "العصا تُصفَّر عند رفع الإصبع")


func _test_water_collision() -> void:
	# نقفز فوق حافة البركة (الخلية (20,64) فوق البركة عند (20,70)) ونتجه للأسفل
	_player.global_position = Vector2(20.0 * 16.0 + 8.0, 64.0 * 16.0 + 8.0)
	await get_tree().physics_frame
	Input.action_press("move_down")
	for i in 60:
		await get_tree().physics_frame
	Input.action_release("move_down")
	await get_tree().physics_frame
	# صف الماء الأول عند y=65*16=1040 — يجب ألا يتجاوزه اللاعب
	_check(_player.global_position.y < 1046.0,
		"البركة تصد اللاعب (توقف عند y=%.1f)" % _player.global_position.y)


func _test_version_compare() -> void:
	_check(UpdateChecker._is_newer("1.1.0", "1.0.1"), "مقارنة الإصدارات: 1.1.0 أحدث")
	_check(not UpdateChecker._is_newer("1.0.1", "1.0.1"), "مقارنة الإصدارات: نفس الإصدار ليس أحدث")
	_check(not UpdateChecker._is_newer("1.0.0", "1.0.1"), "مقارنة الإصدارات: 1.0.0 أقدم")
	_check(UpdateChecker._strip_v("v2.0.0") == "2.0.0", "تجاهل حرف v في الوسم")


func _report() -> void:
	print("========================================")
	if failures == 0:
		print("ALL TESTS PASSED — التحكم يعمل")
	else:
		print("TESTS FAILED: %d" % failures)
	get_tree().quit(1 if failures > 0 else 0)
