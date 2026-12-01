#2.2.11 Quest rewards are given once per day
#2.3.2 Walking gives resource at set intervals (1 material per 100 steps)
#2.3.4 Player can collect resources. They are aaded to the inventory.
#2.2.13. Rewards go into the inventory(to Global Manager)
extends Node

#2.6.1. Reward progress is saved here. 
const SAVE_PATH := "user://quest_rewards.cfg"

#2.3.2. Steps left over towards the next 100-steps reward. 
var walk_progress: int = 0
var dungeon_progress: int = 0
#2.2.11. Quest already done. You can't do it again. It will be op
var claimed_quests: Dictionary = {}
var _generator := MaterialItemGenerator.new()

func _ready() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) == OK:
		claimed_quests = cfg.get_value("rewards", "claimed", {})
		walk_progress = int(cfg.get_value("rewards", "walk_progress", 0))
		dungeon_progress = int(cfg.get_value("rewards", "dungeon_progress", 0))

#2.3.2
#2.3.4
#2.2.11 
#Gives materials for steps walked and for completed quests. 
#Converts steps into random materials (1 per 100 steps. The player should depend on quest but it could get extra materials by this way)
func give_walking_rewards(
	new_steps: int,
	quest_reward_id: String = "",
	quest_reward_amount: int = 1
) -> Dictionary:
	var is_quest := not quest_reward_id.is_empty()
	if new_steps <= 0 and not is_quest:
		return {}
	if is_quest and (quest_reward_amount <= 0 or claimed_quests.has(quest_reward_id)):
		return {}

	var accumulated := walk_progress + maxi(new_steps, 0)
	var reward_count := int(accumulated / 100.0)
	var remainder := accumulated % 100
	if is_quest:
		reward_count += quest_reward_amount

	var items: Array[MaterialItem] = []
	var gained: Dictionary = {}
	for i in reward_count:
		var item: MaterialItem = _generator.getRandomMaterial()
		items.append(item)
		gained[item.resource_path] = int(gained.get(item.resource_path, 0)) + 1

	var new_claims := claimed_quests.duplicate()
	if is_quest:
		new_claims[quest_reward_id] = gained

	var cfg := ConfigFile.new()
	cfg.set_value("rewards", "claimed", new_claims)
	cfg.set_value("rewards", "walk_progress", remainder)
	if cfg.save(SAVE_PATH) != OK:
		push_error("Reward save failed")
		return {}

	claimed_quests = new_claims
	walk_progress = remainder
	for item in items:
		GlobalManager.addMaterialItemToInventory(item)

	return gained

#2.3.5. Adds walked steps toward dungeon scouting and rturns how many dungeons are earned. 
func add_dungeon_steps(new_steps: int, steps_per_dungeon: int) -> int: 
	var per := maxi(steps_per_dungeon, 1)
	var total := dungeon_progress + maxi(new_steps, 0)
	var count := total / per
	dungeon_progress = total % per

	var cfg := ConfigFile.new()
	cfg.load(SAVE_PATH)
	cfg.set_value("rewards", "dungeon_progress", dungeon_progress)
	cfg.save(SAVE_PATH)
	return count
