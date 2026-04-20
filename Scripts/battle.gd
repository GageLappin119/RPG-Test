extends Node

@export var menu_rect : Control
@export var turnCount : int = 1
@export var player : Node3D
@export var enemy_scene: PackedScene
@export var item_scene : PackedScene


var displayed_nodes: Array[PackedScene] = []
var spawned_enemy_nodes: Array[Node] = [] # Stores the enemies in the current scene
var battle_has_started : bool = false	  
var current_option = 0					  # Keeps track of menu options
var selected_menu_choice = 0					  # Keeps track of enemy in the menu
var player_health : Label
var player_magic : Label
var transcript : RichTextLabel
@export var cheese : Texture2D
var list_range = [0, 9]
var selected_enemy : int = 0

@export var possible_enemy_locations: Array[StaticBody3D]

# Enumerate to control the menu 
enum menu {BASE_MENU, ATTACK_MENU, ITEMS_MENU, SPECIAL_MENU, OPTIONS_MENU}
enum sub_menu {NONE, SUB_SPECIAL_MENU}
var selected_menu : menu = 0
var selected_sub_menu : sub_menu = 0

var is_player_turn : bool = true
var enemy_count = 0

func _ready():
	PlayerInformation.can_move = false
	player_health = menu_rect.get_node("Base_Menu/Health")
	player_magic = menu_rect.get_node("Base_Menu/Exp")
	transcript = menu_rect.get_node("Base_Menu/Transcript")
	
	setup_battle()

	for i in PlayerInformation.player_items:
		create_grid_item(i.item_sprite, i.item_name, 0)

	for i in PlayerInformation.player_attacks:
		create_grid_item(cheese, i.attack_name, 2)

	transcript.append_text("\n" + str(turnCount))
	update_ui()

# Handles input for the battle menu
func _input(event):
	if not is_player_turn: return
	var move_amount = 0
	if event.is_action_pressed("Left"):
		match selected_menu:
			menu.BASE_MENU: move_amount = -2
			menu.ATTACK_MENU:move_amount = -1
			menu.SPECIAL_MENU:move_amount = -1 if selected_sub_menu == sub_menu.SUB_SPECIAL_MENU else 0
		change_selection(move_amount)
	elif event.is_action_pressed("Right"):
		match selected_menu:
			menu.BASE_MENU: move_amount = 2
			menu.ATTACK_MENU: move_amount = 1 
			menu.SPECIAL_MENU: move_amount = 1 if selected_sub_menu == sub_menu.SUB_SPECIAL_MENU else 0
		change_selection(move_amount)
	elif event.is_action_pressed("Up"):
		match selected_menu:
			menu.BASE_MENU:change_selection(-1 if (current_option == 1 or current_option == 3) else 1)
			menu.ITEMS_MENU: change_selection(-1)
			menu.SPECIAL_MENU: change_selection(-1)
	elif event.is_action_pressed("Down"):
		match selected_menu:
			menu.BASE_MENU: change_selection(1 if (current_option == 0 or current_option == 2) else -1)
			menu.ITEMS_MENU: change_selection(1)
			menu.SPECIAL_MENU: change_selection(1)
	
	if event.is_action_pressed("Confirm"):
		handle_confirm()
	if event.is_action_pressed("Return"):
		if selected_sub_menu == sub_menu.SUB_SPECIAL_MENU:
			reset_gui_to_default_state(true)
			selected_menu = menu.SPECIAL_MENU
			selected_sub_menu = sub_menu.NONE
		else:
			selected_menu = 0
			selected_menu_choice = 0
		selected_enemy = 0
		update_ui()
		update_menu_visuals()
		
