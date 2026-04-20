extends Resource

class_name Items

enum status_conditions {NOTHING, POISION, BURN, FROST, PARALYSIS, SLEEP}

@export var item_sprite : Texture2D

@export var item_name : String
@export var item_description : String

@export var status_to_cure : status_conditions

@export var health_to_restore : int
@export var magic_to_restore : int
