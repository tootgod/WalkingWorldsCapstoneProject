extends Node

const SWORD = preload("res://Resources/sword.tres")
const WAND = preload("res://Resources/wand.tres")
const IRON_ARMOR = preload("res://Resources/iron_armor.tres")
var CRAFTABLE_EQUIPMENT: Array[Equipment] = []

const IRON = preload("res://Resources/MaterialItems/Iron.tres")
const WOOD = preload("res://Resources/MaterialItems/Wood.tres")
const IRON_WOOD = preload("res://Resources/Materials/IronWood.tres")
const MAGIC_MASTER = preload("res://Resources/Passives/MagicMaster.tres")
const MUSCLE_MASTER = preload("res://Resources/Passives/MuscleMaster.tres")

const BAR_UPGRADE_COST = 2
const PARTY_LIMIT = 2
var BAR_RECRUITS = {
	&"warrior": {"name": "Warrior", "rank": 1, "passive": MUSCLE_MASTER, "material": IRON, "cost": 2},
	&"novice_wizard": {"name": "Novice Wizard", "rank": 1, "passive": MAGIC_MASTER, "material": WOOD, "cost": 2},
	&"mage": {"name": "Mage", "rank": 2, "passive": MAGIC_MASTER, "material": IRON_WOOD, "cost": 2},
}
var barLevel := 1
const DEFAULT_OUTFIT = {
	"shirt": "Original",
	"pants": "Original",
	"hair": "Original",
}
var outfit_colors: Dictionary = DEFAULT_OUTFIT.duplicate()
var hiredRecruits: Array[CharacterResource] = []#limit of 10
var activeCompanions: Array[CharacterResource] = []
var equipmentInventoryArray: Array[Equipment] = []
# Starter supplies until walking and dungeon rewards populate the inventory.
var materialInventoryDictonary: Dictionary[MaterialItem, int] = {
	IRON: 6,
	WOOD: 4,
	IRON_WOOD: 3,
}
var charGen:CharacterResourceGenerator = CharacterResourceGenerator.new()
var stepCount: int=0

#This represent the players in the party
#Null means no character in that slot
var playerCharacter1:CharacterResource = charGen.generateRandomCharacter()#Unchanging player 1
#These are the hired characters
var playerCharacter2:CharacterResource = null
var playerCharacter3:CharacterResource = null

var oldCamera:Camera3D
var currentBattle:Node3D
var dungeonRes:DungeonResource = preload("res://Resources/DefaultDungeon.tres")
var dungeonKeysAmount:int = 0:
	set(value):
		dungeonKeysAmount = value
		dungeonKeysChanged.emit()
signal dungeonKeysChanged
var dungGen:DungeonResourceGenerator = DungeonResourceGenerator.new()
var dungeonsInvArray:Array[DungeonResource] = [dungGen.generateDungeonResource(1),dungGen.generateDungeonResource(2),dungGen.generateDungeonResource(3)]

signal momentumChanged(newMomentum:int)
var momentum:int:
	set(value):
		momentum = clamp(value,0,300)
		momentumChanged.emit(momentum)


var playerLevel: int:
	get:
		return playerCharacter1.currentLevel


func addMaterialItemToInventory(newItem:MaterialItem):
	if materialInventoryDictonary.has(newItem):
		materialInventoryDictonary[newItem] += 1
	else:
		materialInventoryDictonary.get_or_add(newItem,1)


func materialCount(material: MaterialItem) -> int:
	return materialInventoryDictonary.get(material, 0)


func hasMaterials(equipment: Equipment) -> bool:
	for cost in equipment.costArray:
		if materialCount(cost.material) < cost.amount:
			return false
	return true


func spendMaterials(equipment: Equipment) -> void:
	for cost in equipment.costArray:
		materialInventoryDictonary[cost.material] -= cost.amount


func craftEquipment(recipe: Equipment) -> bool:
	if not CRAFTABLE_EQUIPMENT.has(recipe) or playerLevel < recipe.weaponRank or not hasMaterials(recipe):
		return false
	var item: Equipment = recipe.duplicate()
	item.equipmentLevel = 1
	spendMaterials(recipe)
	equipmentInventoryArray.append(item)
	return true


