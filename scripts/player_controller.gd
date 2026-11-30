extends CharacterBody3D
class_name SurvivorController

signal stats_changed
signal inventory_changed
signal message_changed(text: String)
signal inventory_toggle_requested
signal survivor_died

@export var walk_speed := 5.2
@export var sprint_speed := 7.6
@export var acceleration := 18.0
@export var mouse_sensitivity := 0.0025
@export var maximum_health := 100

var current_health := 100
var hunger := 100.0
var thirst := 100.0
var stamina := 100.0
var inventory: Dictionary = {"wood": 0, "stone": 0, "berries": 0, "water": 0, "scrap": 0, "cloth": 0, "bandages": 0}
var gravity := float(ProjectSettings.get_setting("physics/3d/default_gravity"))
var camera_pitch := deg_to_rad(-12.0)
var needs_tick := 0.0
var hud_tick := 0.0
var is_dead := false
var animation_time := 0.0

@onready var camera_pivot: Node3D = $CameraPivot
@onready var camera: Camera3D = $CameraPivot/SpringArm3D/Camera3D
@onready var body_visual: Node3D = $BodyVisual
@onready var left_leg: MeshInstance3D = $BodyVisual/LeftLeg
@onready var right_leg: MeshInstance3D = $BodyVisual/RightLeg
@onready var left_arm: MeshInstance3D = $BodyVisual/LeftArm
@onready var right_arm: MeshInstance3D = $BodyVisual/RightArm

func _ready() -> void:
	mouse_sensitivity = GameSettings.mouse_sensitivity
	_configure_inputs()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	camera_pivot.rotation.x = camera_pitch
	var old_weapon := get_node_or_null("BodyVisual/BlasterVisual") as Node3D
	if old_weapon:
		old_weapon.visible = false
	var saved := GameSession.load_player()
	if not saved.is_empty() and str(saved.get("mode", "")) == GameSession.selected_mode:
		var p: Array = saved.get("position", [0.0, 0.1, 8.0])
		global_position = Vector3(float(p[0]), float(p[1]), float(p[2]))
		current_health = int(saved.get("health", 100))
		stamina = clampf(float(saved.get("stamina", 100.0)), 0.0, 100.0)
		hunger = float(saved.get("hunger", 100.0))
		thirst = float(saved.get("thirst", 100.0))
		var stored = saved.get("inventory", {})
		if stored is Dictionary:
			for key in stored:
				inventory[str(key)] = int(stored[key])
	stats_changed.emit()
	inventory_changed.emit()
	show_message("Find resources. Stay alive.")

func _unhandled_input(event: InputEvent) -> void:
	if is_dead:
		return
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		camera_pivot.rotation.y -= event.relative.x * mouse_sensitivity
		camera_pitch = clampf(camera_pitch - event.relative.y * mouse_sensitivity, deg_to_rad(-55), deg_to_rad(35))
		camera_pivot.rotation.x = camera_pitch
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if Input.mouse_mode == Input.MOUSE_MODE_VISIBLE:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_E: _interact()
			KEY_I: inventory_toggle_requested.emit()
			KEY_1: _consume("berries", "hunger", 28.0)
			KEY_2: _consume("water", "thirst", 35.0)
			KEY_B: _build_shelter()
			KEY_V: _build_campfire()
			KEY_C: _craft_bandage()
			KEY_3: _consume("bandages", "health", 25.0)
			KEY_F5: _save_game()
			KEY_ESCAPE:
				Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED else Input.MOUSE_MODE_CAPTURED

func _physics_process(delta: float) -> void:
	if is_dead:
		return
	if not is_on_floor():
		velocity.y -= gravity * delta
	var move_input := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction := Vector3(move_input.x, 0.0, move_input.y).rotated(Vector3.UP, camera_pivot.global_rotation.y).normalized()
	var sprinting := Input.is_action_pressed("sprint") and stamina > 1.0 and move_input.length_squared() > 0.01
	var speed := sprint_speed if sprinting else walk_speed
	if sprinting:
		stamina = maxf(0.0, stamina - 24.0 * delta)
	else:
		var recovery := 15.0 if is_on_floor() else 6.0
		if get_parent().has_method("is_near_campfire") and bool(get_parent().call("is_near_campfire", self)):
			recovery += 12.0
		stamina = minf(100.0, stamina + recovery * delta)
	velocity.x = move_toward(velocity.x, direction.x * speed, acceleration * delta)
	velocity.z = move_toward(velocity.z, direction.z * speed, acceleration * delta)
	if direction.length_squared() > 0.001:
		body_visual.rotation.y = atan2(-direction.x, -direction.z)
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = 4.5
	_update_animation(delta, move_input.length_squared() > 0.01)
	move_and_slide()
	hud_tick += delta
	if hud_tick >= 0.25:
		hud_tick = 0.0
		stats_changed.emit()
	needs_tick += delta
	if needs_tick >= 5.0:
		needs_tick = 0.0
		hunger = maxf(0.0, hunger - 0.8)
		thirst = maxf(0.0, thirst - 1.25)
		if hunger <= 0.0 or thirst <= 0.0:
			current_health = maxi(0, current_health - 2)
			if current_health <= 0:
				is_dead = true
				show_message("You are exhausted. Return to the menu and begin again.")
				survivor_died.emit()
		stats_changed.emit()

