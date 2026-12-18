class_name SurvivalSystem
extends RefCounted
# Reglas del modo Supervivencia: mejoras por turnos, objetivo y flujo de enemigos, y velocidad de los cazadores.
# Solo datos y reglas: nada de nodos. Las cifras viven en data/survival.tres (SurvivalBalance).

const TURN_KEYS := {2: "res", 3: "qty", 4: "spd", 5: "dmg"}

signal sound_requested(sound_name: String, volume: float)

var state: RunState
var balance: SurvivalBalance
var hunters: Array  # por planeta: qué especies son cazadores
var boss_seconds: Array  # por planeta: tiempo base del jefe (0 = por defecto)

func _init(run_state: RunState, survival_balance: SurvivalBalance, hunter_table: Array, boss_time_table: Array) -> void:
	state = run_state
	balance = survival_balance
	hunters = hunter_table
	boss_seconds = boss_time_table

func reset(best := 0) -> void:
	state.record_before = best
	state.new_record = false
	state.turns = {"res": 0., "qty": 0., "spd": 0., "dmg": 0.}
	state.spawn_acc = 0.
	state.boss_cycle = 1
	state.double_next = false
	state.straight_time = 0.
	state.straight_dir = state.heading
	state.park_time = 0.
	state.park_pos = state.pos
	state.burst_clock = balance.burst_interval
	state.ring_wave = 0
	state.alerts.clear()

# Aplica la mejora de la oleada que empieza. La oleada 1 es la llegada y no mejora nada.
func advance_wave(wave: int) -> void:
	var key: String = TURN_KEYS.get((wave - 1) % 5 + 1, "")
	if key == "":return
	var value := balance.late_multiplier if float(wave - 1) >= balance.late_minute else 1.
	# Un jefe que escapó duplica la siguiente mejora.
	if state.double_next:
		value *= 2.
		state.double_next = false
	state.turns[key] += value

func minutes() -> float:
	return state.elapsed / 60.

# Vida de un enemigo común al nacer. Cada enemigo conserva el valor con que nació.
func life(base: float) -> float:
	return base * (1. + balance.life_per_resistance * state.turns.res + balance.life_per_minute * minutes())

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

# --- Presión: aparición adelantada, anti-aparcamiento, ráfagas y cerco ---

func parked() -> bool:
	return state.park_time >= balance.park_seconds

# Dirección de aparición: con el parásito corriendo recto, la mitad sale por delante o por los flancos.
func spawn_angle() -> float:
	if state.straight_time >= balance.straight_seconds and randf() < balance.forward_share:
		return state.heading.angle() + deg_to_rad(randf_range(-balance.forward_angle_degrees, balance.forward_angle_degrees))
	return randf() * TAU

# Punto de aparición de un enemigo del flujo: fuera de la vista, salvo el anillo cercano si el parásito está quieto.
func spawn_position() -> Vector2:
	if parked():
		return state.pos + Vector2.RIGHT.rotated(randf() * TAU) * randf_range(balance.park_ring_min, balance.park_ring_max)
	return state.pos + Vector2.RIGHT.rotated(spawn_angle()) * balance.spawn_distance

# Hacia dónde corre un cazador: el punto donde estará el parásito, no donde está. r es la posición del enemigo
# respecto al parásito (rel) y distance su módulo.
func intercept_direction(r: Vector2, speed: float) -> Vector2:
	if state.move.length() <= .1:return -r.normalized()
	var t := minf(r.length() / maxf(speed, .1), balance.interceptor_max_time)
	var future: Vector2 = r - state.heading * balance.parasite_base_speed * state.mods.speed * t
	return -future.normalized() if future.length() > .01 else -r.normalized()

