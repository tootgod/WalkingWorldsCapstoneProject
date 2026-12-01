#2.2.16 player enters the walking scene.
#2.2.12 the player's saved look is shown on the walking character. 
#2.2.1 steps walked are displayed.
#2.3.1 reward_type selects what the palyer collects while walking.
#2.3.2 rewards are given while walking and a notification popup is shown. 
#2.3.4 resources are added to the inventory. 
#2.3.5 dungeons are scouted and added to the dungeon inventory.
#2.3.6 the current character gains exprience by walking.
#2.3.7 the palyer can go back to the hub

extends Node3D
 
@export var distance_label: Label
@export var steps_label: Label
@export var back_button: Button
@export var reward_anchor: Node3D
@export var spin_degrees_per_second: float = 15.0

#2.2.1. Phone motion sensor, The walking mode needs live steps. The polling from health connect were slow
#Which this only shows when user walks with walking mode. The actual rewards based on health connct
@export_group("Motion Sensor")
@export var use_motion_sensor: bool = true
@export var step_threshold: float = 1.2
@export var stop_after_seconds: float = 1.5
@export_group("")
 
#2.3.1. Resource type
enum RewardType { MATERIALS, XP, DUNGEON }

@export_group("Rewards")
@export var reward_type: RewardType = RewardType.MATERIALS
@export var xp_per_step: int = 1
@export var steps_per_dungeon: int = 10 #temp
@export var dungeon_level: int = 1
@export_group("")

#Just for the looks
@export_group("Tree")
@export var tree_scene: PackedScene
@export var tree_scale: float = 1.0
@export var tree_count: int = 36
@export var planet_radius: float = 3.0
@export var tree_min_lat: float = 25.0
@export var tree_max_lat: float = 55.0
@export_group("")
 
@export_group("Road Line")
@export var line_dash_count: int = 28
@export var line_color: Color = Color(0.95, 0.92, 0.8)
@export_group("")
 
const TAILOR_SCRIPT := preload("res://Scripts/tailor_menu.gd")
const UV_NUDGE := -0.011
const DASH_SIZE := Vector3(0.12, 0.03, 0.35)
const DASH_EXTRA_HEIGHT := 0.01
const FALLBACK_STEPS_PER_SECOND := 1.8
const FALLBACK_MIN_WALK := 7.0
const FALLBACK_MAX_WALK := 60.0
 
var last_reward_total: int = -1
var last_seen_total: int = -1
 
var _live_extra: int = 0
var _hc_seen: int = -1
 
var walk_time_left: float = 0.0
var is_walking: bool = false
var spin_speed: float = 0.0
var spin_angle: float = 0.0
var road_axis: Vector3 = Vector3.RIGHT
var pivot_base_basis: Basis = Basis.IDENTITY
 
var _g_est: float = 9.81
var _hp_smooth: float = 0.0
var _armed: bool = true
var _since_last_step: float = 99.0
var _step_streak: int = 0
var _sensor_ok: bool = false
var _sensor_zero_time: float = 0.0
var _sensor_warned: bool = false
 
var _baked_meshes: Array[MeshInstance3D] = []
 
@onready var planet_pivot: Node3D = $PlanetPivot
@onready var model: Node3D = $WalkingModel
var anim: AnimationPlayer
 
#2.2.16. Called when the player enters the walking mode. 
func _ready() -> void:
	if back_button:
		back_button.pressed.connect(_on_back_pressed)
 
	_setup_character()
	_setup_planet()
 
	HealthSteps.steps_updated.connect(_on_steps_updated)
	last_seen_total = HealthSteps.total_steps
	_on_steps_updated()
 
#2.2.12. Shows the player's saved outfit on the walking character.
func _setup_character() -> void:
	_bake_rest_pose_masks()
	TAILOR_SCRIPT.apply_saved_outfit(model)
 
	for mi in _baked_meshes:
		var mat := mi.get_surface_override_material(0) as ShaderMaterial
		if mat:
			mat.set_shader_parameter("use_baked_mask", true)
 
	model.process_mode = Node.PROCESS_MODE_INHERIT
	model.set_physics_process(false)
 
	anim = model.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if anim == null:
		push_warning("AnimationPlayer not found in WalkingModel")
		return
 
	for anim_name in ["idle", "walk"]:
		if anim.has_animation(anim_name):
			anim.get_animation(anim_name).loop_mode = Animation.LOOP_LINEAR
 
	if anim.has_animation("idle"):
		anim.play("idle")
 
