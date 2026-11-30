extends CharacterBody3D
class_name TrainingOpponent

@export var detection_radius: float = 38.0
@export var movement_speed: float = 3.2
@export var attack_range: float = 10.0
@export var attack_interval: float = 1.8
@export var attack_damage: int = 6

var gravity: float = float(ProjectSettings.get_setting("physics/3d/default_gravity"))
var attack_timer: float = 1.0
var target: SurvivorController


func _ready() -> void:
	target = get_node_or_null("../Player") as SurvivorController


func _physics_process(delta: float) -> void:
	if target == null or target.is_eliminated:
		velocity.x = move_toward(velocity.x, 0.0, movement_speed * delta)
		velocity.z = move_toward(velocity.z, 0.0, movement_speed * delta)
		if not is_on_floor():
			velocity.y -= gravity * delta
		move_and_slide()
		return

	attack_timer = maxf(0.0, attack_timer - delta)
	var offset := target.global_position - global_position
	offset.y = 0.0
	var distance := offset.length()

	if distance <= detection_radius:
		if distance > attack_range:
			var direction := offset.normalized()
			velocity.x = move_toward(velocity.x, direction.x * movement_speed, movement_speed * 3.0 * delta)
			velocity.z = move_toward(velocity.z, direction.z * movement_speed, movement_speed * 3.0 * delta)
			look_at(global_position + direction, Vector3.UP)
		else:
			velocity.x = move_toward(velocity.x, 0.0, movement_speed * 4.0 * delta)
			velocity.z = move_toward(velocity.z, 0.0, movement_speed * 4.0 * delta)
			look_at(target.global_position, Vector3.UP)
			if attack_timer <= 0.0:
				target.take_damage(attack_damage)
				attack_timer = attack_interval
	else:
		velocity.x = move_toward(velocity.x, 0.0, movement_speed * delta)
		velocity.z = move_toward(velocity.z, 0.0, movement_speed * delta)

	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		velocity.y = 0.0
	move_and_slide()
