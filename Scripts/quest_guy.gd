#2.2.9. Player can talk to NPC in the hub
#2.2.10 Player can receive quests from NPC
extends Area3D

@export var label_3d: Label3D
@export var dialogue_panel: PanelContainer
@export var dialogue_text: Label
@export var next_button: Button
@export var quest_panel: PanelContainer
@export var close_button: Button

#2.2.9. First visit shows dialogue. Later visits open the quest panel. 
#TODO: this only works when player revisit at hub. If player goes to other scene the dialogue shows up again.
var has_talked: bool = false

func _ready() -> void:
	dialogue_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dialogue_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	dialogue_text.add_theme_font_size_override("font_size", 24)

	label_3d.hide()
	_close_panels()

	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	next_button.pressed.connect(_on_next_pressed)
	close_button.pressed.connect(_close_panels)

#2.2.9. Player is in range of the NPC, so dialogue or quest are shown. 
func _on_body_entered(body: Node3D) -> void:
	if not body.is_in_group("player"):
		return

	if has_talked:
		quest_panel.show()
	else:
		dialogue_text.text = "In order to be safe, we need resource. You can go out of castles to find out materials."
		dialogue_panel.show()

#2.2.9. Player left the NPC range, so panels close. 
func _on_body_exited(body: Node3D) -> void:
	if body.is_in_group("player"):
		_close_panels()

#2.2.9
#2.2.10
#After the dialogue, shows quest panel. 
func _on_next_pressed() -> void:
	has_talked = true
	dialogue_panel.hide()
	quest_panel.show()

#2.2.9 Hides dialogue and qeust panel. 
func _close_panels() -> void:
	dialogue_panel.hide()
	quest_panel.hide()