# Handles the menu option changing, e.g. going from attack to items and such
func change_selection(amount):
	if selected_menu == menu.BASE_MENU:
		current_option = posmod(current_option + amount, 4)
	elif selected_menu == menu.ATTACK_MENU or selected_sub_menu == sub_menu.SUB_SPECIAL_MENU:
		selected_enemy = posmod(selected_enemy + amount, spawned_enemy_nodes.size())
	elif selected_menu == menu.ITEMS_MENU:
		selected_menu_choice = clamp(selected_menu_choice + amount, 0, PlayerInformation.player_items.size() - 1)
	elif selected_menu == menu.SPECIAL_MENU:
		selected_menu_choice = clamp(selected_menu_choice + amount, 0, PlayerInformation.player_attacks.size() - 1)
	elif selected_menu == menu.OPTIONS_MENU:
		pass
	update_menu_visuals()
	
func handle_confirm():
	if selected_menu == menu.BASE_MENU:
		if current_option == 0:
			selected_menu = menu.ATTACK_MENU
		elif current_option == 1:
			if not PlayerInformation.player_items.size() == 0:
				selected_menu = menu.ITEMS_MENU
				update_ui()
		elif current_option == 2: # Special Attack
			selected_menu = menu.SPECIAL_MENU
			update_ui()
		elif current_option == 3: # Options
			selected_menu = menu.OPTIONS_MENU
			update_ui()
		update_menu_visuals()
	elif selected_menu == menu.ITEMS_MENU:
		PlayerInformation.use_item(selected_menu_choice)
		
		var child_to_remove = menu_rect.get_node("Container/GridContainer").get_child(selected_menu_choice)
		menu_rect.get_node("Container/GridContainer").remove_child(child_to_remove)
		child_to_remove.queue_free()
		
		selected_menu = 0
		reset_gui_to_default_state(false)
		selected_menu_choice = 0
		start_enemy_turn()
	elif selected_menu == menu.ATTACK_MENU:
		transcript.append_text(await deal_damage_to_enemy(PlayerInformation.player_attacks[0]))
		selected_enemy = 0
		start_enemy_turn()
	elif selected_menu == menu.SPECIAL_MENU:
		if selected_sub_menu == sub_menu.SUB_SPECIAL_MENU:
			if PlayerInformation.current_player_magic_points - PlayerInformation.player_attacks[selected_menu_choice].magic_cost >= 0:
				PlayerInformation.current_player_magic_points = clamp(PlayerInformation.current_player_magic_points - PlayerInformation.player_attacks[selected_menu_choice].magic_cost, 0, PlayerInformation.max_player_magic_points)
				await deal_damage_to_enemy(PlayerInformation.player_attacks[selected_menu_choice])
				start_enemy_turn()
		else:
			selected_sub_menu = sub_menu.SUB_SPECIAL_MENU if (PlayerInformation.current_player_magic_points - PlayerInformation.player_attacks[selected_menu_choice].magic_cost >= 0) else sub_menu.NONE
		update_menu_visuals()
# ---------------------------------------------------------------------------------------------------------------
# Handle battle
func deal_damage_to_enemy(chosen_attack : Attacks):
	is_player_turn = false
	update_menu_visuals()
	var target_enemy = spawned_enemy_nodes[selected_enemy]
	var is_dead = target_enemy.update_health(chosen_attack)
	target_enemy.get_node("Damage_Label").visible = true
	await get_tree().create_timer(0.5).timeout
	target_enemy.get_node("Damage_Label").visible = false
	
	if is_dead:
		spawned_enemy_nodes.remove_at(selected_enemy)
		target_enemy.queue_free()

	return "\nPlayer dealt " + str(chosen_attack.attack_power) + " to " + str(selected_enemy)

# Handle enemy fights
func start_enemy_turn():
	if spawned_enemy_nodes.size() == 0:
		transcript.append_text("HUHHHH")
		player_won()
		return
	
	reset_gui_to_default_state(false)
	selected_menu = 0
	is_player_turn = false
	
	transcript.append_text("\nEnemy is thinking...\n")
	await get_tree().create_timer(1.0).timeout
	
	var current_size : int = spawned_enemy_nodes.size()
	for enemy in spawned_enemy_nodes.slice(0, current_size):
		if is_instance_valid(enemy):
			transcript.append_text(enemy.take_turn(self) + "\n")
			await get_tree().create_timer(0.5).timeout
	is_player_turn = true
	selected_menu_choice = 0
	transcript.append_text("\nPlayer's Turn!")
	turnCount += 1
	transcript.append_text("\n" + str(turnCount))
	reset_gui_to_default_state(false)


