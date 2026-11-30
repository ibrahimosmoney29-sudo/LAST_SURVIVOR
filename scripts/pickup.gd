extends Area3D

@export_enum("health", "ammo") var pickup_kind: String = "health"
@export var amount: int = 25

@onready var visual: MeshInstance3D = $Visual


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	var material := StandardMaterial3D.new()
	material.roughness = 0.38
	if pickup_kind == "health" or pickup_kind == "medkit":
		material.albedo_color = Color(0.18, 0.72, 0.38, 1.0)
	else:
		material.albedo_color = Color(0.82, 0.64, 0.18, 1.0)
	visual.set_surface_override_material(0, material)


func _on_body_entered(body: Node3D) -> void:
	if body.has_method("collect_pickup"):
		if bool(body.call("collect_pickup", pickup_kind, amount)):
			queue_free()
