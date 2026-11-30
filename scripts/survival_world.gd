extends Node3D

const PLAYER_SCENE := preload("res://scenes/player.tscn")
const RESOURCE_SCRIPT := preload("res://scripts/resource_node.gd")
var player: SurvivorController
var hud: CanvasLayer
var message_label: Label
var stats_label: Label
var inventory_label: Label
var clock_label: Label
var inventory_panel: PanelContainer
var objective_label: Label
var shelter_built := false
var campfire: Node3D
var campfire_light: OmniLight3D
var campfire_time := 0.0
var death_overlay: Control
var world_environment: WorldEnvironment
var sun: DirectionalLight3D
var weather_label: Label
var rain_particles: GPUParticles3D
var weather_state := 0
var weather_timer := 0.0
var world_clock := 7.0
var world_elapsed_seconds := 0.0
const DAY_LENGTH_SECONDS := 720.0
const WEATHER_NAMES := ["CLEAR", "FOG", "RAIN"]
const WEATHER_DURATION := 150.0

func _ready() -> void:
	_build_environment()
	_build_ground()
	_build_landmarks()
	_spawn_resources()
	player = PLAYER_SCENE.instantiate() as SurvivorController
	player.position = Vector3(0, 0.1, 8)
	add_child(player)
	player.stats_changed.connect(_update_stats)
	player.inventory_changed.connect(_update_inventory)
	player.message_changed.connect(_show_message)
	player.inventory_toggle_requested.connect(_toggle_inventory)
	player.survivor_died.connect(_show_death_screen)
	_build_hud()
	_update_stats()
	_update_inventory()
	_show_message("Explore, gather, and make a safe place.")

func _process(delta: float) -> void:
	world_elapsed_seconds += delta
	world_clock = fmod(world_clock + (delta * 24.0 / DAY_LENGTH_SECONDS), 24.0)
	var daylight := clampf(sin((world_clock - 6.0) / 12.0 * PI), 0.0, 1.0)
	var weather_light: float = [1.0, 0.68, 0.48][weather_state]
	var weather_ambient: float = [1.0, 0.72, 0.58][weather_state]
	if is_instance_valid(sun):
		sun.rotation_degrees.x = world_clock / 24.0 * 360.0 - 90.0
		sun.light_energy = (0.12 + daylight * 1.05) * weather_light
	if is_instance_valid(world_environment) and world_environment.environment != null:
		world_environment.environment.ambient_light_energy = (0.22 + daylight * 0.55) * weather_ambient
		world_environment.environment.fog_density = [0.0015, 0.009, 0.005][weather_state]
		var night_color := Color(0.025, 0.045, 0.09)
		var day_color := Color(0.43, 0.59, 0.57) if GameSession.selected_mode == "WILDERNESS" else Color(0.36, 0.40, 0.41)
		world_environment.environment.background_color = night_color.lerp(day_color, daylight)
	if is_instance_valid(campfire_light):
		campfire_time += delta
		campfire_light.light_energy = 1.5 + sin(campfire_time * 8.0) * 0.22 + sin(campfire_time * 13.0) * 0.12
	weather_timer += delta
	if weather_timer >= WEATHER_DURATION:
		weather_timer = 0.0
		weather_state = (weather_state + 1) % WEATHER_NAMES.size()
		_apply_weather()
	if is_instance_valid(rain_particles) and is_instance_valid(player):
		rain_particles.global_position = player.global_position + Vector3(0.0, 13.0, 0.0)
	if is_instance_valid(clock_label):
		var hour := int(world_clock)
		var minute := int((world_clock - float(hour)) * 60.0)
		clock_label.text = "%02d:%02d  |  DAY %d" % [hour, minute, int(world_elapsed_seconds / DAY_LENGTH_SECONDS) + 1]
	if is_instance_valid(weather_label):
		weather_label.text = "WEATHER  /  " + WEATHER_NAMES[weather_state]

