extends Node

# Basic player information
@export var cur_health : int = 10
@export var max_health : int = 10
@export var player_base_damage : int = 1
@export var player_sprite : Texture2D
@export var sprite_scale : Vector2 = Vector2(1, 1)
@export var player_magic : int = 10
@export var max_player_magic : int = 10
@export var defense : int = 0
@export var attack_boost : int = 0
var SPEED : int = 2

# Set the player sprite on load
func _ready():
	var child_sprite = $Sprite2D
	child_sprite.texture = player_sprite
	child_sprite.scale = sprite_scale

# Function that lets the player take damage, ensures that health doesn't go below 0 or above their max_health, and if it falls to 0 kill them
func take_damage(damage_to_take):
	PlayerInformation.current_player_health = clamp(PlayerInformation.current_player_health - damage_to_take, 0, PlayerInformation.max_player_health)
	if PlayerInformation.current_player_health <= 0:
		PlayerInformation.current_player_health = 0
		play_death()
		
func play_death():
	print("You have died!!!!!!")
	get_tree().quit()
