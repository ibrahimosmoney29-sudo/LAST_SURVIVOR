extends StaticBody3D
class_name SurvivalResource

@export var resource_type: String = "wood"
@export var amount: int = 3
@export var display_name: String = "Resource"

func interact(player: Node) -> void:
	if player.add_resource(resource_type, amount):
		player.show_message("+%d %s" % [amount, display_name])
		queue_free()