func _build_environment() -> void:
	world_environment = WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_material := ProceduralSkyMaterial.new()
	if GameSession.selected_mode == "WILDERNESS":
		sky_material.sky_top_color = Color(0.12, 0.25, 0.42)
		sky_material.sky_horizon_color = Color(0.62, 0.72, 0.78)
		sky_material.ground_bottom_color = Color(0.12, 0.16, 0.12)
		sky_material.ground_horizon_color = Color(0.38, 0.43, 0.35)
	else:
		sky_material.sky_top_color = Color(0.12, 0.15, 0.18)
		sky_material.sky_horizon_color = Color(0.48, 0.47, 0.43)
		sky_material.ground_bottom_color = Color(0.10, 0.11, 0.11)
		sky_material.ground_horizon_color = Color(0.31, 0.31, 0.29)
	sky_material.sun_angle_max = 18.0
	sky_material.sun_curve = 0.18
	sky.sky_material = sky_material
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.72
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 1.0
	env.tonemap_white = 6.0
	env.fog_enabled = true
	env.fog_light_color = Color(0.58, 0.66, 0.61) if GameSession.selected_mode == "WILDERNESS" else Color(0.52, 0.53, 0.52)
	env.fog_density = 0.0018
	env.fog_sky_affect = 0.35
	env.ssao_enabled = true
	env.ssao_radius = 2.0
	env.ssao_intensity = 1.4
	env.ssao_power = 1.35
	env.ssil_enabled = true
	env.ssil_radius = 5.0
	env.ssil_intensity = 0.65
	env.glow_enabled = true
	env.glow_intensity = 0.35
	env.glow_strength = 0.65
	env.glow_bloom = 0.08
	env.volumetric_fog_enabled = true
	env.volumetric_fog_density = 0.012
	env.volumetric_fog_albedo = Color(0.68, 0.72, 0.68) if GameSession.selected_mode == "WILDERNESS" else Color(0.58, 0.59, 0.58)
	world_environment.environment = env
	add_child(world_environment)
	sun = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -28, 0)
	sun.light_energy = 1.15
	sun.shadow_enabled = true
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
	sun.directional_shadow_max_distance = 180.0
	sun.directional_shadow_blend_splits = true
	sun.shadow_bias = 0.035
	sun.shadow_normal_bias = 1.2
	sun.light_angular_distance = 0.7
	sun.light_color = Color(1.0, 0.91, 0.78)
	add_child(sun)
	_build_weather_effects()

func _build_weather_effects() -> void:
	rain_particles = GPUParticles3D.new()
	rain_particles.name = "RainParticles"
	rain_particles.amount = 420
	rain_particles.lifetime = 1.25
	rain_particles.emitting = false
	var process_material := ParticleProcessMaterial.new()
	process_material.direction = Vector3(0.0, -1.0, 0.0)
	process_material.initial_velocity_min = 17.0
	process_material.initial_velocity_max = 23.0
	process_material.gravity = Vector3(0.0, -9.8, 0.0)
	process_material.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	process_material.emission_box_extents = Vector3(38.0, 1.0, 38.0)
	rain_particles.process_material = process_material
	var rain_mesh := QuadMesh.new()
	rain_mesh.size = Vector2(0.025, 0.75)
	var rain_material := StandardMaterial3D.new()
	rain_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	rain_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	rain_material.albedo_color = Color(0.66, 0.76, 0.86, 0.62)
	rain_mesh.material = rain_material
	rain_particles.draw_pass_1 = rain_mesh
	add_child(rain_particles)

func _apply_weather() -> void:
	if not is_instance_valid(world_environment) or world_environment.environment == null:
		return
	var env := world_environment.environment
	match weather_state:
		0, 1:
			rain_particles.emitting = false
		2:
			rain_particles.emitting = true
	if is_instance_valid(weather_label):
		weather_label.text = "WEATHER  /  " + WEATHER_NAMES[weather_state]