func _update_animation(delta: float, moving: bool) -> void:
	if moving and is_on_floor():
		animation_time += delta * (13.0 if Input.is_action_pressed("sprint") and stamina > 0.0 else 8.0)
		var swing := sin(animation_time) * 0.42
		left_leg.rotation.x = swing
		right_leg.rotation.x = -swing
		left_arm.rotation.x = -swing * 0.25
		right_arm.rotation.x = swing * 0.25
	else:
		left_leg.rotation.x = move_toward(left_leg.rotation.x, 0.0, delta * 5.0)
		right_leg.rotation.x = move_toward(right_leg.rotation.x, 0.0, delta * 5.0)
		left_arm.rotation.x = move_toward(left_arm.rotation.x, 0.0, delta * 5.0)
		right_arm.rotation.x = move_toward(right_arm.rotation.x, 0.0, delta * 5.0)

func _interact() -> void:
	var origin := camera.global_position
	var query := PhysicsRayQueryParameters3D.create(origin, origin + -camera.global_transform.basis.z * 4.0)
	query.exclude = [get_rid()]
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	if hit.is_empty():
		show_message("Nothing nearby to collect.")
		return
	var target = hit.get("collider")
	if target != null and target.has_method("interact"):
		target.interact(self)
	else:
		show_message("Nothing to collect here.")

func add_resource(kind: String, amount: int) -> bool:
	if not inventory.has(kind):
		inventory[kind] = 0
	inventory[kind] += amount
	inventory_changed.emit()
	return true

func _consume(kind: String, stat: String, value: float) -> void:
	if int(inventory.get(kind, 0)) <= 0:
		show_message("You have no %s." % kind)
		return
	if stat == "hunger":
		hunger = minf(100.0, hunger + value)
	elif stat == "thirst":
		thirst = minf(100.0, thirst + value)
	else:
		current_health = mini(maximum_health, current_health + int(value))
	inventory[kind] -= 1
	inventory_changed.emit()
	stats_changed.emit()
	show_message("Used %s." % kind)

func _craft_bandage() -> void:
	if GameSession.selected_mode == "WILDERNESS":
		if int(inventory.get("berries",0)) < 2 or int(inventory.get("wood",0)) < 1:
			show_message("Crafting needs 2 berries and 1 wood.")
			return
		inventory["berries"] -= 2
		inventory["wood"] -= 1
	else:
		if int(inventory.get("cloth",0)) < 2 or int(inventory.get("berries",0)) < 1:
			show_message("Crafting needs 2 cloth and 1 berry.")
			return
		inventory["cloth"] -= 2
		inventory["berries"] -= 1
	inventory["bandages"] = int(inventory.get("bandages",0)) + 1
	inventory_changed.emit()
	show_message("Bandage crafted. Press 3 to use it.")

func _build_shelter() -> void:
	if get_parent().has_method("build_shelter"):
		get_parent().call("build_shelter", self)

func _build_campfire() -> void:
	if get_parent().has_method("build_campfire"):
		get_parent().call("build_campfire", self)

func _save_game() -> void:
	show_message("Game saved." if GameSession.save_player(self) else "Could not save game.")

func show_message(value: String) -> void:
	message_changed.emit(value)

func _configure_inputs() -> void:
	_add_key("move_left", KEY_A)
	_add_key("move_right", KEY_D)
	_add_key("move_forward", KEY_W)
	_add_key("move_back", KEY_S)
	_add_key("jump", KEY_SPACE)
	_add_key("sprint", KEY_SHIFT)

func _add_key(action: String, key: int) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	var ev := InputEventKey.new()
	ev.physical_keycode = key
	for existing in InputMap.action_get_events(action):
		if existing is InputEventKey and existing.physical_keycode == key:
			return
	InputMap.action_add_event(action, ev)
