class_name MagicMaster
extends PassiveAbility
##A passive to Double the Intelligence of the User



func _init(p_name = "Magic Master") -> void:
	name = p_name

func do_ability_effect(input:Variant):
	if input is CharacterResource:
		print("attempt int increase")
		input.intelligence = input.intelligence * 2
		return input
	return null
