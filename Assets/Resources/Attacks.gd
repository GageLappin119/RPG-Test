extends Resource

# Resource used to create a new attack

class_name Attacks

# Possible status conditions
enum status_conditions {NOTHING, POISION, BURN, FROST, PARALYSIS, ITCH, DIZZY}
enum elements {NONE, FIRE, ICE, WIND, EARTH, WATER}
# Fields used to designate what an attack is
@export var attack_name : String = "Tackle"
@export var attack_power : int = 1
@export var magic_cost : int = 0
@export var status_condition : status_conditions
@export var special_function : String = ""
@export var piercing : int = 0
@export var attack_element : elements
