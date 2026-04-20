extends Node3D

# Script to control enemy behavior

var enemy_name: String = "Enemy"
var enemy_hp : int = 10
var max_hp : int = 10
var enemy_base_damage : int = 1
var is_dead : bool = false
var attacks : Array[Attacks]
var inflicted_status_condition : String = "Nothing"
var turns_till_condition_wears_off : int = 0

@onready var enemy_sprite = $Sprite3D
@onready var damage_label = $Damage_Label

var stats : EnemyData

func setup(data: EnemyData):
	randomize()
	stats = data
	enemy_name = data.name
	enemy_hp = data.max_hp 
	max_hp = data.max_hp
	attacks = data.attack_list
	enemy_sprite.texture = data.sprite 
	
	print("Spawned enemy: ", enemy_name)

func update_health(hit_by_attack : Attacks):
	damage_label.text = str(hit_by_attack.attack_power)
	var damage_to_take = hit_by_attack.attack_power 
	# if hit_by_attack.attack_element == stats.elemental_weakness:
	# 	damage_to_take += 1
	enemy_hp = clamp(enemy_hp - damage_to_take, 0, max_hp)
	randomize()
	var random_num_range = randi_range(1,2)

	if hit_by_attack.status_condition != 0 and random_num_range == 1:
		print("Hello")
		match hit_by_attack.status_condition:
			0: # Nothing 
				inflicted_status_condition = "NONE"
			1: # Poison
				inflicted_status_condition = "POISON"
				turns_till_condition_wears_off = 3
			2: # Burn
				inflicted_status_condition = "BURN"
			3: # Frost
				inflicted_status_condition = "FROST"
			4: # Paralysis
				inflicted_status_condition = "PARALYSIS"
			5: # Itch
				inflicted_status_condition = "ITCH"
			6: # Dizzy
				inflicted_status_condition = "DIZZY"
	print("Inflicted " + inflicted_status_condition)
	if enemy_hp <= 0:
		is_dead = true
	return is_dead

# Picks a random move and returns the attack power
func deal_damage():
	return attacks.pick_random().attack_power

# enemy picks a move, if that move happens to be a special move use it
func take_turn(battle_scene):
	var move = attacks.pick_random()
	
	print("\n dying from " + inflicted_status_condition + " condition")
	
	if turns_till_condition_wears_off != 0:
		if inflicted_status_condition == "POISON":
			print("Poison hasn't worn off yet")
			enemy_hp = clamp(enemy_hp - 1, 0, max_hp)
		
		turns_till_condition_wears_off = clamp(turns_till_condition_wears_off - 1, 0, 10)
	else:
		print("No condition as of now")

	
	if move.special_function != "" and has_method(move.special_function) and enemy_hp < floor(max_hp / 2):
		return call(move.special_function, battle_scene)
	else:
		return perform_attack(move, battle_scene.player)

func perform_attack(move, player):
	player.take_damage(move.attack_power)
	return ("Enemy attacks for " +  str(move.attack_power) + " with move " + str(move.attack_name))
	
# Creates a duplicate enemy
# Needs to be fixed, initial checks need to be more robust, can't have checks inside otherwise it doesn't work
# Needs to update the frame so the enemy max_health isn't just the initial health
func split_in_two(battle_scene):
	# If HP is more than half, don't split.
	if enemy_hp > (max_hp / 2):
		return ""
		
	# If the enemy is too weak (e.g., 1 HP), don't split further
	if max_hp <= 2:
		return ""

	var health_to_give = enemy_hp / 2
	update_health(-health_to_give)
	self.max_hp = enemy_hp / 2
	battle_scene.spawn_custom_enemy(self.stats, enemy_hp)
	return ("The slime is splitting!")
