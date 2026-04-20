extends Node

var just_teleported : bool = false
var connecting_name : String
var spawn_position : Vector3
var spawn_scene : String

var can_move : bool = true

# Persistent player information
var max_player_health : int = 10

enum elements {NONE, FIRE, ICE, WIND, EARTH, WATER}
enum status_conditions {NOTHING, POISION, BURN, FROST, PARALYSIS, ITCH, DIZZY}

var player_base_damage : int = 1
var current_player_health : int = 10
var max_player_magic_points : int = 10
var current_player_magic_points : int = 10
var current_player_level : int = 1
var current_player_experience : int

var player_items : Array[Items]
var player_attacks : Array[Attacks]

func _ready():
	var new_attack = Attacks.new() 
	new_attack.attack_name = "Base"
	new_attack.attack_power = 1
	new_attack.status_condition = status_conditions.POISION
	player_attacks.append(new_attack)
	
	# 1. Create the first one
	new_attack = Attacks.new() 
	new_attack.attack_name = "Spinjitzu"
	new_attack.attack_power = 2
	new_attack.special_function = "attack_multiple"
	new_attack.status_condition = status_conditions.DIZZY
	new_attack.magic_cost = 3
	player_attacks.append(new_attack)

	# 2. Create the second one (This overwrites the variable with a BRAND NEW object)
	new_attack = Attacks.new() 
	new_attack.attack_name = "Fire Punch"
	new_attack.attack_power = 3
	new_attack.magic_cost = 2
	new_attack.attack_element = elements.FIRE
	player_attacks.append(new_attack)

	# 3. Create the third one
	new_attack = Attacks.new()
	new_attack.attack_name = "Omni-Slash"
	new_attack.attack_power = 5
	new_attack.magic_cost = 4
	player_attacks.append(new_attack)
func use_item(item_to_use):
	var item_to_remove = player_items[item_to_use]
	current_player_health = clamp(current_player_health + item_to_remove.health_to_restore, 0, max_player_health)
	current_player_magic_points = clamp(current_player_magic_points + item_to_remove.magic_to_restore, 0, max_player_magic_points)
	player_items.remove_at(item_to_use)