#For the planet looks. Each walking mode scene shares similar system but the look of each mode were different
#Which the player knows what mode they are actually in. 
#The palyer shown in scene does not actually walk front the planet just spins so it look like player is walk. 
func _bake_rest_pose_masks() -> void:
	_baked_meshes.clear()
	var character := model.get_node_or_null("character-female-e2")
	if character == null:
		push_warning("character-female-e2 not found")
		return
 
	for node in character.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		var src := mi.mesh as ArrayMesh
		if src == null or src.get_surface_count() == 0:
			continue
 
		var arrays := src.surface_get_arrays(0)
		var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var uvs: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
		if verts.is_empty() or uvs.size() != verts.size():
			continue
 
		var is_head := mi.name == &"head-mesh"
		var moved := 0
		for i in verts.size():
			var p := verts[i]
			var u := uvs[i]
			var excluded := false
			if is_head:
				excluded = absf(u.x - 0.09375) < 0.01 \
						and absf(p.z - 0.16) < 0.001 and absf(p.x) < 0.105 and p.y < 0.505
			else:
				excluded = absf(u.x - 0.59375) < 0.01 and p.y <= 0.15
			if excluded:
				uvs[i] = Vector2(u.x + UV_NUDGE, u.y)
				moved += 1
		arrays[Mesh.ARRAY_TEX_UV] = uvs
 
		var flags := 0
		var bones = arrays[Mesh.ARRAY_BONES]
		if bones != null and bones.size() == verts.size() * 8:
			flags |= Mesh.ARRAY_FLAG_USE_8_BONE_WEIGHTS
 
		var baked := ArrayMesh.new()
		baked.add_surface_from_arrays(src.surface_get_primitive_type(0), arrays, [], {}, flags)
		baked.surface_set_material(0, src.surface_get_material(0))
		mi.mesh = baked 
		_baked_meshes.append(mi)
		print("[Walk] baked ", mi.name, ": ", moved, " vertices")

func _setup_planet() -> void:
	if has_node("Road") and $Road.get_parent() != planet_pivot:
		$Road.reparent(planet_pivot)
 
	pivot_base_basis = planet_pivot.basis
 
	var road_mesh := planet_pivot.get_node_or_null("Road/MeshInstance3D") as Node3D
	if road_mesh:
		road_axis = road_mesh.global_transform.basis.y.normalized()
 
	var forward := model.global_transform.basis.z.normalized()
	if road_axis.dot(forward.cross(Vector3.UP)) < 0.0:
		road_axis = -road_axis
 
	_build_planet_decor()
 
 
func _place_on_planet(node: Node3D, dir: Vector3, lift: float, b: Basis) -> void:
	planet_pivot.add_child(node)
	node.global_transform = Transform3D(
		b, planet_pivot.global_position + dir * (planet_radius + lift)
	)
 
 
func _get_road_surface_radius() -> float:
	var road_mesh := planet_pivot.get_node_or_null("Road/MeshInstance3D") as MeshInstance3D
	if road_mesh == null or not (road_mesh.mesh is CylinderMesh):
		return planet_radius
	var cyl := road_mesh.mesh as CylinderMesh
	return maxf(cyl.top_radius, cyl.bottom_radius) * road_mesh.global_transform.basis.x.length()
 
 
func _build_planet_decor() -> void:
	var u := road_axis.cross(Vector3.UP)
	if u.length() < 0.01:
		u = road_axis.cross(Vector3.RIGHT)
	u = u.normalized()
	var v := road_axis.cross(u).normalized()
 
	_build_road_dashes(u, v)
	_build_trees(u, v)
 
 
func _build_road_dashes(u: Vector3, v: Vector3) -> void:
	var dash_mesh := BoxMesh.new()
	dash_mesh.size = DASH_SIZE
	var dash_mat := StandardMaterial3D.new()
	dash_mat.albedo_color = line_color
 
	var lift := DASH_SIZE.y * 0.5 + DASH_EXTRA_HEIGHT + _get_road_surface_radius() - planet_radius
 
	for i in line_dash_count:
		var ang := TAU * float(i) / float(line_dash_count)
		var d := (u * cos(ang) + v * sin(ang)).normalized()
		var t := (-u * sin(ang) + v * cos(ang)).normalized()
		var dash := MeshInstance3D.new()
		dash.mesh = dash_mesh
		dash.material_override = dash_mat
		_place_on_planet(dash, d, lift, Basis(d.cross(t), d, t))
 
 
