class_name MuscleMaster
extends PassiveAbility
##A passive to Double the Intelligence of the User



func _init(p_name = "Muscle Master") -> void:
	name = p_name

func do_ability_effect(input:Variant):
	if input is CharacterResource:
		input.strength = input.strength * 2
		return input
	return null
