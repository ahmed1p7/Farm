extends Node
## مركز الإشارات العامة: يفصل الأنظمة عن بعضها (المرحلة 1: تعريفات مستقبلية).

signal toast(message: String)
signal crop_planted(cell: Vector2i, crop_id: String)
signal crop_harvested(cell: Vector2i, crop_id: String, amount: int)
signal tool_used(tool_id: String)
signal village_hp_changed(current: int, maximum: int)
signal night_fall_started(day: int)
signal dawn_reached(day: int)
signal enemy_killed(enemy_id: String)
signal wave_started(day: int, wave_index: int)
