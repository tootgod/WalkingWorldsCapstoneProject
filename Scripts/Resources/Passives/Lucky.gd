class_name Lucky
extends PassiveAbility
##A passive to Double the Intelligence of the User



func _init(p_name = "Lucky") -> void:
	name = p_name

func do_ability_effect(input:Variant):
	if input is CharacterResource:
		input.luck = input.luck * 2
		return input
	return null
