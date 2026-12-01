extends Control

@export var walking_scene: PackedScene
@export var walk_button: Button
@export var walking_exp_scene: PackedScene
@export var walk_exp_button: Button
@export var walking_dungeon_scene: PackedScene
@export var walk_dungeon_button: Button

const LEVELING_MENU = preload("res://Scenes/leveling_menu.tscn")
const DUNGEON_ENTRANCE_MENU = preload("res://Scenes/dungeon_entrance_menu.tscn")
const EQUIPMENU = preload("res://Scenes/Equipmenu.tscn")


func _ready() -> void:
	_connect_walk_button(walk_button, walking_scene, "Walk Button")
	_connect_walk_button(walk_exp_button, walking_exp_scene, "Walk Exp Button")
	_connect_walk_button(walk_dungeon_button, walking_dungeon_scene, "Walk Dungeon Button")


func _connect_walk_button(button: Button, scene: PackedScene, label: String) -> void:
	if button == null:
		if label == "Walk Button":
			push_error("Connect the '%s' in the Inspector." % label)
		return
	button.pressed.connect(_go_to_scene.bind(scene))


func _go_to_scene(scene: PackedScene) -> void:
	if scene == null:
		push_error("Connect the walking scene in the Inspector.")
		return
	get_tree().change_scene_to_packed.call_deferred(scene)


func _on_close_button_pressed() -> void:
	queue_free()


# --- Logging out ---
# Runs when the player taps "Log Out": signs them out of their account
# (deletes the saved login so the game won't auto-log them in) and
# sends them back to the welcome screen.
func _on_log_out_button_pressed() -> void:
	$"Welcome Actions/Buttons/Log Out Button".disabled = true  # stop double taps while waiting for the server
	await Auth.sign_out()
	get_tree().change_scene_to_file("res://welcome.tscn")


func _on_dungeon_button_pressed() -> void:
	add_sibling(DUNGEON_ENTRANCE_MENU.instantiate())
	queue_free.call_deferred()


func _on_save_game_button_pressed() -> void:
	GlobalManager.save_game()


func _on_level_up_button_pressed() -> void:
	add_sibling(LEVELING_MENU.instantiate())
	queue_free.call_deferred()


func _on_manage_equipment_button_pressed() -> void:
	add_sibling(EQUIPMENU.instantiate())
	queue_free.call_deferred()
