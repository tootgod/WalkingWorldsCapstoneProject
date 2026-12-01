extends Panel

var _currentPlayer:int = 1
const EQUIPMENT_SELECTION_MENU = preload("res://Scenes/equipment_selection_menu.tscn")
var equipToChange: GlobalData.equipmentType = GlobalData.equipmentType.WEAPON
var currEquipMenu:Node = null
const UNEQUIPED = preload("res://Resources/Unequiped.tres")

func _ready() -> void:
	setupChar(1)

func setupChar(num:int):
	if num == 1 and GlobalManager.playerCharacter1!= null:
		$Label.text = "Equipment of " + GlobalManager.playerCharacter1.displayName
		$Label/HBoxContainer/VBoxContainer/EquipmentChangePanel.setup(GlobalManager.playerCharacter1.equippedWeapon)
		$Label/HBoxContainer/VBoxContainer/EquipmentChangePanel2.setup(GlobalManager.playerCharacter1.equippedArmor)
		$Label/HBoxContainer/VBoxContainer/EquipmentChangePanel3.setup(GlobalManager.playerCharacter1.equippedAccessory)
	if num == 2 and GlobalManager.playerCharacter2!= null:
		$Label.text = "Equipment of " + GlobalManager.playerCharacter2.displayName
		$Label/HBoxContainer/VBoxContainer/EquipmentChangePanel.setup(GlobalManager.playerCharacter2.equippedWeapon)
		$Label/HBoxContainer/VBoxContainer/EquipmentChangePanel2.setup(GlobalManager.playerCharacter2.equippedArmor)
		$Label/HBoxContainer/VBoxContainer/EquipmentChangePanel3.setup(GlobalManager.playerCharacter2.equippedAccessory)
	if num == 3 and GlobalManager.playerCharacter3!= null:
		$Label.text = "Equipment of " + GlobalManager.playerCharacter3.displayName
		$Label/HBoxContainer/VBoxContainer/EquipmentChangePanel.setup(GlobalManager.playerCharacter3.equippedWeapon)
		$Label/HBoxContainer/VBoxContainer/EquipmentChangePanel2.setup(GlobalManager.playerCharacter3.equippedArmor)
		$Label/HBoxContainer/VBoxContainer/EquipmentChangePanel3.setup(GlobalManager.playerCharacter3.equippedAccessory)


func _on_equipment_change_panel_start_change() -> void:
	if currEquipMenu != null:
		currEquipMenu.queue_free()
	
	visible = false
	var panel:= EQUIPMENT_SELECTION_MENU.instantiate()
	
	add_sibling(panel)
	currEquipMenu = panel
	panel.equipSelected.connect(addEquip)
	panel.cancelButton.pressed.connect(cancelButtonPressed)
	panel.setup.call_deferred(GlobalData.equipmentType.WEAPON)
	equipToChange = GlobalData.equipmentType.WEAPON


func _on_equipment_change_panel_2_start_change() -> void:
	if currEquipMenu != null:
		currEquipMenu.queue_free()
	visible = false
	var panel:= EQUIPMENT_SELECTION_MENU.instantiate()
	add_sibling(panel)
	currEquipMenu = panel
	panel.equipSelected.connect(addEquip)
	panel.cancelButton.pressed.connect(cancelButtonPressed)
	panel.setup.call_deferred(GlobalData.equipmentType.ARMOR)
	equipToChange = GlobalData.equipmentType.ARMOR


func _on_equipment_change_panel_3_start_change() -> void:
	if currEquipMenu != null:
		currEquipMenu.queue_free()
	visible = false
	var panel:= EQUIPMENT_SELECTION_MENU.instantiate()
	add_sibling(panel)
	currEquipMenu = panel
	panel.equipSelected.connect(addEquip)
	panel.cancelButton.pressed.connect(cancelButtonPressed)
	panel.setup.call_deferred(GlobalData.equipmentType.ACCESSORY)
	equipToChange = GlobalData.equipmentType.ACCESSORY

