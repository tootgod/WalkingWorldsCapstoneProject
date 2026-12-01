class_name Quickfooted
extends PassiveAbility
##A passive to Double the Intelligence of the User



func _init(p_name = "Quickfooted") -> void:
	name = p_name

func do_ability_effect(input:Variant):
	if input is CharacterResource:
		input.speed = input.speed * 2
		return input
	return null
