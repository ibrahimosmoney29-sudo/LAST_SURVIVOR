extends CharacterBody3D

signal ammo_changed(current: int, reserve: int)
signal reload_state_changed(is_reloading: bool)
signal health_changed(current: int, maximum: int)
signal pickup_collected(message: String)
signal eliminated

@export var walk_speed: float = 5.0
@export var sprint_speed: float = 8.0
@export var jump_velocity: float = 4.8
@export var mouse_sensitivity: float = 0.0025
@export var acceleration: float = 18.0
@export var fire_rate: float = 0.22
@export var shot_range: float = 120.0
@export var magazine_size: int = 24
@export var reload_duration: float = 1.6
@export var maximum_health: int = 100

var camera_pitch: float = deg_to_rad(-12.0)
var gravity: float = float(ProjectSettings.get_setting("physics/3d/default_gravity"))
var fire_timer: float = 0.0
var reload_timer: float = 0.0
var ammo_in_magazine: int = 24
var reserve_ammo: int = 96
var is_reloading: bool = false
var current_health: int = 100
var is_eliminated: bool = false

@onready var camera_pivot: Node3D = $CameraPivot
@onready var camera: Camera3D = $CameraPivot/SpringArm3D/Camera3D
@onready var body_visual: Node3D = $BodyVisual


func _ready() -> void:
	ammo_in_magazine = magazine_size
	current_health = maximum_health
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	camera_pivot.rotation.x = camera_pitch
	ammo_changed.emit(ammo_in_magazine, reserve_ammo)
	health_changed.emit(current_health, maximum_health)


func _unhandled_input(event: InputEvent) -> void:
	if is_eliminated:
		return

	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		camera_pivot.rotation.y -= event.relative.x * mouse_sensitivity
		camera_pitch = clampf(
			camera_pitch - event.relative.y * mouse_sensitivity,
			deg_to_rad(-55.0),
			deg_to_rad(35.0)
		)
		camera_pivot.rotation.x = camera_pitch

	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		elif event.keycode == KEY_R:
			_start_reload()

	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if Input.mouse_mode == Input.MOUSE_MODE_VISIBLE:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		else:
			_try_fire()


func _physics_process(delta: float) -> void:
	if is_eliminated:
		return

	fire_timer = maxf(0.0, fire_timer - delta)

	if is_reloading:
		reload_timer -= delta
		if reload_timer <= 0.0:
			_finish_reload()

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
		body_visual.rotation.y = atan2(-move_direction.x, -move_direction.z)

	if Input.is_key_pressed(KEY_SPACE) and is_on_floor():
		velocity.y = jump_velocity

	move_and_slide()


func _try_fire() -> void:
	if is_eliminated or is_reloading or fire_timer > 0.0:
		return
	if ammo_in_magazine <= 0:
		_start_reload()
		return

	fire_timer = fire_rate
	ammo_in_magazine -= 1
	ammo_changed.emit(ammo_in_magazine, reserve_ammo)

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


func _start_reload() -> void:
	if is_eliminated or is_reloading or ammo_in_magazine >= magazine_size or reserve_ammo <= 0:
		return
	is_reloading = true
	reload_timer = reload_duration
	reload_state_changed.emit(true)


func _finish_reload() -> void:
	var needed := magazine_size - ammo_in_magazine
	var loaded := mini(needed, reserve_ammo)
	ammo_in_magazine += loaded
	reserve_ammo -= loaded
	is_reloading = false
	reload_state_changed.emit(false)
	ammo_changed.emit(ammo_in_magazine, reserve_ammo)


func take_damage(amount: int) -> void:
	if is_eliminated or amount <= 0:
		return
	current_health = maxi(0, current_health - amount)
	health_changed.emit(current_health, maximum_health)
	if current_health == 0:
		is_eliminated = true
		eliminated.emit()
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func collect_pickup(pickup_kind: String, amount: int) -> bool:
	if is_eliminated or amount <= 0:
		return false

	if pickup_kind == "health":
		if current_health >= maximum_health:
			return false
		var previous_health := current_health
		current_health = mini(maximum_health, current_health + amount)
		health_changed.emit(current_health, maximum_health)
		pickup_collected.emit("Health +" + str(current_health - previous_health))
		return true

	if pickup_kind == "ammo":
		if reserve_ammo >= 180:
			return false
		var previous_ammo := reserve_ammo
		reserve_ammo = mini(180, reserve_ammo + amount)
		ammo_changed.emit(ammo_in_magazine, reserve_ammo)
		pickup_collected.emit("Ammo +" + str(reserve_ammo - previous_ammo))
		return true

	return false