func addEquip(equip:Equipment):
	if _currentPlayer == 1:
		if equipToChange == GlobalData.equipmentType.WEAPON:
			if GlobalManager.playerCharacter1.equippedWeapon != UNEQUIPED:
				GlobalManager.equipmentInventoryArray.append(GlobalManager.playerCharacter1.equippedWeapon)
			GlobalManager.playerCharacter1.equippedWeapon = equip
		if equipToChange == GlobalData.equipmentType.ARMOR:
			if GlobalManager.playerCharacter1.equippedArmor != UNEQUIPED:
				GlobalManager.equipmentInventoryArray.append(GlobalManager.playerCharacter1.equippedArmor)
			GlobalManager.playerCharacter1.equippedArmor = equip
		if equipToChange == GlobalData.equipmentType.ACCESSORY:
			if GlobalManager.playerCharacter1.equippedAccessory != UNEQUIPED:
				GlobalManager.equipmentInventoryArray.append(GlobalManager.playerCharacter1.equippedAccessory)
			GlobalManager.playerCharacter1.equippedAccessory = equip
		GlobalManager.equipmentInventoryArray.erase(equip)
	elif _currentPlayer == 2:
		if equipToChange == GlobalData.equipmentType.WEAPON:
			if GlobalManager.playerCharacter2.equippedWeapon != UNEQUIPED:
				GlobalManager.equipmentInventoryArray.append(GlobalManager.playerCharacter2.equippedWeapon)
			GlobalManager.playerCharacter2.equippedWeapon = equip
		if equipToChange == GlobalData.equipmentType.ARMOR:
			if GlobalManager.playerCharacter2.equippedArmor != UNEQUIPED:
				GlobalManager.equipmentInventoryArray.append(GlobalManager.playerCharacter2.equippedArmor)
			GlobalManager.playerCharacter2.equippedArmor = equip
		if equipToChange == GlobalData.equipmentType.ACCESSORY:
			if GlobalManager.playerCharacter2.equippedAccessory != UNEQUIPED:
				GlobalManager.equipmentInventoryArray.append(GlobalManager.playerCharacter2.equippedAccessory)
			GlobalManager.playerCharacter2.equippedAccessory = equip
		GlobalManager.equipmentInventoryArray.erase(equip)
	elif _currentPlayer == 3:
		if equipToChange == GlobalData.equipmentType.WEAPON:
			if GlobalManager.playerCharacter3.equippedWeapon != UNEQUIPED:
				GlobalManager.equipmentInventoryArray.append(GlobalManager.playerCharacter3.equippedWeapon)
			GlobalManager.playerCharacter3.equippedWeapon = equip
		if equipToChange == GlobalData.equipmentType.ARMOR:
			if GlobalManager.playerCharacter3.equippedArmor != UNEQUIPED:
				GlobalManager.equipmentInventoryArray.append(GlobalManager.playerCharacter3.equippedArmor)
			GlobalManager.playerCharacter3.equippedArmor = equip
		if equipToChange == GlobalData.equipmentType.ACCESSORY:
			if GlobalManager.playerCharacter3.equippedAccessory != UNEQUIPED:
				GlobalManager.equipmentInventoryArray.append(GlobalManager.playerCharacter3.equippedAccessory)
			GlobalManager.playerCharacter3.equippedAccessory = equip
		GlobalManager.equipmentInventoryArray.erase(equip)
	
	setupChar(_currentPlayer)
	if currEquipMenu != null:
		currEquipMenu.queue_free()
	visible = true

func cancelButtonPressed():
	if currEquipMenu != null:
		currEquipMenu.queue_free()
	visible = true

func _on_exit_button_pressed() -> void:
	queue_free()
	

func _on_back_button_pressed() -> void:
	
	if _currentPlayer == 1 and GlobalManager.playerCharacter3 != null:#go to 3
		setupChar(3)
		_currentPlayer = 3
		return
	elif _currentPlayer == 1 and GlobalManager.playerCharacter2 != null:#go to 2
		setupChar(2)
		_currentPlayer = 2
		return
		
	if _currentPlayer == 2 and GlobalManager.playerCharacter1 != null:#go to 1
		setupChar(1)
		_currentPlayer = 1
		return
	elif _currentPlayer == 2 and GlobalManager.playerCharacter3 != null:#go to 3
		setupChar(3)
		_currentPlayer = 3
		return
	
	if _currentPlayer == 3 and GlobalManager.playerCharacter2 != null:#go to 2
		setupChar(2)
		_currentPlayer = 2
		return
	elif _currentPlayer == 3 and GlobalManager.playerCharacter1 != null:#go to 1
		setupChar(1)
		_currentPlayer = 1
		return
	


func _on_next_button_pressed() -> void:
	if _currentPlayer == 1 and GlobalManager.playerCharacter2 != null:#go to 2
		setupChar(2)
		_currentPlayer = 2
		return
	elif _currentPlayer == 1 and GlobalManager.playerCharacter3 != null:#go to 3
		setupChar(3)
		_currentPlayer = 3
		return
		
	if _currentPlayer == 2 and GlobalManager.playerCharacter3 != null:#go to 3
		setupChar(3)
		_currentPlayer = 3
		return
	elif _currentPlayer == 2 and GlobalManager.playerCharacter1 != null:#go to 1
		setupChar(1)
		_currentPlayer = 1
		return
	
	if _currentPlayer == 3 and GlobalManager.playerCharacter1 != null:#go to 1
		setupChar(1)
		_currentPlayer = 1
		return
	elif _currentPlayer == 3 and GlobalManager.playerCharacter2 != null:#go to 2
		setupChar(2)
		_currentPlayer = 2
		return
	
