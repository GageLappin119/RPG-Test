extends Resource
class_name EncounterProfile

# Resource to create encounters, stores what enemy is required to trigger it as well as the enemies that are found within

@export var trigger_enemy: EnemyData
@export var battle_squad: Array[EnemyData]
