class_name MagicResistant
extends PassiveAbility
##A passive to Double the Intelligence of the User



func _init(p_name = "Magic Resistant") -> void:
	name = p_name

func do_ability_effect(input:Variant):
	if input is CharacterResource:
		input.willpower = input.willpower * 2
		return input
	return null
