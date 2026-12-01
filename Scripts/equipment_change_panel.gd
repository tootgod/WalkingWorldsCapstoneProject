extends Panel
var equipment:Equipment = null
@onready var equipButton: = $HBoxContainer/CenterContainer/VBoxContainer/CenterContainer/EquipButton
signal chosen(equipment:Equipment)
signal startChange
func setup(equip:Equipment):
	equipment = equip
	$HBoxContainer/CenterContainer/VBoxContainer/CenterContainer2/TextureRect.texture = equip.sprite
	$HBoxContainer/CenterContainer/VBoxContainer/NameLabel.text = equip.itemName
	$HBoxContainer/CenterContainer/VBoxContainer/LevelLabel.text = "Level: " + str(equip.equipmentLevel)
	
	if equip.bonusSpeed > 0:
		$HBoxContainer/ScrollContainer/VBoxContainer/SpeedLabel.text = "Spd: +" + str(equip.bonusSpeed)
		$HBoxContainer/ScrollContainer/VBoxContainer/SpeedLabel.visible = true
	else:$HBoxContainer/ScrollContainer/VBoxContainer/SpeedLabel.visible = false
	
	if equip.bonusDefense > 0:
		$HBoxContainer/ScrollContainer/VBoxContainer/DefLabel.text = "Def: +" + str(equip.bonusDefense)
		$HBoxContainer/ScrollContainer/VBoxContainer/DefLabel.visible = true
	else:$HBoxContainer/ScrollContainer/VBoxContainer/DefLabel.visible = false
	
	if equip.bonusWillpower > 0:
		$HBoxContainer/ScrollContainer/VBoxContainer/WillLabel.text = "Will: +" + str(equip.bonusWillpower)
		$HBoxContainer/ScrollContainer/VBoxContainer/WillLabel.visible = true
	else:$HBoxContainer/ScrollContainer/VBoxContainer/WillLabel.visible = false
	
	if equip.bonusStrength > 0:
		$HBoxContainer/ScrollContainer/VBoxContainer/StrengthLabel.text = "Str: +" + str(equip.bonusStrength)
		$HBoxContainer/ScrollContainer/VBoxContainer/StrengthLabel.visible = true
	else:$HBoxContainer/ScrollContainer/VBoxContainer/StrengthLabel.visible = false
	
	if equip.bonusIntelligence > 0:
		$HBoxContainer/ScrollContainer/VBoxContainer/IntLabel.text = "Int: +" + str(equip.bonusIntelligence)
		$HBoxContainer/ScrollContainer/VBoxContainer/IntLabel.visible = true
	else:$HBoxContainer/ScrollContainer/VBoxContainer/IntLabel.visible = false
	
	if equip.bonusMaxHealth > 0:
		$HBoxContainer/ScrollContainer/VBoxContainer/BonusHealthLabel.text = "HP: +" + str(equip.bonusMaxHealth)
		$HBoxContainer/ScrollContainer/VBoxContainer/BonusHealthLabel.visible = true
	else:$HBoxContainer/ScrollContainer/VBoxContainer/BonusHealthLabel.visible = false
	
	if equip.bonusMaxMana > 0:
		$HBoxContainer/ScrollContainer/VBoxContainer/BonusManaLabel.text = "Mana: +" + str(equip.bonusMaxMana)
		$HBoxContainer/ScrollContainer/VBoxContainer/BonusManaLabel.visible = true
	else:$HBoxContainer/ScrollContainer/VBoxContainer/BonusManaLabel.visible = false
	
	if equip.bonusSpeed > 0:
		$HBoxContainer/ScrollContainer/VBoxContainer/LuckLabel.text = "Luck: +" + str(equip.bonusLuck)
		$HBoxContainer/ScrollContainer/VBoxContainer/LuckLabel.visible = true
	else:$HBoxContainer/ScrollContainer/VBoxContainer/LuckLabel.visible = false


func _on_equip_button_pressed() -> void:
	if equipment != null:
		startChange.emit()
