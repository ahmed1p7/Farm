extends Node
## ساعة اللعبة: اليوم الكامل = 8 دقائق حقيقية، مع ألوان الإضاءة للحظات اليوم.

signal minute_changed(day: int, hour: int, minute: int)
signal day_started(day: int)

const DAY_LENGTH_SECONDS := 480.0
const START_HOUR := 7.5

var day := 1
var time_hours := START_HOUR
var _last_minute := -1

# مفاتيح تلوين الشاشة حسب الساعة: [الساعة، اللون]
const TINT_KEYS := [
	[0.0, Color(0.23, 0.26, 0.42)],
	[5.0, Color(0.23, 0.26, 0.42)],
	[6.5, Color(0.52, 0.42, 0.47)],
	[8.0, Color(1.0, 1.0, 1.0)],
	[17.0, Color(1.0, 1.0, 1.0)],
	[18.5, Color(0.93, 0.72, 0.55)],
	[20.0, Color(0.23, 0.26, 0.42)],
	[24.0, Color(0.23, 0.26, 0.42)],
]


func _process(delta: float) -> void:
	time_hours += delta * 24.0 / DAY_LENGTH_SECONDS
	if time_hours >= 24.0:
		time_hours -= 24.0
		day += 1
		day_started.emit(day)
	var minute := int(time_hours * 60.0)
	if minute != _last_minute:
		_last_minute = minute
		minute_changed.emit(day, int(time_hours), minute % 60)


func get_label() -> String:
	var hour := int(time_hours) % 24
	var minute := int(time_hours * 60.0) % 60
	return "اليوم %d - %02d:%02d" % [day, hour, minute]


func tint_color() -> Color:
	for i in range(TINT_KEYS.size() - 1):
		var from_hour: float = TINT_KEYS[i][0]
		var to_hour: float = TINT_KEYS[i + 1][0]
		if time_hours >= from_hour and time_hours <= to_hour:
			var t := inverse_lerp(from_hour, to_hour, time_hours)
			var from_color: Color = TINT_KEYS[i][1]
			var to_color: Color = TINT_KEYS[i + 1][1]
			return from_color.lerp(to_color, t)
	return Color(1.0, 1.0, 1.0)
