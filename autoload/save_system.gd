extends Node
## حفظ وقراءة التقدّم (JSON داخل user://) — يُحفظ تلقائيًا مع بداية كل يوم.

const SAVE_PATH := "user://farm_save.json"


func _ready() -> void:
	GameClock.day_started.connect(_on_day_started)
	load_game()


func _on_day_started(_day: int) -> void:
	save_game()


func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)


func save_game() -> void:
	var player: Node2D = get_tree().get_first_node_in_group("player")
	var player_pos: Array = []
	if player != null:
		player_pos = [player.global_position.x, player.global_position.y]
	var data := {
		"save_version": 1,
		"day": GameClock.day,
		"time_hours": GameClock.time_hours,
		"village_hp": GameState.village_hp,
		"inventory": GameState.inventory,
		"player_pos": player_pos,
	}
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(data))
		f.close()


func load_game() -> bool:
	if not has_save():
		return false
	var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if f == null:
		return false
	var data: Variant = JSON.parse_string(f.get_as_text())
	f.close()
	if typeof(data) != TYPE_DICTIONARY:
		return false
	GameClock.day = int(data.get("day", 1))
	GameClock.time_hours = float(data.get("time_hours", GameClock.START_HOUR))
	GameState.village_hp = int(data.get("village_hp", GameState.village_max_hp))
	var inv: Variant = data.get("inventory", {})
	if typeof(inv) == TYPE_DICTIONARY:
		GameState.inventory = inv
	var pos: Variant = data.get("player_pos", [])
	if typeof(pos) == TYPE_ARRAY and pos.size() == 2:
		GameState.player_spawn = Vector2(float(pos[0]), float(pos[1]))
	return true


func wipe_save() -> void:
	if has_save():
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH))
