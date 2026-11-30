extends Control
class_name MainMenuScreen


func _ready() -> void:
	_build_interface()


func _build_interface() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var background := ColorRect.new()
	background.color = Color(0.035, 0.055, 0.065, 1.0)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)

	var upper_line := ColorRect.new()
	upper_line.color = Color(0.22, 0.38, 0.34, 1.0)
	upper_line.position = Vector2(80, 104)
	upper_line.size = Vector2(5, 150)
	add_child(upper_line)

	var title := Label.new()
	title.text = "LAST_SURVIVOR"
	title.position = Vector2(108, 105)
	title.size = Vector2(650, 76)
	title.add_theme_font_size_override("font_size", 48)
	title.add_theme_color_override("font_color", Color(0.92, 0.94, 0.9, 1.0))
	add_child(title)

	var subtitle := Label.new()
	subtitle.text = "SURVIVE THE ZONE. OUTLAST THE OTHERS."
	subtitle.position = Vector2(112, 180)
	subtitle.size = Vector2(600, 34)
	subtitle.add_theme_font_size_override("font_size", 16)
	subtitle.add_theme_color_override("font_color", Color(0.58, 0.68, 0.65, 1.0))
	add_child(subtitle)

	var menu_layout := VBoxContainer.new()
	menu_layout.position = Vector2(112, 290)
	menu_layout.size = Vector2(300, 220)
	menu_layout.add_theme_constant_override("separation", 14)
	add_child(menu_layout)

	_add_menu_button(menu_layout, "PLAY TRAINING", _start_training)
	_add_menu_button(menu_layout, "SETTINGS", _open_settings)
	_add_menu_button(menu_layout, "QUIT GAME", _quit_game)

	var footer := Label.new()
	footer.text = "EARLY DEVELOPMENT BUILD  |  GODOT 4"
	footer.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	footer.position = Vector2(80, -38)
	footer.size = Vector2(420, 24)
	footer.add_theme_font_size_override("font_size", 12)
	footer.add_theme_color_override("font_color", Color(0.45, 0.52, 0.5, 1.0))
	add_child(footer)

	_create_settings_panel()


func _add_menu_button(parent: VBoxContainer, button_text: String, callback: Callable) -> void:
	var menu_button := Button.new()
	menu_button.text = button_text
	menu_button.custom_minimum_size = Vector2(290, 54)
	menu_button.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	menu_button.add_theme_font_size_override("font_size", 18)
	menu_button.pressed.connect(callback)
	parent.add_child(menu_button)


func _create_settings_panel() -> void:
	var panel := PanelContainer.new()
	panel.name = "SettingsPanel"
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	panel.position = Vector2(-190, -195)
	panel.size = Vector2(380, 390)
	panel.visible = false
	add_child(panel)

	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 16)
	panel.add_child(layout)

	var heading := Label.new()
	heading.text = "SETTINGS"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_size_override("font_size", 26)
	layout.add_child(heading)

	var fps_label := Label.new()
	fps_label.text = "Frame rate limit"
	layout.add_child(fps_label)

	var fps_option := OptionButton.new()
	fps_option.add_item("30 FPS", 30)
	fps_option.add_item("60 FPS", 60)
	fps_option.add_item("90 FPS", 90)
	fps_option.add_item("120 FPS", 120)
	var selected_fps_index := 0
	for item_index in range(fps_option.get_item_count()):
		if fps_option.get_item_id(item_index) == GameSettings.max_fps:
			selected_fps_index = item_index
	fps_option.select(selected_fps_index)
	fps_option.item_selected.connect(_on_fps_selected.bind(fps_option))
	layout.add_child(fps_option)

	var sensitivity_label := Label.new()
	sensitivity_label.text = "Mouse sensitivity: %.4f" % GameSettings.mouse_sensitivity
	layout.add_child(sensitivity_label)

	var sensitivity_slider := HSlider.new()
	sensitivity_slider.min_value = 0.001
	sensitivity_slider.max_value = 0.006
	sensitivity_slider.step = 0.0005
	sensitivity_slider.value = GameSettings.mouse_sensitivity
	sensitivity_slider.value_changed.connect(_on_mouse_sensitivity_changed.bind(sensitivity_label))
	layout.add_child(sensitivity_slider)

	var fullscreen_toggle := CheckButton.new()
	fullscreen_toggle.text = "Fullscreen"
	fullscreen_toggle.button_pressed = GameSettings.fullscreen
	fullscreen_toggle.toggled.connect(_on_fullscreen_toggled)
	layout.add_child(fullscreen_toggle)

	var close_button := Button.new()
	close_button.text = "BACK"
	close_button.custom_minimum_size = Vector2(0, 44)
	close_button.pressed.connect(func() -> void: panel.visible = false)
	layout.add_child(close_button)


func _on_fps_selected(index: int, option: OptionButton) -> void:
	GameSettings.set_max_fps(int(option.get_item_id(index)))


func _on_mouse_sensitivity_changed(value: float, label: Label) -> void:
	GameSettings.set_mouse_sensitivity(value)
	label.text = "Mouse sensitivity: %.4f" % value


func _on_fullscreen_toggled(enabled: bool) -> void:
	GameSettings.set_fullscreen(enabled)


func _start_training() -> void:
	get_tree().change_scene_to_file("res://scenes/main.tscn")


func _open_settings() -> void:
	var panel := get_node_or_null("SettingsPanel")
	if panel:
		panel.visible = true


func _quit_game() -> void:
	get_tree().quit()
