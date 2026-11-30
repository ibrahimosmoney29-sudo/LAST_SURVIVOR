extends Node3D

@onready var player: CharacterBody3D = $Player
@onready var hud: CanvasLayer = $HUD


func _ready() -> void:
	player.ammo_changed.connect(hud.update_ammo)
	player.reload_state_changed.connect(hud.set_reloading)
