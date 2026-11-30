extends CharacterBody3D
class_name SurvivorController

signal ammo_changed(current: int, reserve: int)
signal weapon_changed(weapon_name: String)
signal reload_state_changed(is_reloading: bool)
signal health_changed(current: int, maximum: int)
signal pickup_collected(message: String)
signal inventory_changed(medkits: int)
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
@export var aim_field_of_view: float = 58.0
@export var aim_shoulder_offset: float = 0.55
@export var aim_transition_speed: float = 8.0
@export var maximum_health: int = 100

var camera_pitch: float = deg_to_rad(-12.0)
var gravity: float = float(ProjectSettings.get_setting("physics/3d/default_gravity"))
var fire_timer: float = 0.0
var reload_timer: float = 0.0
var ammo_in_magazine: int = 24
var reserve_ammo: int = 96
var current_weapon_slot: int = 1
var weapon_name: String = "ARC RIFLE"
var primary_ammo: int = 24
var primary_reserve: int = 96
var secondary_ammo: int = 12
var secondary_reserve: int = 60
var is_reloading: bool = false
var current_health: int = 100
var medkit_count: int = 0
var is_eliminated: bool = false
var is_aiming: bool = false
var animation_time: float = 0.0

@onready var camera_pivot: Node3D = $CameraPivot
@onready var spring_arm: SpringArm3D = $CameraPivot/SpringArm3D
@onready var camera: Camera3D = $CameraPivot/SpringArm3D/Camera3D
@onready var body_visual: Node3D = $BodyVisual
@onready var left_leg: MeshInstance3D = $BodyVisual/LeftLeg
@onready var right_leg: MeshInstance3D = $BodyVisual/RightLeg
@onready var left_arm: MeshInstance3D = $BodyVisual/LeftArm
@onready var right_arm: MeshInstance3D = $BodyVisual/RightArm


func _ready() -> void:
	mouse_sensitivity = GameSettings.mouse_sensitivity
	_configure_input_actions()
	ammo_in_magazine = magazine_size
	primary_ammo = magazine_size
	primary_reserve = reserve_ammo
	current_health = maximum_health
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	camera_pivot.rotation.x = camera_pitch
	ammo_changed.emit(ammo_in_magazine, reserve_ammo)
	health_changed.emit(current_health, maximum_health)
	inventory_changed.emit(medkit_count)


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


	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT:
		is_aiming = event.pressed
		_update_aim_state()

	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if Input.mouse_mode == Input.MOUSE_MODE_VISIBLE:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		else:
			_try_fire()


func _physics_process(delta: float) -> void:
	if is_eliminated:
		return

	fire_timer = maxf(0.0, fire_timer - delta)
	camera.fov = lerpf(camera.fov, aim_field_of_view if is_aiming else 75.0, delta * aim_transition_speed)
	spring_arm.position.x = move_toward(
		spring_arm.position.x,
		aim_shoulder_offset if is_aiming else 0.0,
		delta * aim_transition_speed * 0.12
	)

	if is_reloading:
		reload_timer -= delta
		if reload_timer <= 0.0:
			_finish_reload()

	if not is_on_floor():
		velocity.y -= gravity * delta

	var move_input := Input.get_vector("move_left", "move_right", "move_forward", "move_back")

	# Use camera yaw only. Including camera pitch here makes forward movement
	# progressively slower when the player looks up or down.
	var move_direction := Vector3(move_input.x, 0.0, move_input.y)
	move_direction = move_direction.rotated(Vector3.UP, camera_pivot.global_rotation.y).normalized()

	var target_speed := sprint_speed if Input.is_action_pressed("sprint") else walk_speed
	var target_velocity := move_direction * target_speed
	velocity.x = move_toward(velocity.x, target_velocity.x, acceleration * delta)
	velocity.z = move_toward(velocity.z, target_velocity.z, acceleration * delta)

	if is_aiming:
		body_visual.rotation.y = camera_pivot.rotation.y
	elif move_direction.length_squared() > 0.001:
		body_visual.rotation.y = atan2(-move_direction.x, -move_direction.z)

	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jump_velocity
	if Input.is_action_just_pressed("reload"):
		_start_reload()
	if Input.is_action_just_pressed("use_medkit"):
		_use_medkit()
	if Input.is_action_just_pressed("weapon_primary"):
		_switch_weapon(1)
	if Input.is_action_just_pressed("weapon_secondary"):
		_switch_weapon(2)

	_update_limb_animation(delta, move_input.length_squared() > 0.01)
	move_and_slide()


