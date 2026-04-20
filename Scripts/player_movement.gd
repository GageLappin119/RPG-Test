extends CharacterBody3D

# Script to handle player movement

class_name Player

var gravity = ProjectSettings.get_setting("physics/3d/default_gravity")

# Changed speed from 1 to 5 for better sliding feel
@export var SPEED : float = 5.0
@export var jump_velocity : float = 4.5 # 10 is very high, 4.5 is a standard jump

@export var cheese : Items
@export var milk : Items

func _ready():
	if BattleManager.just_won_battle:
		self.global_position = PlayerInformation.spawn_position
		BattleManager.just_won_battle = false

func _physics_process(delta):
	# Only move if not in a battle
	if not BattleManager.is_player_battling and PlayerInformation.can_move:
		
		# 1. Handle Gravity
		if not is_on_floor():
			velocity.y -= gravity * delta
		else:
			velocity.y = -0.1 # Keep us pressed to the floor
		
		# 2. Handle Jump (Moved from _input to here)
		if Input.is_action_just_pressed("Jump") and is_on_floor():
			velocity.y = jump_velocity
		
		# 3. Handle Movement Input
		var input_dir = Input.get_vector("Left", "Right", "Up", "Down")
		var direction = Vector3(input_dir.x, 0, input_dir.y).normalized()		
		
		if direction:
			velocity.x = direction.x * SPEED
			velocity.z = direction.z * SPEED
		else:
			# Smooth stop
			velocity.x = move_toward(velocity.x, 0, SPEED)
			velocity.z = move_toward(velocity.z, 0, SPEED)

		# 4. Movement execution
		move_and_slide()
# Function that lets the player take damage, ensures that health doesn't go below 0 or above their max_health, and if it falls to 0 kill them
func take_damage(damage_to_take):
	PlayerInformation.current_player_health = clamp(PlayerInformation.current_player_health - damage_to_take, 0, PlayerInformation.max_player_health)
	if PlayerInformation.current_player_health <= 0:
		PlayerInformation.current_player_health = 0
		play_death()
		
func play_death():
	print("You have died!!!!!!")
	get_tree().quit()


func _on_button_button_up():
	PlayerInformation.player_items.append(cheese.duplicate())
	randomize()
	PlayerInformation.player_items[PlayerInformation.player_items.size() - 1].item_name = str(PlayerInformation.player_items.size()) + "   " + str(randi() % 101)


func _on_button_2_button_down():
	PlayerInformation.player_items.append(milk.duplicate())
	randomize()
