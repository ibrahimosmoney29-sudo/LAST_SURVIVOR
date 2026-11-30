extends CanvasLayer

var ammo_label: Label
var status_label: Label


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

	ammo_label = Label.new()
	ammo_label.text = "24 / 96"
	ammo_label.add_theme_font_size_override("font_size", 22)
	ammo_label.add_theme_color_override("font_color", Color(0.94, 0.97, 1.0, 1.0))
	ammo_label.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	ammo_label.position = Vector2(-190, -74)
	ammo_label.size = Vector2(160, 42)
	ammo_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	add_child(ammo_label)

	status_label = Label.new()
	status_label.text = "WASD MOVE   SHIFT SPRINT   SPACE JUMP   R RELOAD"
	status_label.add_theme_font_size_override("font_size", 14)
	status_label.add_theme_color_override("font_color", Color(0.9, 0.93, 0.88, 0.9))
	status_label.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	status_label.position = Vector2(24, -42)
	status_label.size = Vector2(520, 28)
	add_child(status_label)


func update_ammo(current: int, reserve: int) -> void:
	if ammo_label:
		ammo_label.text = "%02d / %03d" % [current, reserve]


func set_reloading(active: bool) -> void:
	if status_label:
		status_label.text = "RELOADING..." if active else "WASD MOVE   SHIFT SPRINT   SPACE JUMP   R RELOAD"
