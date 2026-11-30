extends Node3D

@onready var player: CharacterBody3D = $Player
@onready var hud: CanvasLayer = $HUD


func _ready() -> void:
	player.connect("ammo_changed", Callable(hud, "update_ammo"))
	player.connect("reload_state_changed", Callable(hud, "set_reloading"))
