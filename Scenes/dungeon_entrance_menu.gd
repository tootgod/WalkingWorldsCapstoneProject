extends Control
const DUNGEON_SELECTOR = preload("res://Scenes/dungeon_selector.tscn")

func _ready() -> void:
	updateKeyLabel()
	GlobalManager.dungeonKeysChanged.connect(updateKeyLabel)
	
	for dung in GlobalManager.dungeonsInvArray:
		addDungeonSelector(dung)

func updateKeyLabel():
	$KeyLabel.text = "Dungeon Keys: " + str(GlobalManager.dungeonKeysAmount)

func addDungeonSelector(dungeon:DungeonResource):
	var select:= DUNGEON_SELECTOR.instantiate()
	select.loadDungeon(dungeon)
	
	$ScrollContainer/VBoxContainer.add_child(select)

func _on_exit_button_pressed() -> void:
	queue_free.call_deferred()
