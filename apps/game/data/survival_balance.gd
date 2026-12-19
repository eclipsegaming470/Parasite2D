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
@export var safety_cap: int = 60
@export var boss_target_divisor: float = 2.

# Cazadores: fracción de la velocidad base del parásito según el minuto (curva por puntos).
@export var parasite_base_speed: float = 5.35
@export var hunter_max_share: float = .25
@export var hunter_minutes: PackedFloat32Array = PackedFloat32Array([0., 2., 4., 5., 6.5, 10., 15., 20.])
@export var hunter_fraction: PackedFloat32Array = PackedFloat32Array([.45, .60, .75, .90, 1., 1.10, 1.20, 1.25])

# Aparición, persecución y sorpresa (specs/core/survival-pressure).
@export var spawn_distance: float = 13.
@export var forward_share: float = .5
@export var forward_angle_degrees: float = 70.
@export var straight_seconds: float = 3.
@export var park_radius: float = 2.5
@export var park_seconds: float = 4.
@export var park_ring_min: float = 7.
@export var park_ring_max: float = 9.
@export var interceptor_max_time: float = 1.2
@export var burst_first_wave: int = 2
@export var burst_interval: float = 25.
@export var burst_base: int = 5
@export var burst_alert: float = 1.
@export var burst_spread_degrees: float = 14.
@export var ring_first_wave: int = 3
@export var ring_second_in_wave: float = 40.
@export var ring_base: int = 12
@export var ring_distance: float = 9.5
@export var ring_gap_degrees: float = 70.
@export var ring_alert: float = 1.5

# Orbes que caducan y botín del jefe (specs/core/survival-orbs).
@export var orb_life: float = 20.
@export var orb_blink: float = 5.
@export var boss_loot: int = 12

# Jefe periódico escalado (specs/core/survival-boss). El tiempo base propio de cada jefe está en su SpeciesDef.
@export var boss_time_default: float = 120.
@export var boss_time_per_cycle: float = 20.
@export var boss_time_cap: float = 180.
@export var boss_life_per_cycle: float = .40
@export var boss_damage_per_cycle: float = .15
@export var boss_rate_per_cycle: float = .10

# Récords (specs/core/survival-records): el récord de Supervivencia se guarda por mapa y por versión de reglas.
# Sube la versión cuando cambien las reglas de forma que los puntos dejen de ser comparables.
@export var rules_version: int = 1

# Ritmo de niveles: el XP de cada nivel crece de forma exponencial, así que subir no se acelera aunque se mate mucho.
@export var xp_need_base: float = 10.
@export var xp_need_growth: float = 1.3
@export var orb_xp: int = 1
