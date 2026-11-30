extends CanvasLayer
class_name SurvivorHUD

var ammo_label: Label
var weapon_label: Label
var health_label: Label
var medkit_label: Label
var status_label: Label
var match_label: Label
var pickup_label: Label
var is_reloading: bool = false
var pickup_message_timer: Timer
var pause_overlay: Control
var minimap: MiniMapDisplay
var is_paused: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var reticle := Label.new()
	reticle.text = "+"
	reticle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	reticle.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	reticle.add_theme_font_size_override("font_size", 28)
	reticle.add_theme_color_override("font_color", Color(0.94, 0.97, 1.0, 0.95))
	reticle.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	reticle.position = Vector2(-12, -18)
	reticle.size = Vector2(24, 36)
	add_child(reticle)

	health_label = _make_label("HEALTH 100 / 100", 20, Control.PRESET_TOP_LEFT, Vector2(24, 22), Vector2(240, 34))
	medkit_label = _make_label("MEDKITS 0  |  Q USE", 15, Control.PRESET_TOP_LEFT, Vector2(24, 54), Vector2(240, 28))
	match_label = _make_label("MATCH 05:00", 20, Control.PRESET_TOP_WIDE, Vector2(0, 20), Vector2(260, 34))
	match_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	weapon_label = _make_label("ARC RIFLE  [1]", 15, Control.PRESET_BOTTOM_RIGHT, Vector2(-250, -106), Vector2(220, 28))
	weapon_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	ammo_label = _make_label("24 / 096", 22, Control.PRESET_BOTTOM_RIGHT, Vector2(-190, -74), Vector2(160, 42))
	ammo_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	status_label = _make_label("WASD MOVE   SHIFT SPRINT   SPACE JUMP   RMB AIM   R RELOAD   1/2 WEAPON   Q MEDKIT   ESC PAUSE", 14, Control.PRESET_BOTTOM_LEFT, Vector2(24, -42), Vector2(720, 28))
	pickup_label = _make_label("", 16, Control.PRESET_TOP_WIDE, Vector2(0, 64), Vector2(320, 28))
	pickup_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	minimap = MiniMapDisplay.new()
	minimap.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	minimap.position = Vector2(-164, 20)
	minimap.size = Vector2(140, 140)
	add_child(minimap)
	pickup_message_timer = Timer.new()
	pickup_message_timer.one_shot = true
	pickup_message_timer.wait_time = 2.2
	pickup_message_timer.timeout.connect(_clear_pickup_message)
	add_child(pickup_message_timer)
	_create_pause_menu()


func _make_label(value: String, font_size: int, preset: int, offset: Vector2, label_size: Vector2) -> Label:
	var label := Label.new()
	label.text = value
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", Color(0.94, 0.97, 0.91, 0.96))
	label.set_anchors_and_offsets_preset(preset)
	label.position = offset
	label.size = label_size
	add_child(label)
	return label


func update_ammo(current: int, reserve: int) -> void:
	if ammo_label:
		ammo_label.text = "%02d / %03d" % [current, reserve]


func update_weapon(value: String) -> void:
	if weapon_label:
		weapon_label.text = value + ("  [1]" if value == "ARC RIFLE" else "  [2]")


func update_health(current: int, maximum: int) -> void:
	if health_label:
		health_label.text = "HEALTH  %03d / %03d" % [current, maximum]


func update_inventory(medkits: int) -> void:
	if medkit_label:
		medkit_label.text = "MEDKITS  %d  |  Q USE" % medkits


func update_match(seconds_left: float, zone_radius: float, outside_zone: bool, player_position: Vector3) -> void:
	if minimap:
		minimap.set_map_state(player_position, zone_radius)
	if match_label:
		var total_seconds := maxi(0, int(ceil(seconds_left)))
		var minutes := int(total_seconds / 60)
		var seconds := total_seconds % 60
		match_label.text = "MATCH  %02d:%02d   |   ZONE %.0fm" % [minutes, seconds, zone_radius]
	if status_label and not is_reloading:
		if outside_zone:
			status_label.text = "WARNING: RETURN TO THE SAFE AREA"
		else:
			status_label.text = "WASD MOVE   SHIFT SPRINT   SPACE JUMP   RMB AIM   R RELOAD   1/2 WEAPON   Q MEDKIT   ESC PAUSE"


func set_reloading(active: bool) -> void:
	is_reloading = active
	if status_label:
		status_label.text = "RELOADING..." if active else "WASD MOVE   SHIFT SPRINT   SPACE JUMP   RMB AIM   R RELOAD   Q MEDKIT   ESC PAUSE"


func show_pickup(message: String) -> void:
	if pickup_label:
		pickup_label.text = message
		pickup_message_timer.start()


func _clear_pickup_message() -> void:
	if pickup_label:
		pickup_label.text = ""


func show_end_state(message: String) -> void:
	if status_label:
		status_label.text = message
		status_label.add_theme_font_size_override("font_size", 24)
	if match_label:
		match_label.text = "MATCH ENDED"


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		toggle_pause()
		get_viewport().set_input_as_handled()


func _create_pause_menu() -> void:
	pause_overlay = Control.new()
	pause_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pause_overlay.visible = false
	pause_overlay.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(pause_overlay)

	var dimmer := ColorRect.new()
	dimmer.color = Color(0.015, 0.025, 0.035, 0.78)
	dimmer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pause_overlay.add_child(dimmer)

	var panel := PanelContainer.new()
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	panel.position = Vector2(-180, -170)
	panel.size = Vector2(360, 340)
	pause_overlay.add_child(panel)

	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 14)
	panel.add_child(layout)

	var heading := Label.new()
	heading.text = "PAUSED"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_size_override("font_size", 28)
	layout.add_child(heading)

	var resume_button := Button.new()
	resume_button.text = "RESUME"
	resume_button.custom_minimum_size = Vector2(0, 44)
	resume_button.pressed.connect(_resume_game)
	layout.add_child(resume_button)

	var restart_button := Button.new()
	restart_button.text = "RESTART TRAINING"
	restart_button.custom_minimum_size = Vector2(0, 44)
	restart_button.pressed.connect(_restart_game)
	layout.add_child(restart_button)

	var menu_button := Button.new()
	menu_button.text = "MAIN MENU"
	menu_button.custom_minimum_size = Vector2(0, 44)
	menu_button.pressed.connect(_return_to_menu)
	layout.add_child(menu_button)

	var quit_button := Button.new()
	quit_button.text = "QUIT GAME"
	quit_button.custom_minimum_size = Vector2(0, 44)
	quit_button.pressed.connect(_quit_game)
	layout.add_child(quit_button)


func toggle_pause() -> void:
	if is_paused:
		_resume_game()
		return
	is_paused = true
	pause_overlay.visible = true
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _resume_game() -> void:
	is_paused = false
	pause_overlay.visible = false
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _restart_game() -> void:
	is_paused = false
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	get_tree().reload_current_scene()


func _quit_game() -> void:
	get_tree().paused = false
	get_tree().quit()


func _return_to_menu() -> void:
	is_paused = false
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().change_scene_to_file("res://scenes/menu.tscn")
