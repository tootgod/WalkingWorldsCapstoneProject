extends Control

const DYE_SHADER = preload("res://Scripts/tailor_colors.gdshader")
const COLORS = {
	"Original": Color.TRANSPARENT, "Blue": Color.SKY_BLUE, "Green": Color.SEA_GREEN,
	"Red": Color.INDIAN_RED, "Gold": Color.GOLDENROD, "Brown": Color.SADDLE_BROWN,
	"Black": Color("#302e36"), "White": Color.IVORY,
	"Purple": Color("#9155ce"), "Pink": Color("#f080ae"), "Teal": Color("#159b98"),
	"Orange": Color("#f08a32"), "Navy": Color("#263d78"), "Mint": Color("#82d7ab"),
}

@onready var panel = $"Welcome Actions/WardrobePanel"
@onready var player = get_tree().get_first_node_in_group("player")
var materials: Array[ShaderMaterial] = []

func _open_wardrobe() -> void:
	if player == null:
		return
	$"Welcome Actions/Wardrobe".hide()
	$Title.hide()
	panel.show()
	var preview = panel.get_node("Preview/Viewport/Character")
	for mesh in player.get_node("character-female-e2").find_children("*", "MeshInstance3D", true, false):
		var material = mesh.get_surface_override_material(0) as ShaderMaterial
		if material == null or material.shader != DYE_SHADER:
			var original = mesh.get_active_material(0) as BaseMaterial3D
			material = ShaderMaterial.new()
			material.shader = DYE_SHADER
			material.set_shader_parameter("palette", original.albedo_texture)
			material.set_shader_parameter("head", mesh.name == &"head-mesh")
			mesh.set_surface_override_material(0, material)
		materials.append(material)
		preview.find_child(mesh.name, true, false).set_surface_override_material(0, material)
	for button in panel.get_node("Colors").get_children():
		var part = String(button.name).to_lower()
		button.text = "%s: %s" % [button.name, player.get_meta(part + "_dye", "Original")]
		button.pressed.connect(_cycle_color.bind(button, part))

func _cycle_color(button: Button, part: String) -> void:
	var names := COLORS.keys()
	var current: String = GlobalManager.outfit_colors[part]
	var next_color: String = names[(names.find(current) + 1) % names.size()]
	var colors := GlobalManager.outfit_colors.duplicate()
	colors[part] = next_color
	for option in panel.get_node("Colors").get_children():
		option.disabled = true
	$"Close Button".disabled = true
	var saved := await GlobalManager.save_outfit(colors)
	for option in panel.get_node("Colors").get_children():
		option.disabled = false
	$"Close Button".disabled = false
	if not saved:
		button.text = "%s: Retry" % button.name
		return

	GlobalManager.outfit_colors = colors
	player.set_meta(part + "_dye", next_color)
	for material in materials:
		material.set_shader_parameter(part, COLORS[next_color])
	button.text = "%s: %s" % [button.name, next_color]


static func apply_saved_outfit(town_player: Node) -> void:
	var model := town_player.get_node("character-female-e2")
	for mesh in model.find_children("*", "MeshInstance3D", true, false):
		var original := mesh.get_active_material(0) as BaseMaterial3D
		if original == null:
			continue

		var material := ShaderMaterial.new()
		material.shader = DYE_SHADER
		material.set_shader_parameter("palette", original.albedo_texture)
		material.set_shader_parameter("head", mesh.name == &"head-mesh")

		for part in GlobalManager.outfit_colors:
			var color_name: String = GlobalManager.outfit_colors[part]
			material.set_shader_parameter(part, COLORS.get(color_name, Color.TRANSPARENT))
			town_player.set_meta(part + "_dye", color_name)

		mesh.set_surface_override_material(0, material)