func _build_ground() -> void:
	var ground := StaticBody3D.new()
	ground.name = "Terrain"
	var shape_node := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(180, 1, 180)
	shape_node.shape = shape
	shape_node.position.y = -0.5
	ground.add_child(shape_node)
	var visual := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = shape.size
	visual.mesh = mesh
	visual.position.y = -0.5
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.18,0.29,0.16) if GameSession.selected_mode == "WILDERNESS" else Color(0.25,0.27,0.25)
	mat.roughness = 1.0
	visual.material_override = mat
	ground.add_child(visual)
	add_child(ground)

func _build_landmarks() -> void:
	if GameSession.selected_mode == "WILDERNESS":
		for p in [Vector3(-18,0,-16),Vector3(22,0,-22),Vector3(-34,0,20),Vector3(36,0,25),Vector3(4,0,-42),Vector3(-48,0,-34),Vector3(48,0,-38)]:
			_make_tree(p)
		_make_box_prop(Vector3(7,2.5,6),Vector3(0,1.25,-34),Color(0.35,0.27,0.18))
		_scatter_forest()
	else:
		for i in range(5):
			_make_box_prop(Vector3(8,5,8),Vector3(-34+i*17,2.5,-25-(i%2)*13),Color(0.29,0.31,0.30))
		_make_box_prop(Vector3(18,0.35,5),Vector3(0,0.18,-5),Color(0.22,0.24,0.23))
		_scatter_ruins()

func _scatter_forest() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 41827
	for i in range(52):
		var x := rng.randf_range(-78.0, 78.0)
		var z := rng.randf_range(-78.0, 78.0)
		if Vector2(x, z).length() < 13.0 or (absf(x) < 9.0 and z < -24.0):
			continue
		_make_tree(Vector3(x, 0.0, z))

func _scatter_ruins() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 9137
	for i in range(24):
		var x := rng.randf_range(-78.0, 78.0)
		var z := rng.randf_range(-72.0, 72.0)
		if Vector2(x, z).length() < 17.0:
			continue
		var width := rng.randf_range(3.0, 7.0)
		var height := rng.randf_range(2.0, 6.5)
		var depth := rng.randf_range(3.0, 7.0)
		_make_box_prop(Vector3(width, height, depth), Vector3(x, height * 0.5, z), Color(0.25, 0.28, 0.28))

func _make_tree(pos: Vector3) -> void:
	# Layered foliage and tapered trunks create a more natural forest silhouette.
	var trunk := StaticBody3D.new()
	trunk.position = pos
	var trunk_collision := CollisionShape3D.new()
	var trunk_shape := CylinderShape3D.new()
	trunk_shape.radius = 0.34
	trunk_shape.height = 5.4
	trunk_collision.shape = trunk_shape
	trunk_collision.position.y = 2.7
	trunk.add_child(trunk_collision)
	var trunk_visual := MeshInstance3D.new()
	var trunk_mesh := CylinderMesh.new()
	trunk_mesh.top_radius = 0.19
	trunk_mesh.bottom_radius = 0.39
	trunk_mesh.height = 5.4
	trunk_visual.mesh = trunk_mesh
	trunk_visual.position.y = 2.7
	var bark := StandardMaterial3D.new()
	bark.albedo_color = Color(0.19, 0.105, 0.055)
	bark.roughness = 1.0
	trunk_visual.material_override = bark
	trunk.add_child(trunk_visual)
	add_child(trunk)

	var branch_material := StandardMaterial3D.new()
	branch_material.albedo_color = Color(0.22, 0.13, 0.07)
	branch_material.roughness = 1.0
	for side in [-1.0, 1.0]:
		var branch := MeshInstance3D.new()
		var branch_mesh := CylinderMesh.new()
		branch_mesh.top_radius = 0.07
		branch_mesh.bottom_radius = 0.13
		branch_mesh.height = 2.2
		branch.mesh = branch_mesh
		branch.position = pos + Vector3(side * 0.62, 3.25, 0.0)
		branch.rotation_degrees.z = side * -48.0
		branch.material_override = branch_material
		add_child(branch)

	var foliage_tint := 0.88 + fposmod(absf(pos.x * 0.17 + pos.z * 0.31), 0.22)
	var foliage_material := StandardMaterial3D.new()
	foliage_material.albedo_color = Color(0.075, 0.19, 0.085) * foliage_tint
	foliage_material.roughness = 1.0
	var crown_positions := [
		Vector3(0.0, 5.1, 0.0),
		Vector3(-1.05, 4.65, 0.18),
		Vector3(1.0, 4.7, -0.12),
		Vector3(0.0, 5.65, -0.7)
	]
	for crown_position in crown_positions:
		var crown := MeshInstance3D.new()
		var crown_mesh := SphereMesh.new()
		crown_mesh.radius = 1.85
		crown_mesh.height = 3.5
		crown.mesh = crown_mesh
		crown.position = pos + crown_position
		crown.scale = Vector3(1.12, 0.88, 1.08)
		crown.material_override = foliage_material
		add_child(crown)

