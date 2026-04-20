@tool

extends Resource

# Resource used to create a new enemy
# Create a new resource and fill in the fields to have a new enemy

class_name EnemyData

@export var unique_id: String
@export var name: String = "Enemy"
@export var max_hp: int = 50
@export var cur_hp: int = 50
@export var sprite: Texture2D
@export var attack_list: Array[Attacks]
@export var defense : int = 0
@export var attack_buff : int = 0
@export var defense_buff : int = 0
@export var overworld_sprite: Texture2D
@export var world_collision_shape: Shape3D
@export var sprite_pixel_size: float = 0.08
@export var enemy_level: int = 1
@export var elemental_weakness : int = 0

func update_health(health_change):
	cur_hp = cur_hp + health_change
	if cur_hp > max_hp:
		cur_hp = max_hp
	elif cur_hp <= 0:
		cur_hp = 0
		play_death()
		
func play_death():
	print("Enemy Defeated!!!!!!")
	
