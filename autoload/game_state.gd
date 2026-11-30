extends Node
## حالة اللعبة العامة: اليوم، صحة القرية، المخزون.

var day := 1
var village_hp := 100
var village_max_hp := 100
var player_spawn := Vector2.ZERO
var inventory := {}


func new_game() -> void:
	day = 1
	village_hp = village_max_hp
	player_spawn = Vector2.ZERO
	inventory.clear()


func add_item(item_id: String, amount: int = 1) -> void:
	inventory[item_id] = int(inventory.get(item_id, 0)) + amount


func take_item(item_id: String, amount: int = 1) -> bool:
	var have := int(inventory.get(item_id, 0))
	if have < amount:
		return false
	inventory[item_id] = have - amount
	return true