func _make_box_prop(size: Vector3,pos: Vector3,color: Color) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.position = pos
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	collision.shape = shape
	body.add_child(collision)
	var visual := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	visual.mesh = mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.9
	visual.material_override = mat
	body.add_child(visual)
	add_child(body)
	return body

func _spawn_resources() -> void:
	var spots := [
		[Vector3(-8,0,-7),"wood",4],[Vector3(12,0,-13),"wood",4],[Vector3(-27,0,5),"wood",4],
		[Vector3(25,0,8),"stone",3],[Vector3(-15,0,24),"stone",3],[Vector3(4,0,-30),"stone",3],
		[Vector3(7,0,18),"berries",3],[Vector3(-35,0,-18),"water",2],[Vector3(34,0,-8),"berries",3],
		[Vector3(40,0,40),"wood",5],[Vector3(-42,0,38),"stone",4]
	]
	if GameSession.selected_mode == "APOCALYPSE":
		spots = [
			[Vector3(-8,0,-7),"scrap",4],[Vector3(12,0,-13),"cloth",3],[Vector3(-27,0,5),"scrap",4],
			[Vector3(25,0,8),"water",2],[Vector3(-15,0,24),"berries",2],[Vector3(4,0,-30),"cloth",3],
			[Vector3(7,0,18),"scrap",5],[Vector3(-35,0,-18),"water",2],[Vector3(34,0,-8),"berries",2],
			[Vector3(40,0,40),"scrap",4],[Vector3(-42,0,38),"cloth",3]
		]
	for item in spots:
		_create_resource(item[0],str(item[1]),int(item[2]))
	_scatter_resources()

func _scatter_resources() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 271828 if GameSession.selected_mode == "WILDERNESS" else 314159
	var resource_types := ["wood", "stone", "berries", "water"] if GameSession.selected_mode == "WILDERNESS" else ["scrap", "cloth", "berries", "water"]
	for i in range(34):
		var x := rng.randf_range(-76.0, 76.0)
		var z := rng.randf_range(-76.0, 76.0)
		if Vector2(x, z).length() < 15.0:
			continue
		var kind: String = resource_types[rng.randi_range(0, resource_types.size() - 1)]
		var amount := rng.randi_range(2, 5)
		_create_resource(Vector3(x, 0.0, z), kind, amount)

