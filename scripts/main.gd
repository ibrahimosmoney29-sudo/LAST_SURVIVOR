extends Node3D

@export var match_duration: float = 300.0
@export var zone_shrink_duration: float = 180.0
@export var starting_zone_radius: float = 45.0
@export var final_zone_radius: float = 12.0
@export var zone_damage_per_second: float = 5.0

@onready var player: CharacterBody3D = $Player
@onready var hud: CanvasLayer = $HUD

var elapsed_time: float = 0.0
var damage_accumulator: float = 0.0
var hud_accumulator: float = 0.0
var match_ended: bool = false


func _ready() -> void:
	player.connect("ammo_changed", Callable(hud, "update_ammo"))
	player.connect("reload_state_changed", Callable(hud, "set_reloading"))
	player.connect("health_changed", Callable(hud, "update_health"))
	player.connect("pickup_collected", Callable(hud, "show_pickup"))
	player.connect("eliminated", Callable(self, "_on_player_eliminated"))
	hud.update_ammo(player.ammo_in_magazine, player.reserve_ammo)
	hud.update_health(player.current_health, player.maximum_health)


func _process(delta: float) -> void:
	if match_ended:
		return

	elapsed_time = minf(match_duration, elapsed_time + delta)
	var shrink_progress := clampf(elapsed_time / zone_shrink_duration, 0.0, 1.0)
	var current_zone_radius := lerpf(starting_zone_radius, final_zone_radius, shrink_progress)
	var outside_zone := Vector2(player.global_position.x, player.global_position.z).length() > current_zone_radius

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
		hud.update_match(match_duration - elapsed_time, current_zone_radius, outside_zone)

	if elapsed_time >= match_duration:
		match_ended = true
		hud.show_end_state("TRAINING MATCH COMPLETE")


func _on_player_eliminated() -> void:
	match_ended = true
	hud.show_end_state("MATCH OVER - PLAYER DOWN")