# ---------------------------------------------------------------------------------------------------------------
func create_grid_item(item_sprite, item_name, which_grid):
	var new_item = item_scene.instantiate()
	new_item.get_node("Sprite2D").texture = item_sprite
	new_item.get_node("Item_Name").text = item_name
	var grid_choice : String = ""
	match which_grid:
		0:
			grid_choice = "Container/GridContainer"
		1:
			grid_choice = "Container/GridContainer2"
		2: 
			grid_choice = "Container/GridContainer3"
	menu_rect.get_node(grid_choice).add_child(new_item)

func update_grid(which_grid):
	var grid
	var menu_header = $Menu/Label
	var enemy_name = $Menu/Enemy_Name
	menu_header.visible = true
	match which_grid:
		0: # Items
			grid = menu_rect.get_node("Container/GridContainer")
			menu_header.text = "Items"
		1: # Attack
			grid = menu_rect.get_node("Container/GridContainer2")
			menu_header.text = "Attacks"
			enemy_name.visible = true
		2: # Special Attacks
			grid = menu_rect.get_node("Container/GridContainer3")
			menu_header.text = "Special Attacks"
		3: # Menu
			grid = menu_rect.get_node("Container/GridContainer4")
			menu_header.text = "Menu"
	grid.visible = true
	for i in grid.get_child_count():
		if which_grid == 2:
			if PlayerInformation.current_player_magic_points - PlayerInformation.player_attacks[i].magic_cost < 0:
				grid.get_child(i).get_node("Panel3").visible = true
				grid.get_child(i).get_node("Sprite2D2").visible = (true if i == selected_menu_choice else false)
				continue
		grid.get_child(i).get_node("Sprite2D2").visible = (true if i == selected_menu_choice else false)
		grid.get_child(i).get_node("Panel3").visible = false		
	if selected_menu_choice < list_range[0]:
		grid.get_child(selected_menu_choice).visible = true
		grid.get_child(selected_menu_choice + 10).visible = false
		list_range[0] = clamp(list_range[0] - 1, 0, 20)
		list_range[1] = clamp(list_range[1] - 1, 9, 30)
	elif selected_menu_choice > list_range[1]:
		list_range[0] = clamp(list_range[0] + 1, 0, 21)
		list_range[1] = clamp(list_range[1] + 1, 9, 30)
		grid.get_child(selected_menu_choice).visible = true
		grid.get_child(selected_menu_choice - 10).visible = false

# Meant to handle the dymanic changes to each individual menu
func update_menu_visuals():
	if is_player_turn == true:
		$Menu.visible = true
		# If player is in the base_menu then make it so they can select options
		if selected_menu == menu.BASE_MENU:
			for i in menu_rect.get_node("Base_Menu/ColorRect").get_child_count():
				menu_rect.get_node("Base_Menu/ColorRect").get_child(i).modulate = Color.BLUE_VIOLET if i == current_option else Color.WHITE
		
		# If the player is trying to attack determine which enemy they've selected
		if selected_menu == menu.ATTACK_MENU:
			update_grid(1)
			var enemy_name55 = $Menu/Enemy_Name
			for i in spawned_enemy_nodes.size():
				var enemy = spawned_enemy_nodes[i]
				var is_selected = (i == selected_enemy)
				enemy.get_node("Sprite3D2").visible = is_selected
				if is_selected:
					enemy_name55.text = enemy.enemy_name + " " + str(enemy.enemy_hp) + " / " + str(enemy.max_hp)
		if selected_menu == menu.SPECIAL_MENU and selected_sub_menu == sub_menu.NONE:
			update_grid(2)
		if selected_menu == menu.OPTIONS_MENU:
			update_grid(3)
		# Handle selecting items
		if selected_menu == menu.ITEMS_MENU:
			update_grid(0)
		if selected_sub_menu == sub_menu.SUB_SPECIAL_MENU and selected_menu == menu.SPECIAL_MENU:
			var enemy_name55 = $Menu/Enemy_Name
			enemy_name55.visible = true
			for i in spawned_enemy_nodes.size():
				var enemy = spawned_enemy_nodes[i]
				var is_selected = (i == selected_enemy)
				enemy.get_node("Sprite3D2").visible = is_selected
				if is_selected:
					enemy_name55.text = enemy.enemy_name + " " + str(enemy.enemy_hp) + " / " + str(enemy.max_hp)
	else:
		$Menu.visible = false