func _create_resource(pos: Vector3,kind: String,amount: int) -> void:
	var node := StaticBody3D.new()
	node.set_script(RESOURCE_SCRIPT)
	node.set("resource_type", kind)
	node.set("amount", amount)
	node.set("display_name", kind.capitalize())
	node.position = pos+Vector3(0,0.8,0)
	var collision := CollisionShape3D.new()
	var shape := SphereShape3D.new()
	shape.radius = 1.15
	collision.shape = shape
	node.add_child(collision)
	var visual := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = 0.85
	mesh.height = 1.7
	visual.mesh = mesh
	var mat := StandardMaterial3D.new()
	match kind:
		"wood": mat.albedo_color = Color(0.43,0.24,0.12)
		"stone": mat.albedo_color = Color(0.42,0.45,0.44)
		"berries": mat.albedo_color = Color(0.62,0.16,0.19)
		"water": mat.albedo_color = Color(0.12,0.42,0.78)
		"scrap": mat.albedo_color = Color(0.42,0.48,0.48)
		"cloth": mat.albedo_color = Color(0.68,0.58,0.37)
	visual.material_override = mat
	node.add_child(visual)
	add_child(node)

func build_shelter(builder: SurvivorController) -> void:
	if shelter_built:
		builder.show_message("You have already built your shelter.")
		return
	if GameSession.selected_mode == "WILDERNESS":
		if int(builder.inventory.get("wood",0)) < 6:
			builder.show_message("Need 6 wood to build a shelter.")
			return
		builder.inventory["wood"] -= 6
	else:
		if int(builder.inventory.get("scrap",0)) < 6 or int(builder.inventory.get("cloth",0)) < 3:
			builder.show_message("Need 6 scrap and 3 cloth to build a safe shelter.")
			return
		builder.inventory["scrap"] -= 6
		builder.inventory["cloth"] -= 3
	builder.inventory_changed.emit()
	var shelter_color := Color(0.34,0.25,0.16) if GameSession.selected_mode == "WILDERNESS" else Color(0.25,0.29,0.30)
	var base := builder.global_position + Vector3(0.0, 0.0, -6.0)
	var floor_piece := _make_box_prop(Vector3(5.5, 0.22, 5.5), base + Vector3(0.0, 0.11, 0.0), shelter_color)
	floor_piece.name = "ShelterFloor"
	var left_wall := _make_box_prop(Vector3(0.22, 2.6, 5.5), base + Vector3(-2.64, 1.4, 0.0), shelter_color)
	left_wall.name = "ShelterLeftWall"
	var right_wall := _make_box_prop(Vector3(0.22, 2.6, 5.5), base + Vector3(2.64, 1.4, 0.0), shelter_color)
	right_wall.name = "ShelterRightWall"
	var back_wall := _make_box_prop(Vector3(5.5, 2.6, 0.22), base + Vector3(0.0, 1.4, -2.64), shelter_color)
	back_wall.name = "ShelterBackWall"
	var roof_piece := _make_box_prop(Vector3(5.5, 0.22, 5.5), base + Vector3(0.0, 2.81, 0.0), shelter_color.darkened(0.12))
	roof_piece.name = "ShelterRoof"
	shelter_built = true
	_update_objective()
	builder.show_message("Shelter built with an open entrance. Your safe place is ready.")