func _build_trees(u: Vector3, v: Vector3) -> void:
	if tree_scene == null:
		push_warning("Tree Scene is not set, so no trees are placed.")
		return
 
	var rng := RandomNumberGenerator.new()
	rng.seed = 20240607
 
	for i in tree_count:
		var side := 1.0 if i % 2 == 0 else -1.0
		var theta := TAU * (float(i) + rng.randf_range(-0.4, 0.4)) / float(tree_count)
		var lat := deg_to_rad(rng.randf_range(tree_min_lat, tree_max_lat))
		var ring := u * cos(theta) + v * sin(theta)
		var dir := (ring * cos(lat) + road_axis * side * sin(lat)).normalized()
 
		var b := Basis(Quaternion(Vector3.UP, dir)) \
				* Basis(Vector3.UP, rng.randf_range(0.0, TAU)) \
				* Basis.from_scale(Vector3.ONE * tree_scale)
 
		var tree := tree_scene.instantiate() as Node3D
		if tree:
			_place_on_planet(tree, dir, 0.0, b)
 
 
func _process(delta: float) -> void:
	if OS.is_debug_build() and OS.get_name() != "Android" \
			and Input.is_key_pressed(KEY_SPACE):
		walk_time_left = 0.3
 
	if use_motion_sensor and _check_motion(delta):
		walk_time_left = maxf(walk_time_left, 0.2)
 
	walk_time_left = maxf(walk_time_left - delta, 0.0)
	_set_walking(walk_time_left > 0.0)
 
	var target_speed := spin_degrees_per_second if is_walking else 0.0
	spin_speed = move_toward(spin_speed, target_speed, 60.0 * delta)
 
	if absf(spin_speed) > 0.001:
		spin_angle = fmod(spin_angle + deg_to_rad(spin_speed) * delta, TAU)
		planet_pivot.basis = Basis(road_axis, spin_angle) * pivot_base_basis
 
 
func _set_walking(walking: bool) -> void:
	if walking == is_walking:
		return
	is_walking = walking
 
	if anim == null:
		return
 
	var anim_name := "walk" if walking else "idle"
	if anim.has_animation(anim_name):
		anim.play(anim_name, 0.25) 
 
 
func _update_walk_state() -> void:
	if not HealthSteps.step_data_ready:
		return
 
	var total: int = HealthSteps.total_steps
	var sensor_drives_anim := use_motion_sensor and _sensor_ok
	if not sensor_drives_anim and last_seen_total >= 0 and total > last_seen_total:
		var secs := clampf(
			float(total - last_seen_total) / FALLBACK_STEPS_PER_SECOND,
			FALLBACK_MIN_WALK, FALLBACK_MAX_WALK
		)
		walk_time_left = minf(walk_time_left + secs, FALLBACK_MAX_WALK)
	last_seen_total = total
 
#2.2.1. Counts steps with the accelerometer (Just like it said on front. It only for display only. Actual rewards come from health connect)
func _check_motion(delta: float) -> bool:
	if OS.get_name() != "Android":
		return false
 
	var a := Input.get_accelerometer()
	if a == Vector3.ZERO:
		_sensor_zero_time += delta
		if _sensor_zero_time > 3.0 and not _sensor_warned:
			_sensor_warned = true
			push_warning("Accelerometer reads zero. Enable Project Settings > Input Devices > Sensors > Enable Accelerometer.")
		return false
	_sensor_zero_time = 0.0
	_sensor_ok = true
 
	var mag := a.length()
	if mag < 3.0:  
		mag *= 9.81
 
	_g_est = lerpf(_g_est, mag, 1.0 - exp(-delta * 0.5))
	var hp := mag - _g_est
	_hp_smooth = lerpf(_hp_smooth, hp, 1.0 - exp(-delta * 25.0))
 
	_since_last_step += delta
 
	if _armed and _hp_smooth > step_threshold and _since_last_step > 0.25:
		_armed = false
		_step_streak = _step_streak + 1 if _since_last_step < 2.0 else 1
		_since_last_step = 0.0
		if _step_streak == 2:
			_live_extra += 2
		elif _step_streak > 2:
			_live_extra += 1
		if _step_streak >= 2:
			_update_walk_ui()
	elif not _armed and _hp_smooth < 0.0:
		_armed = true
 
	if _since_last_step > stop_after_seconds:
		_step_streak = 0
 
	return _step_streak >= 2
 
