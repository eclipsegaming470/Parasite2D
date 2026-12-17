class_name MutationDef
extends Resource
# Una mutación: texto, estadística que modifica y cuánto cambia por rango, rareza y tope de rangos (0 = sin tope).

@export var display_name: String = ""
@export var benefit: String = ""
@export var cost_stat: String = ""
@export var cost_per_rank: int = 0
@export var rarity: int = 0
@export var rank_cap: int = 0