func build_campfire(builder: SurvivorController) -> void:
	if is_instance_valid(campfire):
		builder.show_message("You already have a campfire.")
		return
	if GameSession.selected_mode == "WILDERNESS":
		if int(builder.inventory.get("wood", 0)) < 4 or int(builder.inventory.get("stone", 0)) < 3:
			builder.show_message("Campfire needs 4 wood and 3 stone.")
			return
		builder.inventory["wood"] -= 4
		builder.inventory["stone"] -= 3
	else:
		if int(builder.inventory.get("scrap", 0)) < 4 or int(builder.inventory.get("cloth", 0)) < 3:
			builder.show_message("Campfire needs 4 scrap and 3 cloth.")
			return
		builder.inventory["scrap"] -= 4
		builder.inventory["cloth"] -= 3
	builder.inventory_changed.emit()
	campfire = Node3D.new()
	campfire.name = "Campfire"
	campfire.global_position = builder.global_position + Vector3(0.0, 0.0, -4.0)
	var stones := 8
	for i in range(stones):
		var angle := TAU * float(i) / float(stones)
		var stone := _make_box_prop(Vector3(0.55, 0.28, 0.42), campfire.global_position + Vector3(cos(angle) * 0.9, 0.14, sin(angle) * 0.9), Color(0.28, 0.30, 0.29))
		stone.rotation.y = angle
	var log_a := _make_box_prop(Vector3(1.5, 0.18, 0.2), campfire.global_position + Vector3(0.0, 0.22, 0.0), Color(0.30, 0.16, 0.08))
	log_a.rotation.y = 0.55
	var log_b := _make_box_prop(Vector3(1.5, 0.18, 0.2), campfire.global_position + Vector3(0.0, 0.32, 0.0), Color(0.30, 0.16, 0.08))
	log_b.rotation.y = -0.55
	var flame := MeshInstance3D.new()
	var flame_mesh := SphereMesh.new()
	flame_mesh.radius = 0.42
	flame_mesh.height = 0.9
	flame.mesh = flame_mesh
	flame.position = campfire.global_position + Vector3(0.0, 0.78, 0.0)
	var flame_material := StandardMaterial3D.new()
	flame_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	flame_material.albedo_color = Color(1.0, 0.34, 0.06)
	flame_material.emission_enabled = true
	flame_material.emission = Color(1.0, 0.18, 0.025)
	flame_material.emission_energy_multiplier = 2.2
	flame.material_override = flame_material
	add_child(flame)
	campfire_light = OmniLight3D.new()
	campfire_light.position = campfire.global_position + Vector3(0.0, 1.1, 0.0)
	campfire_light.light_color = Color(1.0, 0.48, 0.19)
	campfire_light.light_energy = 1.6
	campfire_light.omni_range = 11.0
	add_child(campfire_light)
	add_child(campfire)
	builder.show_message("Campfire built. Rest nearby to recover stamina faster.")

func is_near_campfire(survivor: Node3D) -> bool:
	return is_instance_valid(campfire) and survivor.global_position.distance_to(campfire.global_position) <= 9.0

func _build_hud() -> void:
	hud = CanvasLayer.new()
	add_child(hud)
	var panel := ColorRect.new()
	panel.color = Color(0.025,0.04,0.035,0.78)
	panel.position = Vector2(18,18)
	panel.size = Vector2(410,174)
	hud.add_child(panel)
	clock_label = Label.new()
	clock_label.position = Vector2(1020, 24)
	clock_label.size = Vector2(230, 30)
	clock_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	clock_label.add_theme_font_size_override("font_size", 18)
	hud.add_child(clock_label)
	weather_label = Label.new()
	weather_label.position = Vector2(1020, 52)
	weather_label.size = Vector2(230, 26)
	weather_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	weather_label.add_theme_font_size_override("font_size", 14)
	hud.add_child(weather_label)
	_apply_weather()
	var heading := Label.new()
	heading.position = Vector2(32,24)
	heading.text = "AFTERLAND  /  "+("WILDERNESS" if GameSession.selected_mode=="WILDERNESS" else "AFTER THE FALL")
	heading.add_theme_font_size_override("font_size",16)
	panel.add_child(heading)
	stats_label = Label.new()
	stats_label.position = Vector2(32,55)
	stats_label.size = Vector2(370,48)
	stats_label.add_theme_font_size_override("font_size",15)
	panel.add_child(stats_label)
	inventory_label = Label.new()
	inventory_label.position = Vector2(32,112)
	inventory_label.size = Vector2(370,48)
	inventory_label.add_theme_font_size_override("font_size",13)
	panel.add_child(inventory_label)
	_build_inventory_panel()
	objective_label = Label.new()
	objective_label.position = Vector2(20, 205)
	objective_label.size = Vector2(520, 54)
	objective_label.add_theme_font_size_override("font_size", 16)
	objective_label.add_theme_color_override("font_color", Color(0.96, 0.91, 0.72))
	hud.add_child(objective_label)
	_update_objective()
	var controls := Label.new()
	controls.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	controls.position = Vector2(20,-42)
	controls.size = Vector2(1000,30)
	controls.text = "WASD move   SHIFT run   SPACE jump   E gather   1 eat   2 drink   C craft bandage   3 heal   B shelter   V campfire   I inventory   F5 save"
	controls.add_theme_color_override("font_color",Color(0.95,0.95,0.88))
	hud.add_child(controls)
	message_label = Label.new()
	message_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	message_label.position = Vector2(-280,190)
	message_label.size = Vector2(560,36)
	message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	message_label.add_theme_font_size_override("font_size",18)
	hud.add_child(message_label)


