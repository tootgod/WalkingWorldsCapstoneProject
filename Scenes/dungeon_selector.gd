extends Panel
var dungeonRes:DungeonResource = preload("res://Resources/DefaultDungeon.tres")

func loadDungeon(dung:DungeonResource):
	$HBoxContainer/Label.text = "Dungeon\nLevel: " + str(dung.dungeonLevel)
	if dung.upgraded:
		$HBoxContainer/VBoxContainer/CenterContainer2.visible = false
	dungeonRes = dung
		


func _on_upgrade_button_pressed() -> void:
	if not dungeonRes.upgraded and GlobalManager.dungeonKeysAmount > 0:
		GlobalManager.dungeonKeysAmount -= 1
		$HBoxContainer/CenterContainer/VBoxContainer/CenterContainer2.visible = false
		dungeonRes.dungeonLevel += 1
		dungeonRes.upgraded = true
		$HBoxContainer/Label.text = "Dungeon\nLevel: " + str(dungeonRes.dungeonLevel)
	elif GlobalManager.dungeonKeysAmount <= 0:
		$HBoxContainer/CenterContainer/VBoxContainer/CenterContainer2/UpgradeButton.text = "No Key to Use"
		await get_tree().create_timer(1).timeout
		$HBoxContainer/CenterContainer/VBoxContainer/CenterContainer2/UpgradeButton.text = "Upgrade With Key"

func _on_enter_button_pressed() -> void:
	
	GlobalManager.dungeonRes = dungeonRes
	GlobalManager.dungeonsInvArray.erase(GlobalManager.dungeonRes)
	get_tree().change_scene_to_file.call_deferred(
		"res://Scenes/dungeon_scene.tscn"
	)


func _on_exit_button_pressed() -> void:
	queue_free.call_deferred()
