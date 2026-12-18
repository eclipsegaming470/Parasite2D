class_name RunState
extends RefCounted
# Estado de una partida: solo datos, sin nodos, dibujado, audio ni entrada. Las reglas viven en run.gd (por ahora).
# Las entidades (mobs, bolts, items, fx...) siguen siendo diccionarios; tiparlas es una spec posterior.

var mode: String = "home"
var planet: int = 0
var endless: bool = false
var t: float = 0.
var elapsed: float = 0.
var pos: Vector2 = Vector2.ZERO
var heading: Vector2 = Vector2.RIGHT
var move: Vector2 = Vector2.ZERO
var mobs: Array = []
var bolts: Array = []
var travel: float = 0.
var look: int = 1
var leap_from: Vector2 = Vector2.ZERO
var items: Array = []
var fx: Array = []
var hazards: Array = []
var decor: Array = []
var marks: Array = []
var host: int = -1
var shell: float = 0.
var hp: float = 30.
var fuel: int = 0
var pieces: int = 0
var kills: int = 0
var score: int = 0
var mass: int = 0
var level: int = 1
var xp: int = 0
var wave: int = 1
var stats: Array = []
var perks: Array = []
var mods: Dictionary = {}
var previews: Array = []
var bonus_id: int = -1
var host_base: float = 1.
var impact_scale: float = 1.
var hit_pause: float = 0.
var offer: Array = []
var fusions: Array = []
var zones: Array = []
var missiles: Array = []
var allies: Array = []
var shield: bool = false
var revived: bool = false
var memory: int = -1
var elite_host: bool = false
var shell_max: float = 1.
var mutation_message: String = ""
var mutation_time: float = 0.
var serial: int = 0
var clocks: Dictionary = {}
var target: Dictionary = {}
var boss: Dictionary = {}
var boss_world: int = 0
var rerolls: int = 0
var defeated: bool = false
var core: bool = false
var shop: Vector2 = Vector2(5,5)
var combo: int = 0
var best_combo: int = 0
var reaction_id: int = -1
var reaction_count: int = 0
var critical_meter: int = 0

# Estado de entrada y de aviso que reglas y vista comparten (sin leer nada del sistema).
var shake: Vector2 = Vector2.ZERO
var stick: int = -1
var anchor: Vector2 = Vector2.ZERO
var tip: Vector2 = Vector2.ZERO
var notice: String = ""
# Supervivencia: mejoras acumuladas por turnos y acumulador de apariciones (core/survival_system.gd).
var turns: Dictionary = {"res": 0., "qty": 0., "spd": 0., "dmg": 0.}
var spawn_acc: float = 0.
# Supervivencia, presión (core/survival_system.gd): tiempo en línea recta o parado, avisos y ráfagas.
var straight_time: float = 0.
var straight_dir: Vector2 = Vector2.RIGHT
var park_time: float = 0.
var park_pos: Vector2 = Vector2.ZERO
var burst_clock: float = 0.
var ring_wave: int = 0
var alerts: Array = []
# Supervivencia, jefe (core/survival_system.gd): ciclo del jefe actual y mejora doble pendiente tras un escape.
var boss_cycle: int = 1
var double_next: bool = false
# Supervivencia, récord (core/survival_system.gd): récord del mapa al empezar y resultado al morir.
var record_before: int = 0
var new_record: bool = false
