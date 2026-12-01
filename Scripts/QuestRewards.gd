extends Node

const SAVE_PATH := "user://quest_rewards.cfg"

var walk_progress: int = 0
var claimed_quests: Dictionary = {}
var _generator := MaterialItemGenerator.new()


func _ready() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) == OK:
		claimed_quests = cfg.get_value("rewards", "claimed", {})
		walk_progress = int(cfg.get_value("rewards", "walk_progress", 0))

#2.2.11 quest
#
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
