extends Control
func _ready() -> void:
	if GlobalManager.playerCharacter1 != null:
		$BackgroundPanel/Char1Info/CenterContainer/Char1Name.text = GlobalManager.playerCharacter1.displayName
		$BackgroundPanel/Char1Info/VBoxContainer/CurrentLevelLabel.text = "Level: " + str(GlobalManager.playerCharacter1.currentLevel)
		$BackgroundPanel/Char1Info/VBoxContainer/CurrentEXP.text = "Current Exp: " + str(GlobalManager.playerCharacter1.currentExperience)
		$BackgroundPanel/Char1Info/VBoxContainer/ToNext.text = "Next Level: " + str(GlobalManager.playerCharacter1.calcRemainingXP())
	else:
		$BackgroundPanel/Char1Info.visible
	if GlobalManager.playerCharacter2 != null:
		$BackgroundPanel/Char2Info/CenterContainer/Char1Name.text = GlobalManager.playerCharacter2.displayName
		$BackgroundPanel/Char2Info/VBoxContainer/CurrentLevelLabel.text = "Level: " + str(GlobalManager.playerCharacter2.currentLevel)
		$BackgroundPanel/Char2Info/VBoxContainer/CurrentEXP.text = "Current Exp: " + str(GlobalManager.playerCharacter2.currentExperience)
		$BackgroundPanel/Char2Info/VBoxContainer/ToNext.text = "Next Level: " + str(GlobalManager.playerCharacter2.calcRemainingXP())
	else:
		$BackgroundPanel/Char2Info.visible = false
	if GlobalManager.playerCharacter3 != null:
		$BackgroundPanel/Char3Info/CenterContainer/Char1Name.text = GlobalManager.playerCharacter3.displayName
		$BackgroundPanel/Char3Info/VBoxContainer/CurrentLevelLabel.text = "Level: " + str(GlobalManager.playerCharacter3.currentLevel)
		$BackgroundPanel/Char3Info/VBoxContainer/CurrentEXP.text = "Current Exp: " + str(GlobalManager.playerCharacter3.currentExperience)
		$BackgroundPanel/Char3Info/VBoxContainer/ToNext.text = "Next Level: " + str(GlobalManager.playerCharacter3.calcRemainingXP())
	else:
		$BackgroundPanel/Char3Info.visible = false


func _on_button_pressed() -> void:
	if GlobalManager.playerCharacter1 != null and GlobalManager.playerCharacter1.attemptLevelUp():
		$BackgroundPanel/Char1Info/VBoxContainer/CurrentLevelLabel.text = "Level: " + str(GlobalManager.playerCharacter1.currentLevel)
		$BackgroundPanel/Char1Info/VBoxContainer/CurrentEXP.text = "Current Exp: " + str(GlobalManager.playerCharacter1.currentExperience)
		$BackgroundPanel/Char1Info/VBoxContainer/ToNext.text = "Next Level: " + str(GlobalManager.playerCharacter1.calcRemainingXP())
	else:
		$BackgroundPanel/Char1Info/VBoxContainer/CenterContainer/Button.text = "Not Enough Exp"
		await get_tree().create_timer(1).timeout
		$BackgroundPanel/Char1Info/VBoxContainer/CenterContainer/Button.text = "Press to level Up"
		

		


func _on_button2_pressed() -> void:
	if GlobalManager.playerCharacter2 != null and GlobalManager.playerCharacter2.attemptLevelUp():
		$BackgroundPanel/Char2Info/VBoxContainer/CurrentLevelLabel.text = "Level: " + str(GlobalManager.playerCharacter2.currentLevel)
		$BackgroundPanel/Char2Info/VBoxContainer/CurrentEXP.text = "Current Exp: " + str(GlobalManager.playerCharacter2.currentExperience)
		$BackgroundPanel/Char2Info/VBoxContainer/ToNext.text = "Next Level: " + str(GlobalManager.playerCharacter2.calcRemainingXP())
	else:
		$BackgroundPanel/Char2Info/VBoxContainer/CenterContainer/Button.text = "Not Enough Exp"
		await get_tree().create_timer(1).timeout
		$BackgroundPanel/Char2Info/VBoxContainer/CenterContainer/Button.text = "Press to level Up"


func _on_button3_pressed() -> void:
	if GlobalManager.playerCharacter3 != null and GlobalManager.playerCharacter3.attemptLevelUp():
		$BackgroundPanel/Char3Info/VBoxContainer/CurrentLevelLabel.text = "Level: " + str(GlobalManager.playerCharacter3.currentLevel)
		$BackgroundPanel/Char3Info/VBoxContainer/CurrentEXP.text = "Current Exp: " + str(GlobalManager.playerCharacter3.currentExperience)
		$BackgroundPanel/Char3Info/VBoxContainer/ToNext.text = "Next Level: " + str(GlobalManager.playerCharacter3.calcRemainingXP())
	else:
		$BackgroundPanel/Char3Info/VBoxContainer/CenterContainer/Button.text = "Not Enough Exp"
		await get_tree().create_timer(1).timeout
		$BackgroundPanel/Char3Info/VBoxContainer/CenterContainer/Button.text = "Press to level Up"


func _on_exit_button_pressed() -> void:
	queue_free()
