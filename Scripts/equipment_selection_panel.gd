extends Panel
var equipment:Equipment = null
@onready var equipButton: = $HBoxContainer/CenterContainer/VBoxContainer/CenterContainer/EquipButton
signal chosen(equipment:Equipment)
func setup(equip:Equipment):
	equipment = equip
	$HBoxContainer/CenterContainer/VBoxContainer/CenterContainer2/TextureRect.texture = equip.sprite
	$HBoxContainer/CenterContainer/VBoxContainer/NameLabel.text = equip.itemName
	$HBoxContainer/CenterContainer/VBoxContainer/LevelLabel.text = "Level: " + str(equip.equipmentLevel)
	
	if equip.bonusSpeed > 0:
		$HBoxContainer/ScrollContainer/VBoxContainer/SpeedLabel.text = "Spd: +" + str(equip.bonusSpeed)
	else:$HBoxContainer/ScrollContainer/VBoxContainer/SpeedLabel.queue_free()
	
	if equip.bonusDefense > 0:
		$HBoxContainer/ScrollContainer/VBoxContainer/DefLabel.text = "Def: +" + str(equip.bonusDefense)
	else:$HBoxContainer/ScrollContainer/VBoxContainer/DefLabel.queue_free()
	
	if equip.bonusWillpower > 0:
		$HBoxContainer/ScrollContainer/VBoxContainer/WillLabel.text = "Will: +" + str(equip.bonusWillpower)
	else:$HBoxContainer/ScrollContainer/VBoxContainer/WillLabel.queue_free()
	
	if equip.bonusStrength > 0:
		$HBoxContainer/ScrollContainer/VBoxContainer/StrengthLabel.text = "Str: +" + str(equip.bonusStrength)
	else:$HBoxContainer/ScrollContainer/VBoxContainer/StrengthLabel.queue_free()
	
	if equip.bonusIntelligence > 0:
		$HBoxContainer/ScrollContainer/VBoxContainer/IntLabel.text = "Int: +" + str(equip.bonusIntelligence)
	else:$HBoxContainer/ScrollContainer/VBoxContainer/IntLabel.queue_free()
	
	if equip.bonusMaxHealth > 0:
		$HBoxContainer/ScrollContainer/VBoxContainer/BonusHealthLabel.text = "HP: +" + str(equip.bonusMaxHealth)
	else:$HBoxContainer/ScrollContainer/VBoxContainer/BonusHealthLabel.queue_free()
	
	if equip.bonusMaxMana > 0:
		$HBoxContainer/ScrollContainer/VBoxContainer/BonusManaLabel.text = "Mana: +" + str(equip.bonusMaxMana)
	else:$HBoxContainer/ScrollContainer/VBoxContainer/BonusManaLabel.queue_free()
	
	if equip.bonusSpeed > 0:
		$HBoxContainer/ScrollContainer/VBoxContainer/LuckLabel.text = "Luck: +" + str(equip.bonusLuck)
	else:$HBoxContainer/ScrollContainer/VBoxContainer/LuckLabel.queue_free()


func _on_equip_button_pressed() -> void:
	if equipment != null:
		chosen.emit(equipment)