func upgradeEquipment(item: Equipment) -> bool:
	if not equipmentInventoryArray.has(item) or item.costArray.is_empty() or not hasMaterials(item):
		return false
	spendMaterials(item)
	item.equipmentLevel += 1
	return true


func hireRecruit(character: CharacterResource, recruit: Dictionary) -> bool:
	if character == null or hiredRecruits.has(character):
		return false
	if hiredRecruits.size() >= 10:
		return false
	if barLevel < recruit.rank:
		return false
	if not spendMaterial(recruit.material, recruit.cost):
		return false
	hiredRecruits.append(character)
	return true


func toggleCompanion(character: CharacterResource) -> bool:
	if not hiredRecruits.has(character):
		return false
	if activeCompanions.has(character):
		activeCompanions.erase(character)
	elif activeCompanions.size() < PARTY_LIMIT:
		activeCompanions.append(character)
	else:
		return false
	playerCharacter2 = null
	playerCharacter3 = null
	if activeCompanions.size() >= 1:
		playerCharacter2 = activeCompanions[0]
	if activeCompanions.size() >= 2:
		playerCharacter3 = activeCompanions[1]
	return true


func upgradeBar() -> bool:
	if barLevel >= 2 or not spendMaterial(WOOD, BAR_UPGRADE_COST):
		return false
	barLevel = 2
	return true


func spendMaterial(material: MaterialItem, amount: int) -> bool:
	if materialCount(material) < amount:
		return false
	materialInventoryDictonary[material] -= amount
	return true


func loadBattle(battleScene:PackedScene):
	oldCamera = get_viewport().get_camera_3d()
	oldCamera.current = false
	
	if battleScene.can_instantiate():
		currentBattle = battleScene.instantiate()
	get_tree().current_scene.add_child(currentBattle)
	currentBattle.position.y += 1000
	for child in currentBattle.get_children():
		if child is Camera3D:
			child.current = true
			break
	
func unloadBattle():
	currentBattle.queue_free.call_deferred()
	oldCamera.current = true
	
func _ready() -> void:
	var generator := EquipmentItemGenerator.new()
	var pictures := []
	loadGame()
	while pictures.size() < 38:
		var rank := 1 if pictures.size() % 3 < 2 else 2
		var item := generator.generateRandomEquipment(rank)

		if not pictures.has(item.sprite):
			pictures.append(item.sprite)
			CRAFTABLE_EQUIPMENT.append(item)

	generator.free()
	
	
	
func save_outfit(colors: Dictionary) -> bool:
	var token := await Auth.get_access_token()
	if token.is_empty():
		return false

	var result := await Auth._request(
		"/rest/v1/rpc/save_outfit",
		HTTPClient.METHOD_POST,
		{"colors": colors},
		token
	)
	return result.ok


func load_outfit() -> bool:
	var token := await Auth.get_access_token()
	if token.is_empty():
		return false

	var result := await Auth._request(
		"/rest/v1/rpc/load_game_progress",
		HTTPClient.METHOD_POST,
		{},
		token
	)
	if not result.ok or not result.data is Dictionary:
		return false

	var colors: Dictionary = result.data.get("outfit", {})
	outfit_colors = DEFAULT_OUTFIT.duplicate()
	outfit_colors.merge(colors, true)
	return true

func save_game():
	var saveGame:SaveGame = SaveGame.new()
	saveGame.CRAFTABLE_EQUIPMENT = CRAFTABLE_EQUIPMENT
	saveGame.equipmentInventoryArray = equipmentInventoryArray
	saveGame.playerCharacter1 = playerCharacter1
	saveGame.playerCharacter2 = playerCharacter2
	saveGame.playerCharacter3 = playerCharacter3
	saveGame.dungeonKeyAmount = dungeonKeysAmount
	var error = ResourceSaver.save(saveGame,"user://saveGame.tres")
	
func loadGame():
	var data = load("user://saveGame.tres") as SaveGame
	if data:
		CRAFTABLE_EQUIPMENT = data.CRAFTABLE_EQUIPMENT 
		equipmentInventoryArray = data.equipmentInventoryArray
		playerCharacter1 = data.playerCharacter1 
		playerCharacter2 = data.playerCharacter2 
		playerCharacter3 = data.playerCharacter3 
		dungeonKeysAmount = data.dungeonKeyAmount

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED \
			or what == NOTIFICATION_WM_CLOSE_REQUEST:
		save_game()
