extends Node
## المشهد الرئيسي: العالم + طبقة الواجهة + نافذة التحديث.

const HudScript := preload("res://scripts/hud.gd")
const UpdateDialogScript := preload("res://scripts/update_dialog.gd")


func _ready() -> void:
	var ui: CanvasLayer = $UI

	var hud: CanvasLayer = HudScript.new()
	hud.name = "HUD"
	ui.add_child(hud)

	var dialog: Control = UpdateDialogScript.new()
	dialog.name = "UpdateDialog"
	ui.add_child(dialog)
	UpdateChecker.update_available.connect(dialog.open)