func _update_limb_animation(delta: float, is_moving: bool) -> void:
	if is_moving and is_on_floor():
		var animation_speed := 14.0 if Input.is_action_pressed("sprint") else 9.0
		var swing_amount := 0.62 if Input.is_action_pressed("sprint") else 0.4
		animation_time += delta * animation_speed
		var swing := sin(animation_time) * swing_amount
		left_leg.rotation.x = swing
		right_leg.rotation.x = -swing
		if not is_aiming:
			left_arm.rotation.x = -swing * 0.28
			right_arm.rotation.x = swing * 0.28
		else:
			left_arm.rotation.x = move_toward(left_arm.rotation.x, 0.0, delta * 8.0)
			right_arm.rotation.x = move_toward(right_arm.rotation.x, 0.0, delta * 8.0)
	else:
		left_leg.rotation.x = move_toward(left_leg.rotation.x, 0.0, delta * 5.0)
		right_leg.rotation.x = move_toward(right_leg.rotation.x, 0.0, delta * 5.0)
		left_arm.rotation.x = move_toward(left_arm.rotation.x, 0.0, delta * 5.0)
		right_arm.rotation.x = move_toward(right_arm.rotation.x, 0.0, delta * 5.0)


func _try_fire() -> void:
	if is_eliminated or is_reloading or fire_timer > 0.0:
		return
	if ammo_in_magazine <= 0:
		_start_reload()
		return

	fire_timer = fire_rate
	body_visual.rotation.y = camera_pivot.rotation.y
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
			target.call("take_hit")


func _switch_weapon(slot: int) -> void:
	if is_eliminated or is_reloading or slot == current_weapon_slot:
		return

	if current_weapon_slot == 1:
		primary_ammo = ammo_in_magazine
		primary_reserve = reserve_ammo
	else:
		secondary_ammo = ammo_in_magazine
		secondary_reserve = reserve_ammo

	current_weapon_slot = slot
	if current_weapon_slot == 1:
		weapon_name = "ARC RIFLE"
		magazine_size = 24
		fire_rate = 0.22
		shot_range = 120.0
		ammo_in_magazine = primary_ammo
		reserve_ammo = primary_reserve
	else:
		weapon_name = "SCOUT PULSE"
		magazine_size = 12
		fire_rate = 0.42
		shot_range = 180.0
		ammo_in_magazine = secondary_ammo
		reserve_ammo = secondary_reserve

	fire_timer = 0.0
	weapon_changed.emit(weapon_name)
	ammo_changed.emit(ammo_in_magazine, reserve_ammo)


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

	if pickup_kind == "medkit":
		if medkit_count >= 3:
			return false
		medkit_count += maxi(1, amount)
		medkit_count = mini(medkit_count, 3)
		inventory_changed.emit(medkit_count)
		pickup_collected.emit("Medkit collected")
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


func _use_medkit() -> void:
	if is_eliminated or medkit_count <= 0 or current_health >= maximum_health:
		return
	medkit_count -= 1
	current_health = mini(maximum_health, current_health + 40)
	health_changed.emit(current_health, maximum_health)
	inventory_changed.emit(medkit_count)
	pickup_collected.emit("Medkit used: +40 health")


func _update_aim_state() -> void:
	if is_aiming:
		body_visual.rotation.y = camera_pivot.rotation.y


func _configure_input_actions() -> void:
	_add_key_action("move_left", KEY_A)
	_add_key_action("move_right", KEY_D)
	_add_key_action("move_forward", KEY_W)
	_add_key_action("move_back", KEY_S)
	_add_key_action("jump", KEY_SPACE)
	_add_key_action("sprint", KEY_SHIFT)
	_add_key_action("reload", KEY_R)
	_add_key_action("use_medkit", KEY_Q)
	_add_key_action("weapon_primary", KEY_1)
	_add_key_action("weapon_secondary", KEY_2)


func _add_key_action(action_name: String, keycode: int) -> void:
	if not InputMap.has_action(action_name):
		InputMap.add_action(action_name)

	var key_event := InputEventKey.new()
	key_event.physical_keycode = keycode
	var already_mapped := false
	for existing_event in InputMap.action_get_events(action_name):
		if existing_event is InputEventKey and existing_event.physical_keycode == keycode:
			already_mapped = true
			break
	if not already_mapped:
		InputMap.action_add_event(action_name, key_event)