#2.3.1
#2.3.2
#Reads new steps and gives the rewards chosen by reward_type. It should show the player that what resource they gained. 
func _on_steps_updated() -> void:
	# Health Connect caught up: remove the steps it now includes from the live estimate.
	var hc_now: int = maxi(HealthSteps.last_step_count, 0)
	if _hc_seen >= 0:
		_live_extra = maxi(_live_extra - maxi(hc_now - _hc_seen, 0), 0)
	_hc_seen = hc_now
 
	_update_walk_state()
	_update_walk_ui()
 
	var today := Time.get_date_string_from_system()
 
	if not HealthSteps.step_data_ready \
			or HealthSteps.last_step_date != today:
		return
 
	var current_total: int = HealthSteps.total_steps
 
	if last_reward_total < 0:
		last_reward_total = current_total
		return
 
	var new_steps: int = maxi(current_total - last_reward_total, 0)
 
	if new_steps == 0:
		return
 
	var xp := 0
	var dungeons := 0
	var gained: Dictionary = {}
	match reward_type:
		RewardType.XP:
			xp = _give_walking_xp(new_steps)
		RewardType.DUNGEON:
			dungeons = _give_walking_dungeons(new_steps)
		_:
			gained = QuestRewards.give_walking_rewards(new_steps)
	last_reward_total = current_total
 
	if xp > 0 or dungeons > 0 or not gained.is_empty():
		_show_reward_popup(gained, xp, dungeons)
 
#2.3.5. Scouts a dungeon and adds it to the inventory. 
func _give_walking_dungeons(new_steps: int) -> int:
	var count := QuestRewards.add_dungeon_steps(new_steps, steps_per_dungeon)
	for i in count:
		GlobalManager.dungeonsInvArray.append(
			GlobalManager.dungGen.generateDungeonResource(dungeon_level)
		)
	return count
 
#2.3.6. Awards expreince to the party for steps walked. 
# Gives the same XP to every party member, like a won battle does.
func _give_walking_xp(new_steps: int) -> int:
	var xp := new_steps * xp_per_step
	if xp <= 0:
		return 0
	for character in [
		GlobalManager.playerCharacter1,
		GlobalManager.playerCharacter2,
		GlobalManager.playerCharacter3,
	]:
		if character != null:
			character.currentExperience += xp
	return xp
 
#2.2.1. Updates the steps label. 
func _update_walk_ui() -> void:
	if not steps_label or not distance_label:
		return
 
	var today := Time.get_date_string_from_system()
 
	if not HealthSteps.step_data_ready \
			or HealthSteps.last_step_date != today:
		steps_label.text = "Getting today's steps..."
		distance_label.text = "Estimated distance: —"
		return
 
	var today_steps: int = maxi(HealthSteps.last_step_count, 0) + _live_extra
	var miles: float = float(today_steps) / 2000.0
 
	steps_label.text = "Today's steps: %d" % today_steps
	distance_label.text = "Estimated distance: %.2f miles" % miles
 
#2.3.2 Notification that a rewards was gain. 
func _show_reward_popup(gained: Dictionary, xp: int = 0, dungeons: int = 0) -> void:
	if not is_instance_valid(reward_anchor):
		push_warning("Connect Reward Anchor in the Inspector.")
		return
 
	var lines := PackedStringArray()
	if xp > 0:
		lines.append("XP +%d" % xp)
	if dungeons > 0:
		lines.append("Dungeon Lv.%d +%d" % [dungeon_level, dungeons])
 
	for path in gained:
		var item_name := str(path).get_file().get_basename()
		lines.append("%s +%d" % [item_name, int(gained[path])])
 
	var popup := Label3D.new()
	popup.text = "\n".join(lines)
	popup.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	popup.no_depth_test = true
	popup.font_size = 48
	popup.pixel_size = 0.008
	popup.modulate = Color(1.0, 0.9, 0.3)
	popup.outline_modulate = Color.BLACK
	popup.outline_size = 8
 
	reward_anchor.add_child(popup)
	popup.position = Vector3.ZERO
 
	var tween := popup.create_tween()
	tween.tween_property(popup, "position", popup.position + Vector3.UP * 0.8, 2.0)
	tween.parallel().tween_property(popup, "modulate:a", 0.0, 2.0)
	tween.parallel().tween_property(popup, "outline_modulate:a", 0.0, 2.0)
	tween.finished.connect(popup.queue_free)
 
#2.3.7. Go back to the hub town. 
func _on_back_pressed() -> void:
	get_tree().change_scene_to_file.call_deferred("res://Scenes/main_town.tscn")
