extends Resource
class_name ZoneData

# Resource that sets up zones, keeps track of the zone name as well as all possible encounters for that area

@export var zone_name: String = "Forest"
@export var encounters: Array[EncounterProfile]
