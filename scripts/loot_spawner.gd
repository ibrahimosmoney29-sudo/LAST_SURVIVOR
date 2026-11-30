extends Node3D

const PICKUP_SCENE: PackedScene = preload("res://scenes/pickup.tscn")

@export var respawn_delay: float = 25.0

var spawn_points: Array[Vector3] = [
	Vector3(7, 0, -6),
	Vector3(-7, 0, -6),
	Vector3(14, 0, -14),
	Vector3(-14, 0, -16),
	Vector3(27, 0, -12),
	Vector3(18, 0, -28),
	Vector3(-22, 0, -24),
	Vector3(4, 0, -32)
]


func _ready() -> void:
	for point_index in range(spawn_points.size()):
		_spawn_at(point_index)


func _spawn_at(point_index: int) -> void:
	if not is_inside_tree() or point_index < 0 or point_index >= spawn_points.size():
		return

	var pickup := PICKUP_SCENE.instantiate() as Area3D
	if pickup == null:
		push_error("LootSpawner: pickup scene root must be an Area3D.")
		return

	var is_health := randf() < 0.3
	pickup.set("pickup_kind", "health" if is_health else "ammo")
	pickup.set("amount", 35 if is_health else 48)
	add_child(pickup)
	pickup.global_position = spawn_points[point_index]
	pickup.tree_exited.connect(_on_pickup_removed.bind(point_index), CONNECT_ONE_SHOT)


func _on_pickup_removed(point_index: int) -> void:
	await get_tree().create_timer(respawn_delay).timeout
	if is_inside_tree():
		_spawn_at(point_index)