# Avanza tiempos, avisos y grupos. Devuelve las posiciones donde deben aparecer enemigos ahora.
func update(dt: float) -> Array:
	if state.move.length() > .1:
		if state.heading.dot(state.straight_dir) > .97:state.straight_time += dt
		else:
			state.straight_time = 0.
			state.straight_dir = state.heading
	else:state.straight_time = 0.
	if (state.pos - state.park_pos).length() <= balance.park_radius:state.park_time += dt
	else:
		state.park_time = 0.
		state.park_pos = state.pos
	var due := []
	for a in state.alerts.duplicate():
		a.left -= dt
		if a.left <= 0.:
			state.alerts.erase(a)
			due.append_array(a.points)
	if state.clocks.rest > 0.:return due
	state.burst_clock -= dt
	if state.wave >= balance.burst_first_wave and state.burst_clock <= 0.:
		state.burst_clock = balance.burst_interval
		queue_burst()
	var into_wave := state.elapsed - (state.wave - 1) * 60.
	if state.wave >= balance.ring_first_wave and state.ring_wave < state.wave and into_wave >= balance.ring_second_in_wave and state.boss.is_empty():
		state.ring_wave = state.wave
		queue_ring()
	return due

# Ráfaga: un grupo desde una sola dirección, avisado antes con una flecha en el borde.
func queue_burst() -> void:
	var angle := spawn_angle()
	var points := []
	for k in balance.burst_base + state.wave:
		var a := angle + deg_to_rad(randf_range(-balance.burst_spread_degrees, balance.burst_spread_degrees))
		points.append(state.pos + Vector2.RIGHT.rotated(a) * (balance.spawn_distance + randf_range(0., 1.5)))
	state.alerts.append({"kind": "burst", "left": balance.burst_alert, "dirs": [Vector2.RIGHT.rotated(angle)], "points": points})
	sound_requested.emit("spell", -6.)

# Cerco: un anillo con un hueco por donde escapar; los marcadores salen en todas las direcciones salvo el hueco.
func queue_ring() -> void:
	var count := balance.ring_base + state.wave
	var gap := deg_to_rad(balance.ring_gap_degrees)
	var start := randf() * TAU
	var points := []
	var dirs := []
	for k in count:
		var a := start + gap * .5 + (TAU - gap) * (float(k) + .5) / count
		points.append(state.pos + Vector2.RIGHT.rotated(a) * balance.ring_distance)
	for k in 12:
		var a := start + TAU * (float(k) + .5) / 12.
		if fposmod(a - start, TAU) > gap:dirs.append(Vector2.RIGHT.rotated(a))
	state.alerts.append({"kind": "ring", "left": balance.ring_alert, "dirs": dirs, "points": points, "gap_start": start})
	sound_requested.emit("boom", -4.)

# --- Jefe periódico ---

# Planeta del jefe de un ciclo: primero el elegido, luego los demás en orden ascendente, y vuelta a empezar.
func boss_world(cycle: int) -> int:
	var count := hunters.size()
	var order := [state.planet]
	for w in count:
		if w != state.planet:order.append(w)
	return order[(cycle - 1) % count]

# Segundos para vencerlo: base propia del jefe + 20 s por ciclo, con tope.
func boss_time(world: int, cycle: int) -> float:
	var base: float = boss_seconds[world] if boss_seconds[world] > 0. else balance.boss_time_default
	return minf(base + balance.boss_time_per_cycle * (cycle - 1), balance.boss_time_cap)

func boss_life_multiplier(cycle: int) -> float:
	return 1. + balance.boss_life_per_cycle * (cycle - 1)

func boss_damage_multiplier(cycle: int) -> float:
	return damage_multiplier() * (1. + balance.boss_damage_per_cycle * (cycle - 1))

func boss_rate(cycle: int) -> float:
	return 1. + balance.boss_rate_per_cycle * (cycle - 1)

# --- Récord ---

# Clave del récord por planeta: la versión de reglas separa los récords que ya no son comparables.
func record_key() -> String:
	return "best_v" + str(balance.rules_version)

# Puntos que faltan para el récord del mapa (0 si ya se superó o no hay récord).
func points_to_record() -> int:
	if state.record_before <= 0:return 0
	return maxi(0, state.record_before - state.score + 1)

# Cierra la partida: devuelve el récord que hay que guardar y deja el resultado fijado.
func finish_run() -> int:
	state.new_record = state.score > state.record_before
	return maxi(state.score, state.record_before)