func _show_death_screen() -> void:
	if is_instance_valid(death_overlay):
		return
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	death_overlay = Control.new()
	death_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	death_overlay.process_mode = Node.PROCESS_MODE_ALWAYS
	var shade := ColorRect.new()
	shade.color = Color(0.015, 0.025, 0.025, 0.88)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	death_overlay.add_child(shade)
	var column := VBoxContainer.new()
	column.set_anchors_preset(Control.PRESET_CENTER)
	column.position = Vector2(-210, -95)
	column.size = Vector2(420, 190)
	column.add_theme_constant_override("separation", 18)
	death_overlay.add_child(column)
	var title := Label.new()
	title.text = "JOURNEY ENDED"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 32)
	column.add_child(title)
	var detail := Label.new()
	detail.text = "Your supplies ran out. Prepare for another attempt."
	detail.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(detail)
	var menu_button := Button.new()
	menu_button.text = "RETURN TO MAIN MENU"
	menu_button.custom_minimum_size = Vector2(300, 54)
	menu_button.pressed.connect(_return_to_menu)
	column.add_child(menu_button)
	hud.add_child(death_overlay)

func _return_to_menu() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().change_scene_to_file("res://scenes/menu.tscn")

func _build_inventory_panel() -> void:
	inventory_panel = PanelContainer.new()
	inventory_panel.position = Vector2(430, 85)
	inventory_panel.size = Vector2(460, 600)
	inventory_panel.custom_minimum_size = Vector2(460, 600)
	inventory_panel.visible = false
	var scroll := ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	inventory_panel.add_child(scroll)
	var column := VBoxContainer.new()
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.add_theme_constant_override("separation", 12)
	scroll.add_child(column)
	var title := Label.new()
	title.text = "SURVIVOR INVENTORY"
	title.add_theme_font_size_override("font_size", 22)
	column.add_child(title)
	var contents := Label.new()
	contents.name = "InventoryContents"
	contents.text = "Your collected supplies will appear here."
	contents.add_theme_font_size_override("font_size", 16)
	column.add_child(contents)
	var divider := HSeparator.new()
	column.add_child(divider)
	var recipes := Label.new()
	recipes.text = "CRAFTING\nBandage: 2 berries + 1 wood (Wilderness)\nBandage: 2 cloth + 1 berry (Apocalypse)\n\nBUILDING\nShelter: 6 wood OR 6 scrap + 3 cloth\nCampfire: 4 wood + 3 stone OR 4 scrap + 3 cloth\nRest near a campfire for faster stamina recovery."
	recipes.add_theme_font_size_override("font_size", 14)
	column.add_child(recipes)
	var eat_button := Button.new()
	eat_button.text = "EAT BERRIES  [1]"
	eat_button.custom_minimum_size = Vector2(0, 36)
	eat_button.pressed.connect(func(): player._consume("berries", "hunger", 28.0))
	column.add_child(eat_button)
	var drink_button := Button.new()
	drink_button.text = "DRINK WATER  [2]"
	drink_button.custom_minimum_size = Vector2(0, 36)
	drink_button.pressed.connect(func(): player._consume("water", "thirst", 35.0))
	column.add_child(drink_button)
	var heal_button := Button.new()
	heal_button.text = "USE BANDAGE  [3]"
	heal_button.custom_minimum_size = Vector2(0, 36)
	heal_button.pressed.connect(func(): player._consume("bandages", "health", 25.0))
	column.add_child(heal_button)
	var craft_button := Button.new()
	craft_button.text = "CRAFT BANDAGE  [C]"
	craft_button.custom_minimum_size = Vector2(0, 38)
	craft_button.pressed.connect(player._craft_bandage)
	column.add_child(craft_button)
	var shelter_button := Button.new()
	shelter_button.text = "BUILD SHELTER  [B]"
	shelter_button.custom_minimum_size = Vector2(0, 38)
	shelter_button.pressed.connect(player._build_shelter)
	column.add_child(shelter_button)
	var fire_button := Button.new()
	fire_button.text = "BUILD CAMPFIRE  [V]"
	fire_button.custom_minimum_size = Vector2(0, 38)
	fire_button.pressed.connect(player._build_campfire)
	column.add_child(fire_button)
	var close_button := Button.new()
	close_button.text = "CLOSE INVENTORY"
	close_button.custom_minimum_size = Vector2(0, 34)
	close_button.pressed.connect(_toggle_inventory)
	column.add_child(close_button)
	hud.add_child(inventory_panel)

