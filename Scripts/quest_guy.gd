extends Area3D

@export var label_3d: Label3D
@export var dialogue_panel: PanelContainer
@export var dialogue_text: Label
@export var next_button: Button
@export var quest_panel: PanelContainer
@export var close_button: Button

var has_talked: bool = false

#2.2.10
#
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


func _on_body_entered(body: Node3D) -> void:
	if not body.is_in_group("player"):
		return

	if has_talked:
		quest_panel.show()
	else:
		dialogue_text.text = "In order to be safe, we need resource. You can go out of castles to find out materials."
		dialogue_panel.show()


func _on_body_exited(body: Node3D) -> void:
	if body.is_in_group("player"):
		_close_panels()


func _on_next_pressed() -> void:
	has_talked = true
	dialogue_panel.hide()
	quest_panel.show()


func _close_panels() -> void:
	dialogue_panel.hide()
	quest_panel.hide()
