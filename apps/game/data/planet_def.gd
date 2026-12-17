class_name PlanetDef
extends Resource
# Un planeta: nombre, misión, meta de combustible, decorado y sus especies (la quinta es el jefe).

@export var display_name: String = ""
@export var mission: String = ""
@export var goal: int = 0
@export var props: PackedStringArray = PackedStringArray()
@export var species: Array[SpeciesDef] = []
