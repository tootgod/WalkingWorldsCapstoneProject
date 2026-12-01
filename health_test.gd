extends Node

signal steps_updated

const SAVE_PATH := "user://save.cfg"
const POLL_INTERVAL := 2.0

# Read by other scripts (walking_mode.gd, quest_manager.gd).
var step_data_ready: bool = false
var total_steps: int = 0
var last_step_count: int = 0
var last_step_date: String = ""

var health
var poll_timer: Timer
var is_refreshing := false
var _setting_up := false


func _ready() -> void:
	load_data()
	_try_start()


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_RESUMED:
		if poll_timer == null:
			# Not connected yet (permission denied, Health Connect just installed, etc.).
			_try_start()
		else:
			refresh_steps()
			poll_timer.start()
	elif what == NOTIFICATION_APPLICATION_PAUSED and poll_timer:
		poll_timer.stop()


# Connect to Health Connect, do a first read, then start polling.
# _setting_up stays true for the whole sequence so a resume cannot start it twice.
func _try_start() -> void:
	if _setting_up or poll_timer:
		return
	_setting_up = true
	if await setup_health():
		await refresh_steps()
		_start_polling()
	_setting_up = false


func _start_polling() -> void:
	poll_timer = Timer.new()
	poll_timer.wait_time = POLL_INTERVAL
	poll_timer.timeout.connect(refresh_steps)
	add_child(poll_timer)
	poll_timer.start()


func setup_health() -> bool:
	if OS.get_name() != "Android":
		print("Not running on Android - Health Connect skipped")
		return false

	if not Engine.has_singleton("HealthConnect"):
		push_warning("HealthConnect plugin not found. Check export preset: Use Gradle Build must be on.")
		return false

	health = Engine.get_singleton("HealthConnect")

	# 1 = unsupported, 2 = install/update needed, 3 = available
	var status: int = health.getSdkStatusCode()
	if status != 3:
		print("Health Connect not available, status=", status)
		if status == 2:
			health.openHealthConnectInstall()
		return false

	# The permission launcher registers on activity creation and may not be ready yet.
	var waited := 0.0
	while not health.isPermissionLauncherReady() and waited < 5.0:
		await get_tree().create_timer(0.25).timeout
		waited += 0.25
	if not health.isPermissionLauncherReady():
		print("Permission launcher never became ready: ", health.getLastError())
		return false

	health.updatePermissionStatus()
	await get_tree().create_timer(1.0).timeout

	if not health.hasStepPermission():
		health.requestStepPermission()

		for i in range(30):
			await get_tree().create_timer(1.0).timeout
			health.updatePermissionStatus()
			await get_tree().create_timer(0.2).timeout
			if health.hasStepPermission():
				break

	if not health.hasStepPermission():
		print("Step permission NOT granted. lastError=", health.getLastError())
		return false

	return true


func refresh_steps() -> void:
	if is_refreshing:
		return
	is_refreshing = true
	var steps := await _read_today_steps()
	is_refreshing = false
	if steps < 0:
		return

	var new_steps := calculate_new_steps(steps)
	total_steps += new_steps
	step_data_ready = true

	if new_steps > 0:
		save_data()
	steps_updated.emit()


# Returns today's step count, or -1 on error/timeout.
func _read_today_steps() -> int:
	health.updateTodaySteps()

	var waited := 0.0
	while not health.isTodayStepsReady() \
			and health.getLastError() == "" \
			and waited < 8.0:
		await get_tree().create_timer(0.3).timeout
		waited += 0.3

	var err: String = health.getLastError()
	if err != "":
		push_warning("Health Connect error: " + err)
		return -1

	if not health.isTodayStepsReady():
		push_warning("Timed out waiting for steps")
		return -1

	return int(health.getTodaySteps())


# Steps gained since the last read. Starts over on a new day.
func calculate_new_steps(current_steps: int) -> int:
	var today := Time.get_date_string_from_system()
	var new_steps := current_steps

	if last_step_date == today:
		new_steps = maxi(current_steps - last_step_count, 0)
		current_steps = maxi(current_steps, last_step_count)

	last_step_date = today
	last_step_count = current_steps
	return new_steps


func save_data() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("save", "total_steps", total_steps)
	cfg.set_value("save", "last_step_count", last_step_count)
	cfg.set_value("save", "last_step_date", last_step_date)

	var error := cfg.save(SAVE_PATH)
	if error != OK:
		push_error("Save failed: %s" % error)


func load_data() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) != OK:
		return

	total_steps = int(cfg.get_value("save", "total_steps", 0))
	last_step_count = int(cfg.get_value("save", "last_step_count", 0))
	last_step_date = str(cfg.get_value("save", "last_step_date", ""))
