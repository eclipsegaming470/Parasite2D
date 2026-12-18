class_name SpeciesDef
extends Resource
# Una especie de huésped de un planeta. El orden dentro del planeta es el índice del arte y del guardado.

@export var display_name: String = ""
@export var life: int = 0
# Cazador: en Supervivencia supera al parásito con el tiempo (por defecto, la especie 0 de cada planeta).
@export var hunter: bool = false
# Solo el jefe: segundos base para vencerlo en Supervivencia (0 = el valor por defecto de data/survival.tres).
@export var boss_seconds: float = 0.
