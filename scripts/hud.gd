extends CanvasLayer

var ammo_label: Label
var health_label: Label
var status_label: Label
var match_label: Label
var pickup_label: Label
var is_reloading: bool = false
var pickup_message_timer: Timer


func _ready() -> void:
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
	match_label = _make_label("MATCH 05:00", 20, Control.PRESET_TOP_WIDE, Vector2(0, 20), Vector2(260, 34))
	match_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ammo_label = _make_label("24 / 096", 22, Control.PRESET_BOTTOM_RIGHT, Vector2(-190, -74), Vector2(160, 42))
	ammo_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	status_label = _make_label("WASD MOVE   SHIFT SPRINT   SPACE JUMP   RMB AIM   R RELOAD", 14, Control.PRESET_BOTTOM_LEFT, Vector2(24, -42), Vector2(560, 28))
	pickup_label = _make_label("", 16, Control.PRESET_TOP_WIDE, Vector2(0, 64), Vector2(320, 28))
	pickup_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pickup_message_timer = Timer.new()
	pickup_message_timer.one_shot = true
	pickup_message_timer.wait_time = 2.2
	pickup_message_timer.timeout.connect(_clear_pickup_message)
	add_child(pickup_message_timer)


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


func update_health(current: int, maximum: int) -> void:
	if health_label:
		health_label.text = "HEALTH  %03d / %03d" % [current, maximum]


func update_match(seconds_left: float, zone_radius: float, outside_zone: bool) -> void:
	if match_label:
		var total_seconds := maxi(0, int(ceil(seconds_left)))
		var minutes := int(total_seconds / 60)
		var seconds := total_seconds % 60
		match_label.text = "MATCH  %02d:%02d   |   ZONE %.0fm" % [minutes, seconds, zone_radius]
	if status_label and not is_reloading:
		if outside_zone:
			status_label.text = "WARNING: RETURN TO THE SAFE AREA"
		else:
			status_label.text = "WASD MOVE   SHIFT SPRINT   SPACE JUMP   R RELOAD"


func set_reloading(active: bool) -> void:
	is_reloading = active
	if status_label:
		status_label.text = "RELOADING..." if active else "WASD MOVE   SHIFT SPRINT   SPACE JUMP   R RELOAD"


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
