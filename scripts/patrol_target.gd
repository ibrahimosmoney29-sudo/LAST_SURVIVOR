extends CharacterBody3D

@export var hit_points: int = 4
@export var patrol_speed: float = 1.8
@export var patrol_offsets: Array[Vector3] = [
	Vector3(0, 0, 0),
	Vector3(5, 0, 0),
	Vector3(5, 0, 5),
	Vector3(0, 0, 5)
]

var current_hit_points: int
var patrol_index: int = 1
var home_position: Vector3
var gravity: float = float(ProjectSettings.get_setting("physics/3d/default_gravity"))

@onready var visual: MeshInstance3D = $Visual


func _ready() -> void:
	current_hit_points = hit_points
	home_position = global_position
	patrol_index = 1 if patrol_offsets.size() > 1 else 0


func _physics_process(delta: float) -> void:
	if patrol_offsets.is_empty() or current_hit_points <= 0:
		return

	var destination := home_position + patrol_offsets[patrol_index]
	var direction := destination - global_position
	direction.y = 0.0

	if direction.length() < 0.45:
		patrol_index = (patrol_index + 1) % patrol_offsets.size()
		destination = home_position + patrol_offsets[patrol_index]
		direction = destination - global_position
		direction.y = 0.0

	direction = direction.normalized()
	velocity.x = direction.x * patrol_speed
	velocity.z = direction.z * patrol_speed
	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		velocity.y = 0.0

	if direction.length_squared() > 0.001:
		look_at(global_position + direction, Vector3.UP)
	move_and_slide()


func take_hit() -> void:
	current_hit_points -= 1
	if current_hit_points <= 0:
		queue_free()
		return

	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.78, 0.24, 0.12, 1.0)
	material.roughness = 0.8
	visual.set_surface_override_material(0, material)