func _toggle_inventory() -> void:
	if not is_instance_valid(inventory_panel):
		return
	inventory_panel.visible = not inventory_panel.visible
	if inventory_panel.visible:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	else:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _update_stats() -> void:
	if is_instance_valid(stats_label):
		stats_label.text = "HEALTH %d   STAMINA %d%%\nHUNGER %d%%   THIRST %d%%" % [player.current_health,int(player.stamina),int(player.hunger),int(player.thirst)]

func _update_inventory() -> void:
	if is_instance_valid(inventory_label):
		var inv := player.inventory
		inventory_label.text = "WOOD %d  STONE %d  BERRIES %d  WATER %d\nSCRAP %d  CLOTH %d  BANDAGES %d" % [inv.get("wood",0),inv.get("stone",0),inv.get("berries",0),inv.get("water",0),inv.get("scrap",0),inv.get("cloth",0),inv.get("bandages",0)]
		var contents := inventory_panel.get_node_or_null("ScrollContainer/VBoxContainer/InventoryContents") if is_instance_valid(inventory_panel) else null
		if contents is Label:
			contents.text = "Wood: %d\nStone: %d\nBerries: %d\nWater: %d\nScrap: %d\nCloth: %d\nBandages: %d" % [inv.get("wood",0),inv.get("stone",0),inv.get("berries",0),inv.get("water",0),inv.get("scrap",0),inv.get("cloth",0),inv.get("bandages",0)]
	_update_objective()

func _update_objective() -> void:
	if not is_instance_valid(objective_label) or not is_instance_valid(player):
		return
	if shelter_built:
		objective_label.text = "OBJECTIVE COMPLETE  /  Shelter established. Keep your needs supplied."
		return
	var inv := player.inventory
	if GameSession.selected_mode == "WILDERNESS":
		var wood_count := int(inv.get("wood", 0))
		objective_label.text = "FIRST OBJECTIVE  /  Collect wood (%d/6), then build your shelter." % mini(wood_count, 6)
	else:
		var scrap_count := int(inv.get("scrap", 0))
		var cloth_count := int(inv.get("cloth", 0))
		objective_label.text = "FIRST OBJECTIVE  /  Collect scrap (%d/6) and cloth (%d/3), then build your shelter." % [mini(scrap_count, 6), mini(cloth_count, 3)]

func _show_message(value: String) -> void:
	if is_instance_valid(message_label):
		message_label.text = value
