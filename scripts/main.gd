extends Node3D

@export var match_duration: float = 300.0
@export var zone_shrink_duration: float = 180.0
@export var starting_zone_radius: float = 45.0
@export var final_zone_radius: float = 12.0
@export var zone_damage_per_second: float = 5.0

@onready var player: SurvivorController = $Player
@onready var hud: SurvivorHUD = $HUD

var elapsed_time: float = 0.0
var damage_accumulator: float = 0.0
var hud_accumulator: float = 0.0
var last_ring_radius: float = -1.0
var match_ended: bool = false
var zone_ring: MeshInstance3D
var zone_material: StandardMaterial3D


func _ready() -> void:
	match_duration = maxf(match_duration, 1.0)
	zone_shrink_duration = maxf(zone_shrink_duration, 1.0)
	starting_zone_radius = maxf(starting_zone_radius, 1.0)
	final_zone_radius = clampf(final_zone_radius, 1.0, starting_zone_radius)
	zone_damage_per_second = maxf(zone_damage_per_second, 0.0)
	player.connect("ammo_changed", Callable(hud, "update_ammo"))
	player.connect("weapon_changed", Callable(hud, "update_weapon"))
	player.connect("reload_state_changed", Callable(hud, "set_reloading"))
	player.connect("health_changed", Callable(hud, "update_health"))
	player.connect("pickup_collected", Callable(hud, "show_pickup"))
	player.connect("inventory_changed", Callable(hud, "update_inventory"))
	player.connect("eliminated", Callable(self, "_on_player_eliminated"))
	hud.update_ammo(player.ammo_in_magazine, player.reserve_ammo)
	hud.update_weapon(player.weapon_name)
	hud.update_health(player.current_health, player.maximum_health)
	hud.update_inventory(player.medkit_count)
	_create_zone_ring()


func _process(delta: float) -> void:
	if match_ended:
		return

	elapsed_time = minf(match_duration, elapsed_time + delta)
	var shrink_progress := clampf(elapsed_time / zone_shrink_duration, 0.0, 1.0)
	var current_zone_radius := lerpf(starting_zone_radius, final_zone_radius, shrink_progress)
	var player_distance := Vector2(player.global_position.x, player.global_position.z).length()
	var outside_zone := player_distance > current_zone_radius

	if absf(current_zone_radius - last_ring_radius) >= 0.25:
		_update_zone_ring(current_zone_radius)

	if outside_zone:
		damage_accumulator += delta
		if damage_accumulator >= 1.0:
			damage_accumulator -= 1.0
			player.take_damage(int(zone_damage_per_second))
	else:
		damage_accumulator = 0.0

	hud_accumulator += delta
	if hud_accumulator >= 0.2:
		hud_accumulator = 0.0
		hud.update_match(match_duration - elapsed_time, current_zone_radius, outside_zone, player.global_position)

	if elapsed_time >= match_duration:
		match_ended = true
		hud.show_end_state("TRAINING MATCH COMPLETE")


func _create_zone_ring() -> void:
	zone_ring = MeshInstance3D.new()
	zone_ring.name = "SafeZoneBoundary"
	zone_ring.position.y = 0.035
	zone_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	zone_material = StandardMaterial3D.new()
	zone_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	zone_material.albedo_color = Color(0.18, 0.72, 0.95, 0.95)
	zone_material.no_depth_test = true
	zone_ring.material_override = zone_material
	add_child(zone_ring)
	_update_zone_ring(starting_zone_radius)


func _update_zone_ring(radius: float) -> void:
	var ring_mesh := ImmediateMesh.new()
	ring_mesh.surface_begin(Mesh.PRIMITIVE_LINE_STRIP)
	for point_index in range(97):
		var angle := TAU * float(point_index) / 96.0
		ring_mesh.surface_add_vertex(Vector3(cos(angle) * radius, 0.0, sin(angle) * radius))
	ring_mesh.surface_end()
	zone_ring.mesh = ring_mesh
	last_ring_radius = radius


func _on_player_eliminated() -> void:
	match_ended = true
	hud.show_end_state("MATCH OVER - PLAYER DOWN")
