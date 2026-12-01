extends Control
const EQUIPMENT_SELECTION_PANEL = preload("res://Scenes/equipment_selection_panel.tscn")

signal equipSelected(equip:Equipment)
var equipType:GlobalData.equipmentType

@onready var cancelButton: Button = $Panel/Button

func _ready() -> void:
	pass

func setup(type:GlobalData.equipmentType):
	equipType = type
	var f := false
	for equip in GlobalManager.equipmentInventoryArray:
		if equip.equipType == type:
			print("hi")
			var pan: = EQUIPMENT_SELECTION_PANEL.instantiate()
			pan.setup(equip)
			$Panel/EquipmentSetup/VBoxContainer.add_child(pan)
			pan.chosen.connect(equipmentChosen)
			f = true
	
	if f == false:
		$Panel/Label.text = "No Equipment found"

func equipmentChosen(equip:Equipment):
	equipSelected.emit(equip)
