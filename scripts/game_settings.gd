extends Node

const CONFIG_PATH := "user://last_survivor.cfg"

var mouse_sensitivity: float = 0.0025
var max_fps: int = 30
var fullscreen: bool = false


func _ready() -> void:
	_load_settings()
	_apply_display_settings()


func set_mouse_sensitivity(value: float) -> void:
	mouse_sensitivity = clampf(value, 0.001, 0.006)
	_save_settings()


func set_max_fps(value: int) -> void:
	max_fps = clampi(value, 30, 240)
	Engine.max_fps = max_fps
	_save_settings()


func set_fullscreen(enabled: bool) -> void:
	fullscreen = enabled
	_apply_display_settings()
	_save_settings()


func _apply_display_settings() -> void:
	Engine.max_fps = max_fps
	var mode := DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen else DisplayServer.WINDOW_MODE_WINDOWED
	DisplayServer.window_set_mode(mode)


func _load_settings() -> void:
	var config := ConfigFile.new()
	if config.load(CONFIG_PATH) != OK:
		return

	mouse_sensitivity = clampf(float(config.get_value("controls", "mouse_sensitivity", mouse_sensitivity)), 0.001, 0.006)
	max_fps = clampi(int(config.get_value("display", "max_fps", max_fps)), 30, 240)
	fullscreen = bool(config.get_value("display", "fullscreen", fullscreen))


func _save_settings() -> void:
	var config := ConfigFile.new()
	config.set_value("controls", "mouse_sensitivity", mouse_sensitivity)
	config.set_value("display", "max_fps", max_fps)
	config.set_value("display", "fullscreen", fullscreen)
	var error := config.save(CONFIG_PATH)
	if error != OK:
		push_warning("LAST_SURVIVOR: Could not save user settings.")
