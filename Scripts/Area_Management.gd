extends Node3D

# Manages zones / teleporting
# When the player loads into an area it checks where they came from
# If the zone they came from is linked to one that it has, have the player enter from there

@export var Zone_List: Array[Area3D]

@export var player : CharacterBody3D

func _ready():
	if PlayerInformation.just_teleported:
		for zone in Zone_List:
			if zone.Connector_name == PlayerInformation.connecting_name:
				player.global_position = zone.Zone_location
				PlayerInformation.just_teleported = false
	player_status_update()
				
func player_status_update():
	var player_stat_menu = player.get_node("player_stat_dropdown")
	
	player_stat_menu.get_child(0).text = "Health: " + str(PlayerInformation.current_player_health) + " / " + str(PlayerInformation.max_player_health)
	player_stat_menu.get_child(1).text = "Magic: " + str(PlayerInformation.current_player_magic_points) + " / " + str(PlayerInformation.max_player_magic_points)
	player_stat_menu.get_child(2).text = "Experience: " + str(PlayerInformation.current_player_experience) + " / 100"
	player_stat_menu.get_child(3).text = "Coins: "
	
