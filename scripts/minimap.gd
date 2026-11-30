extends Control
class_name MiniMapDisplay

@export var world_radius: float = 50.0

var player_position: Vector3 = Vector3.ZERO
var safe_zone_radius: float = 45.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(140, 140)


func set_map_state(world_position: Vector3, zone_radius: float) -> void:
	player_position = world_position
	safe_zone_radius = maxf(0.0, zone_radius)
	queue_redraw()


func _draw() -> void:
	var center := size * 0.5
	var map_radius := minf(size.x, size.y) * 0.43
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.025, 0.045, 0.055, 0.78), true)
	draw_arc(center, map_radius, 0.0, TAU, 64, Color(0.72, 0.78, 0.78, 0.8), 1.5)

	var safe_radius := clampf(safe_zone_radius / maxf(world_radius, 0.001), 0.0, 1.0) * map_radius
	draw_arc(center, safe_radius, 0.0, TAU, 64, Color(0.18, 0.76, 0.96, 0.95), 2.0)

	var safe_world_radius := maxf(world_radius, 0.001)
	var player_offset := Vector2(player_position.x, player_position.z) / safe_world_radius * map_radius
	var player_dot := center + player_offset
	draw_circle(player_dot, 4.5, Color(1.0, 0.86, 0.28, 1.0))
	draw_arc(player_dot, 7.0, 0.0, TAU, 24, Color(0.04, 0.05, 0.05, 0.95), 1.0)
