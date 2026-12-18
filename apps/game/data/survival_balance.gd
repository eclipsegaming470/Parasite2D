class_name SurvivalBalance
extends Resource
# Cifras del modo Supervivencia (docs/design/survival.md). Todas son parámetros de prueba: se ajustan aquí,
# no en el código. Una entrega nueva añade sus campos al final.

# Calendario por turnos (ciclo de 5 oleadas: llegada, resistencia, cantidad, velocidad, daño y jefe).
@export var life_per_resistance: float = .20
@export var life_per_minute: float = .03
@export var quantity_factor: float = 1.25
@export var speed_factor: float = 1.06
@export var damage_per_turn: float = .12
@export var late_minute: float = 20.
@export var late_multiplier: float = 1.5

# Población por flujo.
@export var target_per_wave: int = 20
@export var spawn_rate_base: float = 1.6
@export var spawn_rate_step: float = .5
@export var rate_below_target: float = 2.
@export var rate_above_target: float = .35
@export var safety_cap: int = 500
@export var boss_target_divisor: float = 2.

# Cazadores: fracción de la velocidad base del parásito según el minuto (curva por puntos).
@export var parasite_base_speed: float = 5.35
@export var hunter_max_share: float = .25
@export var hunter_minutes: PackedFloat32Array = PackedFloat32Array([0., 2., 4., 5., 6.5, 10., 15., 20.])
@export var hunter_fraction: PackedFloat32Array = PackedFloat32Array([.45, .60, .75, .90, 1., 1.10, 1.20, 1.25])
