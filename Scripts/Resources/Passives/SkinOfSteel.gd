class_name SkinOfSteel
extends PassiveAbility
##A passive to Double the Intelligence of the User



func _init(p_name = "Skin of Steel") -> void:
	name = p_name

func do_ability_effect(input:Variant):
	if input is CharacterResource:
		input.defense = input.defense * 2
		return input
	return null
