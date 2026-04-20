@tool

extends Area3D

class_name Zone_Connector

# Handles teleporting between areas

@export var Connector_name: String     # The name of the zone they are connecting to, must match
@export var Transporting_Scene: String # The scene they are being teleported to
@export var Zone_location: Vector3     # The spot the player will be teleported to

func _ready():
	Zone_location = $Exit_Spot.global_position
	
func _on_body_entered(body):
	if body.is_in_group("Player"):
		print("Trying to load ", Transporting_Scene)
		PlayerInformation.just_teleported = true
		PlayerInformation.connecting_name = Connector_name
		PlayerInformation.spawn_scene = Transporting_Scene
		get_tree().call_deferred("change_scene_to_file", Transporting_Scene)
