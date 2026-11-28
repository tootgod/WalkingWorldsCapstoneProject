extends Control

var managingParty := false

@onready var roster := $Content/Scroll/Roster
@onready var upgrade_button := $Content/Upgrade
@onready var status := $Content/Status


func _ready() -> void:
	$Content/Buttons/Hire.text = "Hire Recruits"
	$Content/Buttons/Party.text = "Manage Party"
	$Content/Buttons/Hire.pressed.connect(show_menu.bind(false))
	$Content/Buttons/Party.pressed.connect(show_menu.bind(true))

	for recruit: Dictionary in GlobalManager.BAR_RECRUITS.values():
		if not recruit.has("character"):
			var character := GlobalManager.charGen.generateRandomCharacter()
			character.displayName = recruit.name
			character.passiveAbility = recruit.passive
			recruit["character"] = character

	resized.connect(update_roster_columns)
	update_roster_columns()
	refresh_menu()

func show_menu(party_view: bool) -> void:
	managingParty = party_view
	status.text = ""
	refresh_menu()


func update_roster_columns() -> void:
	roster.columns = 2 if size.x >= 520.0 else 1


func refresh_menu() -> void:
	$Content/Title.text = "Bar • Level %d" % GlobalManager.barLevel
	var names := PackedStringArray()
	for character in GlobalManager.activeCompanions:
		names.append(character.displayName)
	var party := "None selected" if names.is_empty() else ", ".join(names)
	$Content/Party.text = "Companions %d/%d\n%s" % [names.size(), GlobalManager.PARTY_LIMIT, party]

	var wood := GlobalManager.materialCount(GlobalManager.WOOD)
	var at_max := GlobalManager.barLevel >= 2
	upgrade_button.text = "Bar fully upgraded" if at_max else "Upgrade • %d Wood (%d owned)" % [GlobalManager.BAR_UPGRADE_COST, wood]
	upgrade_button.disabled = at_max or wood < GlobalManager.BAR_UPGRADE_COST

	for card in roster.get_children():
		roster.remove_child(card)
		card.queue_free()
	$Content/Buttons/Hire.disabled = not managingParty
	$Content/Buttons/Party.disabled = managingParty

	if managingParty:
		if GlobalManager.hiredRecruits.is_empty():
			status.text = "Hire a recruit first."
		for character in GlobalManager.activeCompanions:
			add_recruit_card(character)
		for character in GlobalManager.hiredRecruits:
			if not GlobalManager.activeCompanions.has(character):
				add_recruit_card(character)
	else:
		for recruit: Dictionary in GlobalManager.BAR_RECRUITS.values():
			if recruit.rank <= GlobalManager.barLevel:
				add_recruit_card(recruit.character, recruit)


func add_recruit_card(character: CharacterResource, recruit: Dictionary = {}) -> void:
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var background := StyleBoxFlat.new()
	background.bg_color = Color(0, 0, 0, 0.35)
	background.set_content_margin_all(10)
	panel.add_theme_stylebox_override("panel", background)
	roster.add_child(panel)

	var content := VBoxContainer.new()
	panel.add_child(content)
	var hired := GlobalManager.hiredRecruits.has(character)
	var in_party := GlobalManager.activeCompanions.has(character)
	var info := Label.new()
	info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var passive: PassiveAbility = character.passiveAbility
	var passive_name := passive.name if passive != null else "None listed"
	info.text = "%s\nPassive: %s" % [character.displayName, passive_name]
	if not managingParty:
		info.text = "%s • Rank %d\nPassive: %s" % [character.displayName, recruit.rank, passive_name]
	content.add_child(info)

	var button := Button.new()
	button.custom_minimum_size = Vector2(112, 44)
	button.add_theme_font_size_override("font_size", 14)
	content.add_child(button)
	if managingParty:
		button.text = "Remove from Party" if in_party else "Add to Party"
		if not in_party and GlobalManager.activeCompanions.size() >= GlobalManager.PARTY_LIMIT:
			button.text = "Party Full"
			button.disabled = true
		button.pressed.connect(_on_party_pressed.bind(character))
	elif hired:
		button.text = "Hired"
		button.disabled = true
	else:
		var material: MaterialItem = recruit.material
		var owned := GlobalManager.materialCount(material)
		var material_name := material.resource_path.get_file().get_basename().capitalize()
		button.text = "Hire • %d %s (%d owned)" % [recruit.cost, material_name, owned]
		button.disabled = owned < recruit.cost or GlobalManager.hiredRecruits.size() >= 10
		button.pressed.connect(_on_hire_pressed.bind(character, recruit))


func _on_hire_pressed(character: CharacterResource, recruit: Dictionary) -> void:
	if GlobalManager.hireRecruit(character, recruit):
		status.text = "Hired %s." % character.displayName
	refresh_menu()


func _on_party_pressed(character: CharacterResource) -> void:
	if GlobalManager.toggleCompanion(character):
		status.text = "Party updated."
	refresh_menu()

func _on_upgrade_pressed() -> void:
	if GlobalManager.upgradeBar():
		status.text = "Mage is now available to hire."
	refresh_menu()


func _on_close_pressed() -> void:
	queue_free()
