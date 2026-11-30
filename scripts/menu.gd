extends Control
class_name MainMenuScreen

func _ready() -> void:
	_build_interface()

func _build_interface() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var background := ColorRect.new()
	background.color = Color(0.035,0.055,0.052,1)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)
	var title := Label.new()
	title.text = "LAST_SURVIVOR"
	title.position = Vector2(92,90)
	title.size = Vector2(700,78)
	title.add_theme_font_size_override("font_size",50)
	title.add_theme_color_override("font_color",Color(0.91,0.94,0.87))
	add_child(title)
	var subtitle := Label.new()
	subtitle.text = "A WORLD THAT DOESN'T WAIT FOR YOU."
	subtitle.position = Vector2(98,166)
	subtitle.size = Vector2(600,32)
	subtitle.add_theme_font_size_override("font_size",17)
	subtitle.add_theme_color_override("font_color",Color(0.58,0.69,0.62))
	add_child(subtitle)
	var description := Label.new()
	description.text = "Gather. Craft. Explore. Build a place to survive."
	description.position = Vector2(100,220)
	description.size = Vector2(600,30)
	description.add_theme_font_size_override("font_size",18)
	add_child(description)
	var layout := VBoxContainer.new()
	layout.position = Vector2(100,300)
	layout.size = Vector2(390,190)
	layout.add_theme_constant_override("separation",14)
	add_child(layout)
	_add_button(layout,"WILDERNESS SURVIVAL","WILDERNESS")
	_add_button(layout,"APOCALYPSE SURVIVAL","APOCALYPSE")
	var footer := Label.new()
	footer.text = "EARLY ACCESS PROTOTYPE  |  GODOT 4  |  THIRD-PERSON SURVIVAL"
	footer.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	footer.position = Vector2(90,-38)
	footer.size = Vector2(650,24)
	footer.add_theme_font_size_override("font_size",12)
	footer.add_theme_color_override("font_color",Color(0.48,0.56,0.51))
	add_child(footer)

func _add_button(parent: VBoxContainer, caption: String, mode: String) -> void:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(350,58)
	button.add_theme_font_size_override("font_size",18)
	button.pressed.connect(_start_mode.bind(mode))
	parent.add_child(button)

func _start_mode(mode: String) -> void:
	GameSession.selected_mode = mode
	get_tree().change_scene_to_file("res://scenes/survival_world.tscn")
