@tool

extends CharacterBody3D

@export var stats:EnemyData
var map_id: String

# Sets up the enemy for the overworld, allows for reusing the enemy


# Assigns the sprites and collision shapes to match that of the specific enemy
func setup_from_resource(data: EnemyData):
	stats = data
	$Sprite3D.texture = stats.overworld_sprite
	
	# Generate the pixel-perfect outline
	create_auto_polygon($Sprite3D.texture)

func start_battle():
	print("Combat Initiated with: ", stats.name)
	BattleManager.call_deferred("start_battle",stats)

# If the player enters the collision shape, start the battle
func _on_area_3d_body_entered(body):
	if body.is_in_group("Player"):
		PlayerInformation.spawn_position = body.global_position
		PlayerInformation.spawn_scene = get_tree().current_scene.scene_file_path
		print(get_tree().current_scene.scene_file_path )
		BattleManager.current_enemy_map_id = map_id
		call_deferred("start_battle")

# Creates a collision shape for the enemies based on their sprites
func create_auto_polygon(tex: Texture2D):
	if tex == null: return
	
	# 1. Get the image data
	var image = tex.get_image()
	
	# If the image is compressed (VRAM), we must decompress it to read pixels
	if image.is_compressed():
		image.decompress()
	
	# BitMap requires a specific format to "see" the alpha channel properly
	image.convert(Image.FORMAT_RGBA8)
 	
	var bitmap = BitMap.new()
	
	# 2. Create a "Map" of where the pixels are (ignoring transparency)
	bitmap.create_from_image_alpha(image)
	
	# 3. Trace the outline
	var polygons = bitmap.opaque_to_polygons(Rect2(Vector2.ZERO, image.get_size()))
	
	for points in polygons:
		var polygon_node = CollisionPolygon3D.new()
		
		var p_size = $Sprite3D.pixel_size
		var offset = Vector2(image.get_width() / 2.0, image.get_height() / 2.0)
		
		var points_3d : PackedVector2Array = []
		for p in points:
			var centered_p = (p - offset) * p_size
			points_3d.append(Vector2(centered_p.x, -centered_p.y))
		
		polygon_node.polygon = points_3d
		polygon_node.depth = 0.1 
		
		# Give the new node a name so it's easy to find
		polygon_node.name = "AutoPolygon"
		$Area3D.add_child(polygon_node)