func reset_gui_to_default_state(is_returning):
	if not is_returning:
		selected_enemy = 0
		selected_menu_choice = 0
		selected_menu = menu.BASE_MENU
		selected_sub_menu = sub_menu.NONE
	else:
		selected_sub_menu = sub_menu.NONE
	var grid = menu_rect.get_node("Container/GridContainer")
	var grid1 = menu_rect.get_node("Container/GridContainer2")
	var grid2 = menu_rect.get_node("Container/GridContainer3")
	var grid3 = menu_rect.get_node("Container/GridContainer4")

	$Menu/Label.visible = false
	$Menu/Enemy_Name.visible = false
	menu_rect.get_node("Base_Menu").visible = true
	menu_rect.get_node("Container").visible = false
	
	for child in grid.get_children():
		child.visible = false
	grid.visible = false
	
	for child in grid1.get_children():
		child.visible = false
	grid1.visible = false
	
	for child in grid2.get_children():
		child.visible = false
	grid2.visible = false
	
	for child in grid3.get_children():
		child.visible = false
	grid3.visible = false
	
	for enemy in spawned_enemy_nodes:
		enemy.get_node("Sprite3D2").visible = false
	menu_rect.get_node("Container").visible = false
	
	player_health.text = "HP: " + str(PlayerInformation.current_player_health) + "/" + str(PlayerInformation.max_player_health)
	player_magic.text = "MP: " + str(PlayerInformation.current_player_magic_points) + "/" + str(PlayerInformation.max_player_magic_points)
	update_menu_visuals()
	
# Meant for transitioning between the multiple menu states
func update_ui():
	# Standard Menu
	if selected_menu == menu.BASE_MENU:
		reset_gui_to_default_state(false)
		
	# Attack Menu
	elif selected_menu == menu.ATTACK_MENU:
		for i in range(spawned_enemy_nodes.size()):
			if i == selected_menu_choice:
				spawned_enemy_nodes[i].get_node("ColorRect/Name").visible = true
				spawned_enemy_nodes[i].get_node("Sprite3D2").visible = true
			else:
				spawned_enemy_nodes[i].get_node("ColorRect/Name").visible = false
				spawned_enemy_nodes[i].get_node("Sprite3D2").visible = false
				
	# Items Menu
	elif selected_menu == menu.ITEMS_MENU:
		for i in range(menu_rect.get_node("Container/GridContainer").get_child_count()):
			if i < 10:
				menu_rect.get_node("Container/GridContainer").get_child(i).visible = true
		menu_rect.get_node("Container").visible = true
		menu_rect.get_node("Container/GridContainer").get_child(0).get_node("Sprite2D2").visible = true
	elif selected_menu == menu.SPECIAL_MENU:
		menu_rect.get_node("Label").visible = true
		menu_rect.get_node("Label").text = "Special Attacks"
		for i in range(menu_rect.get_node("Container/GridContainer3").get_child_count()):
			if i < 10:
				menu_rect.get_node("Container/GridContainer3").get_child(i).visible = true
		menu_rect.get_node("Container").visible = true
		menu_rect.get_node("Container/GridContainer3").get_child(0).get_node("Sprite2D2").visible = true
	elif selected_menu == menu.OPTIONS_MENU:
		menu_rect.get_node("Label").visible = true
		menu_rect.get_node("Label").text = "Options"
	elif selected_menu == sub_menu.SUB_SPECIAL_MENU:
		for i in range(spawned_enemy_nodes.size()):
			if i == selected_menu_choice:
				spawned_enemy_nodes[i].get_node("ColorRect/Name").visible = true
				spawned_enemy_nodes[i].get_node("Sprite3D2").visible = true
			else:
				spawned_enemy_nodes[i].get_node("ColorRect/Name").visible = false
				spawned_enemy_nodes[i].get_node("Sprite3D2").visible = false

