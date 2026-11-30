extends StaticBody3D

@export var hit_points: int = 3
var current_hit_points: int

@onready var visual: MeshInstance3D = $Visual


func _ready() -> void:
	current_hit_points = hit_points


func take_hit() -> void:
	current_hit_points -= 1
	if current_hit_points <= 0:
		queue_free()
		return

	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.85, 0.28, 0.12, 1)
	material.roughness = 0.8
	visual.set_surface_override_material(0, material)
