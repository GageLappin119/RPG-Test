extends PathFollow3D

# Script to control how the enemy moves along the path

@export var enemy_data: EnemyData
@export var patrol_speed: float = 3.0
@export var map_id: String 

@onready var enemy_node = $CharacterBody3D
@onready var sprite = $CharacterBody3D/Sprite3D

var last_pos: Vector3

func _ready():
	# 1. Check if our specific name is in the graveyard
	if BattleManager.defeated_enemies.has(map_id):
		queue_free() # We are dead, don't even load
		return

	rotation_mode = PathFollow3D.ROTATION_NONE
	if enemy_data:
		enemy_node.setup_from_resource(enemy_data)
		# Tell the child our ID so it can tell the BattleManager when touched
		enemy_node.map_id = map_id 

func _process(delta):
	progress += patrol_speed * delta
	
	if global_position.x > last_pos.x + 0.01:
		sprite.flip_h = false 
	elif global_position.x < last_pos.x - 0.01:
		sprite.flip_h = true
		
	last_pos = global_position