# ---------------------------------------------------------------------------------------------------------------
func setup_battle():
	# Stores what zone / enemy triggered the fight
	var zone = BattleManager.current_active_zone
	var trigger = BattleManager.enemy_that_was_touched
	
	if zone == null or trigger == null:
		print("No battle data found. Did you start from the Overworld?")
		return

	# Stores the possible encounters given the zone and trigger
	var possible_squads = []
	for profile in zone.encounters:
		# Use resource_path for a guaranteed match
		if profile.trigger_enemy.name == trigger.name:
			possible_squads.append(profile.battle_squad)

	# Pick a random encounter based on possible encounters
	# If there are no possible encounters just fight the trigger enemy
	var final_squad = []
	if possible_squads.size() > 0:
		final_squad = possible_squads.pick_random()
		print("Match Found! Spawning squad of size: ", final_squad.size())
	else:
		final_squad = [trigger]
		print("NO MATCH FOUND. Falling back to single trigger enemy.")

	spawn_squad(final_squad)
	battle_has_started = true
	update_ui()
	update_menu_visuals()

# After the encounter is determined add all the enemies to the list

func spawn_squad(squad_data: Array):
	# Clear our list of nodes
	spawned_enemy_nodes.clear()
	
	for i in range(squad_data.size()):
		var data = squad_data[i]
		var new_enemy_node = enemy_scene.instantiate()
		add_child(new_enemy_node)
		
		# Position them
		new_enemy_node.position = possible_enemy_locations[i].global_position
		new_enemy_node.get_node("Sprite3D").pixel_size = 0.067
		print("Spawned_enemies")
		# Setup visuals/data on the node
		if new_enemy_node.has_method("setup"):
			new_enemy_node.setup(data)
		
		# Save the NODE to our list so we can attack it
		spawned_enemy_nodes.append(new_enemy_node)

# Stuff to handle special battle functions
func spawn_custom_enemy(template_data: EnemyData, max_hp: int = 1):
	if enemy_count >= 5:
		return
	# 1. Create a unique copy of the data so we don't change the original file
	var new_data = template_data.duplicate()
	
	# 2. Modify the stats based on percentages (e.g., 0.5 for half health)
	new_data.max_hp = max_hp
	new_data.cur_hp = new_data.max_hp # Start at full (new) health
	new_data.name = "Baby " + new_data.name # Optional: change the name
	
	# 3. Use your existing spawn logic
	var new_enemy_node = enemy_scene.instantiate()
	add_child(new_enemy_node)
	
	# Set position (example: just put it at the end of the line)
	var spacing = 250
	new_enemy_node.position = possible_enemy_locations[spawned_enemy_nodes.size()].global_position
	new_enemy_node.get_node("Sprite3D").pixel_size = template_data.sprite_pixel_size
	# Setup the node with our modified data
	new_enemy_node.setup(new_data)
	
	new_enemy_node.attacks = new_enemy_node.attacks.filter(func(move): return move.attack_name != "Split")
	
	spawned_enemy_nodes.append(new_enemy_node)
	
func player_won():
	transcript.append_text("You won the battle!!!")
	var dead_id = BattleManager.current_enemy_map_id
	if dead_id != "" and not BattleManager.defeated_enemies.has(dead_id):
		BattleManager.defeated_enemies.append(dead_id)
	wait_for(3)
	BattleManager.just_won_battle = true
	PlayerInformation.can_move = true
	get_tree().call_deferred("change_scene_to_file", PlayerInformation.spawn_scene)

func wait_for(time_to_wait):
	await get_tree().create_timer(time_to_wait).timeout
