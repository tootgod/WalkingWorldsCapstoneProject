#2.2.10. Player can recieve quest from NPC
#2.2.11. Daily walking quest award resource, one reward per day
#2.2.1. Quest progress uses the walk-step count from HealthSteps

extends Node

#2.2.10. Pool of quest the NPC can offer
@export var quests: Array[Quest] = []
@export var quest_list: VBoxContainer
 
#2.6.1. Quest states are saved here so they presist after closing the app. 
const SAVE_PATH := "user://walking_quests.cfg"
#No more than 3. There are about 6 quests
const DAILY_QUEST_COUNT := 3

var states: Dictionary = {}
var rows: Dictionary = {}
var steps_ready: bool = false
var quest_day: String = ""
var daily_quests: Array[Quest] = []
 
func _ready() -> void:
	load_states()
	HealthSteps.steps_updated.connect(_sync_steps)
	_sync_steps()
 
#2.2.10. Builds the quest list the player sees after talking to the NPC
func build_list() -> void:
	if quest_list == null:
		push_error("Quest List needs a VBoxContainer connection.")
		return
 
	quest_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for child in quest_list.get_children():
		quest_list.remove_child(child)
		child.queue_free()
	rows.clear()
 
	for quest in daily_quests:
		var box := VBoxContainer.new()
		quest_list.add_child(box)
 
		var label := Label.new()
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		box.add_child(label)
 
		var button := Button.new()
		button.pressed.connect(accept_quest.bind(quest.id))
		box.add_child(button)
 
		box.add_child(HSeparator.new())
		rows[quest.id] = {"label": label, "button": button}
 
	update_ui()
 
#2.2.10
#2.2.11
#Accepting a quest adds it to the list. Clamining gives the rewards.
#First press accepts the quest, a later press (once complete) claims the reward.
func accept_quest(quest_id: String) -> void:
	if quest_day != Time.get_date_string_from_system():
		_sync_steps()
		return
	if not steps_ready or not states.has(quest_id):
		return
 
	var state: Dictionary = states[quest_id]
 
	if not state["accepted"]:
		state["accepted"] = true
		save_states()
		_sync_steps()
		update_ui()
		return
 
	for quest in daily_quests:
		if quest.id != quest_id:
			continue
		if int(state["progress"]) < quest.target_steps:
			return
		var gained: Dictionary = QuestRewards.give_walking_rewards(
			0, _reward_id(quest), quest.reward_materials
		)
		if gained.is_empty():
			push_warning("[Quest] No reward given for " + quest_id)
		update_ui()
		return
 
#2.2.10. Refreshes progress and button text of each quest row. 
func update_ui() -> void:
	for quest in daily_quests:
		if not rows.has(quest.id):
			continue
 
		var state: Dictionary = states[quest.id]
		var label: Label = rows[quest.id]["label"]
		var button: Button = rows[quest.id]["button"]
 
		var accepted: bool = state["accepted"]
		var progress: int = state["progress"]
		var completed := accepted and progress >= quest.target_steps
		var reward_id := _reward_id(quest)
 
		label.text = "%s\n%s\n%d / %d steps" % [
			quest.name, quest.description, progress, quest.target_steps
		]
 
		if QuestRewards.claimed_quests.has(reward_id):
			button.text = "Quest Complete"
			button.disabled = true
			label.text += "\nReward claimed"
			var receipt: Variant = QuestRewards.claimed_quests[reward_id]
			if receipt is Dictionary:
				for path in receipt:
					label.text += "\n%s +%d" % [
						str(path).get_file().get_basename(), int(receipt[path])
					]
		elif completed:
			button.text = "Complete!"
			button.disabled = not steps_ready
		elif accepted:
			button.text = "Processing"
			button.disabled = true
		elif not steps_ready:
			button.text = "Connecting walking data"
			button.disabled = true
		else:
			button.text = "Accept"
			button.disabled = false
 
#2.6.1. Saves quest progress
func save_states() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("quests", "states", states)
	cfg.set_value("quests", "day", quest_day)
	var error := cfg.save(SAVE_PATH)
	if error != OK:
		push_error("Quest save failed: %s" % error)
 
#2.6.1. Restores quest progress
func load_states() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) != OK:
		return
 
	quest_day = str(cfg.get_value("quests", "day", ""))
	var saved_states: Variant = cfg.get_value("quests", "states", {})
	if saved_states is Dictionary:
		states = saved_states
 
#2.2.1
#2.2.10
#Updates progress of accepted quests from today's step count(Health Connect)
#Different from phone censor
func _sync_steps() -> void:
	_refresh_daily_quests()
 
	var was_ready := steps_ready
	steps_ready = (
		HealthSteps.step_data_ready
		and HealthSteps.last_step_date == Time.get_date_string_from_system()
	)
	var ui_changed := steps_ready != was_ready
	var progress_changed := false
 
	if steps_ready:
		var today_steps := maxi(HealthSteps.last_step_count, 0)
		for quest in daily_quests:
			var state: Dictionary = states[quest.id]
			if not state["accepted"]:
				continue
			var progress := mini(today_steps, quest.target_steps)
			if state["progress"] != progress:
				state["progress"] = progress
				progress_changed = true
 
	if progress_changed:
		save_states()
	if progress_changed or ui_changed:
		update_ui()
 
#2.2.11. Reward key, so a quest apys out only once per day. 
func _reward_id(quest: Quest) -> String:
	return "daily_quest:%s:%s" % [quest.id, Time.get_date_string_from_system()]
 
#2.2.11. Daily quest refresh every day. 
# Picks the same 3 quests for the whole day (seeded by the date).
func _refresh_daily_quests() -> void:
	var today := Time.get_date_string_from_system()
	if quest_day == today and not daily_quests.is_empty():
		return
 
	if quest_day != today:
		quest_day = today
		states.clear()
 
	var candidates: Dictionary = {}
	for quest in quests:
		if quest == null or quest.id.is_empty():
			continue
		if candidates.has(quest.id):
			push_warning("Duplicate quest ID: " + quest.id)
			continue
		candidates[quest.id] = quest
 
	var ids: Array = candidates.keys()
	ids.sort()
 
	var rng := RandomNumberGenerator.new()
	rng.seed = today.hash()
 
	daily_quests.clear()
	for i in mini(DAILY_QUEST_COUNT, ids.size()):
		var quest_id: String = ids.pop_at(rng.randi_range(0, ids.size() - 1))
		daily_quests.append(candidates[quest_id])
		if not states.has(quest_id):
			states[quest_id] = {"accepted": false, "progress": 0}
 
	build_list()
	save_states()
