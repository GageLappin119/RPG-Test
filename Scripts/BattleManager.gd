extends Node

# Global script that manages entering battles
# Current active zone is the area that the player encounters an enemy, so let's say someone 
#	encountered a goomba in the woods versus in bowser's castle, there's going to be a different set of enemies they could interact with
var current_active_zone : ZoneData

var is_player_battling : bool = false

var previous_location : Vector3 = Vector3.ZERO
var encountered_enemy_location : Vector3 = Vector3.ZERO

# Make it so on area change the defeated_enemies array is wiped

var defeated_enemies: Array[String] = []
var current_enemy_map_id: String

var just_won_battle : bool = false

# Keeps track of what enemy was touched so it knows what types of encounters it should load
var enemy_that_was_touched : EnemyData

func _ready():
	# --- TESTING BLOCK ---

	current_active_zone = load("res://Assets/Zones/Testing_Area.tres")
	enemy_that_was_touched = load("res://Assets/Enemies/Goomba.tres")
	
	print("Test Data Loaded into BattleManager")
	# ----------------------

func start_battle(enemy: EnemyData):
	enemy_that_was_touched = enemy
	get_tree().call_deferred("change_scene_to_file", "res://Scenes/New_Battle_Scene.tscn")
