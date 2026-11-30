extends CharacterBody3D

@export var walk_speed: float = 5.0
@export var sprint_speed: float = 8.0
@export var jump_velocity: float = 4.8
@export var mouse_sensitivity: float = 0.0025
@export var acceleration: float = 18.0
@export var fire_rate: float = 0.22
@export var shot_range: float = 120.0

var camera_pitch: float = deg_to_rad(-12.0)
var gravity: float = float(ProjectSettings.get_setting("physics/3d/default_gravity"))
var fire_timer: float = 0.0

@onready var camera_pivot: Node3D = $CameraPivot
@onready var camera: Camera3D = $CameraPivot/SpringArm3D/Camera3D


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	camera_pivot.rotation.x = camera_pitch


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		camera_pivot.rotation.y -= event.relative.x * mouse_sensitivity
		camera_pitch = clamp(
			camera_pitch - event.relative.y * mouse_sensitivity,
			deg_to_rad(-55.0),
			deg_to_rad(35.0)
		)
		camera_pivot.rotation.x = camera_pitch

	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if Input.mouse_mode == Input.MOUSE_MODE_VISIBLE:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		else:
			_try_fire()


func _physics_process(delta: float) -> void:
	fire_timer = maxf(0.0, fire_timer - delta)

	if not is_on_floor():
		velocity.y -= gravity * delta

	var move_input := Vector2.ZERO
	if Input.is_key_pressed(KEY_A):
		move_input.x -= 1.0
	if Input.is_key_pressed(KEY_D):
		move_input.x += 1.0
	if Input.is_key_pressed(KEY_W):
		move_input.y -= 1.0
	if Input.is_key_pressed(KEY_S):
		move_input.y += 1.0
	move_input = move_input.normalized()

	var camera_basis: Basis = camera_pivot.global_transform.basis
	var move_direction: Vector3 = camera_basis * Vector3(move_input.x, 0.0, move_input.y)
	move_direction.y = 0.0
	move_direction = move_direction.normalized()

	var target_speed := sprint_speed if Input.is_key_pressed(KEY_SHIFT) else walk_speed
	var target_velocity := move_direction * target_speed
	velocity.x = move_toward(velocity.x, target_velocity.x, acceleration * delta)
	velocity.z = move_toward(velocity.z, target_velocity.z, acceleration * delta)

	if move_direction.length_squared() > 0.001:
		look_at(global_position + move_direction, Vector3.UP)

	if Input.is_key_pressed(KEY_SPACE) and is_on_floor():
		velocity.y = jump_velocity

	move_and_slide()


func _try_fire() -> void:
	if fire_timer > 0.0:
		return
	fire_timer = fire_rate

	var screen_center := get_viewport().get_visible_rect().size * 0.5
	var ray_origin := camera.project_ray_origin(screen_center)
	var ray_end := ray_origin + camera.project_ray_normal(screen_center) * shot_range
	var query := PhysicsRayQueryParameters3D.create(ray_origin, ray_end)
	query.exclude = [get_rid()]
	var hit := get_world_3d().direct_space_state.intersect_ray(query)

	if not hit.is_empty():
		var target: Object = hit.get("collider")
		if target != null and target.has_method("take_hit"):
			target.take_hit()
