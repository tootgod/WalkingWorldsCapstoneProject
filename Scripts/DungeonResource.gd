class_name DungeonResource
extends Resource

@export var dungeonLevel:int = 1:
	set(value):
		dungeonLevel = max(1,value)
@export var upgraded:bool = false
