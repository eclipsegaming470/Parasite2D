class_name SurvivalSystem
extends RefCounted
# Reglas del modo Supervivencia: mejoras por turnos, objetivo y flujo de enemigos, y velocidad de los cazadores.
# Solo datos y reglas: nada de nodos. Las cifras viven en data/survival.tres (SurvivalBalance).

const TURN_KEYS := {2: "res", 3: "qty", 4: "spd", 5: "dmg"}

var state: RunState
var balance: SurvivalBalance
var hunters: Array  # por planeta: qué especies son cazadores

func _init(run_state: RunState, survival_balance: SurvivalBalance, hunter_table: Array) -> void:
	state = run_state
	balance = survival_balance
	hunters = hunter_table

func reset() -> void:
	state.turns = {"res": 0., "qty": 0., "spd": 0., "dmg": 0.}
	state.spawn_acc = 0.

# Aplica la mejora de la oleada que empieza. La oleada 1 es la llegada y no mejora nada.
func advance_wave(wave: int) -> void:
	var key: String = TURN_KEYS.get((wave - 1) % 5 + 1, "")
	if key == "":return
	var value := balance.late_multiplier if float(wave - 1) >= balance.late_minute else 1.
	state.turns[key] += value

func minutes() -> float:
	return state.elapsed / 60.

# Vida de un enemigo común al nacer. Cada enemigo conserva el valor con que nació.
func life(base: float) -> float:
	var resistance: float = state.turns.res + state.penalty
	return base * (1. + balance.life_per_resistance * resistance + balance.life_per_minute * minutes())

func damage_multiplier() -> float:
	return 1. + balance.damage_per_turn * state.turns.dmg

func speed_multiplier() -> float:
	return pow(balance.speed_factor, state.turns.spd)

# Enemigos vivos que debería haber ahora.
func target() -> int:
	var n := int(ceil(balance.target_per_wave * state.wave * pow(balance.quantity_factor, state.turns.qty)))
	if not state.boss.is_empty():n = int(n / balance.boss_target_divisor)
	return n

# Apariciones por segundo: el vacío se rellena rápido y el exceso entra despacio, nunca se frena del todo.
func spawn_rate() -> float:
	var rate := balance.spawn_rate_base + balance.spawn_rate_step * (state.wave - 1)
	return rate * (balance.rate_below_target if state.mobs.size() < target() else balance.rate_above_target)

func at_safety_cap() -> bool:
	return state.mobs.size() >= balance.safety_cap

func is_hunter(planet: int, species_index: int) -> bool:
	return species_index < 4 and hunters[planet][species_index]

# Velocidad de un cazador: fracción de la velocidad base del parásito, interpolada por minutos.
func hunter_speed() -> float:
	var m := minutes()
	var xs := balance.hunter_minutes
	var ys := balance.hunter_fraction
	if m <= xs[0]:return ys[0] * balance.parasite_base_speed
	for i in range(1, xs.size()):
		if m <= xs[i]:
			var t := (m - xs[i - 1]) / (xs[i] - xs[i - 1])
			return lerpf(ys[i - 1], ys[i], t) * balance.parasite_base_speed
	return ys[ys.size() - 1] * balance.parasite_base_speed
