class_name PossessionSystem
extends RefCounted
# Reglas de posesión: saltar a un rival debilitado, esquivar y abandonar el cuerpo.
# Solo datos y reglas: nada de nodos, dibujado ni audio. Lo que la vista debe mostrar u oír,
# y las acciones de combate que dispara una posesión, salen por señales que conecta run.gd.

signal message_requested(text: String)
signal sound_requested(sound_name: String)
signal effect_requested(pos: Vector2, color_name: String, kind: String, size: float, duration: float, vector: Vector2)
signal host_possessed(host: int)
signal reaction_requested(reaction_id: int, pos: Vector2)
signal freeze_requested(enemy: Dictionary)
signal blast_requested(pos: Vector2, radius: float, power: float)
signal aftershock_requested(pos: Vector2, radius: float, duration: float)

const WORLD_SIZE := 52.0 # Mismo toro que run.gd (SIZE); se unificará en la spec de aparición.

var state: RunState
var species: Array

func _init(run_state: RunState, species_names: Array) -> void:
	state = run_state
	species = species_names

# Distancia con signo sobre el toro, de a hacia b.
func _offset(a: Vector2, b: Vector2) -> Vector2:
	return (b - a + Vector2.ONE * 26.).posmod(WORLD_SIZE) - Vector2.ONE * 26.

# Posee al rival marcado si cumple el umbral; si no, avisa de lo que falta.
func possess() -> void:
	if state.mode != "play":return
	if state.target.is_empty() or not state.mobs.has(state.target) or (state.host >= 0 and state.shell > state.shell_max * .4 and state.clocks.chain <= 0):
		message_requested.emit(("Busca un rival al 90 % de vida o menos" if state.perks[21] else "Busca un rival al 75 % de vida o menos") if state.host < 0 or state.clocks.chain > 0 else "Cambia de cuerpo al 40 % de vida")
		return
	var e: Dictionary = state.target
	var chained: bool = state.clocks.chain > 0
	state.mobs.erase(e)
	if state.host >= 0:abandon()
	state.leap_from = state.pos
	state.travel = e.walk
	state.host = e.i
	state.host_base = e.cap
	if e.infection > 0:
		state.host_base *= 1.2
		reaction_requested.emit(4, e.p)
	state.shell_max = state.host_base * state.mods.shell
	state.shell = state.shell_max
	state.elite_host = e.elite
	state.clocks.elite = 8. if state.elite_host else 0.
	if state.perks[29]:
		state.clocks.slow = 3.
		for enemy in state.mobs.duplicate():
			if _offset(enemy.p, e.p).length() < 6.:freeze_requested.emit(enemy)
		effect_requested.emit(e.p, "cyan", "ring", 6., .65, Vector2.ZERO)
	host_possessed.emit(state.host)
	var jump := _offset(state.pos, e.p)
	effect_requested.emit(state.pos, "cyan", "ray", 2., .28, jump)
	state.pos += jump
	state.target = {}
	state.clocks.chain = 2. if state.perks[20] and not chained and not state.elite_host else 0.
	state.clocks.possess = 0. if state.clocks.chain > 0 else (10. if state.endless else .45)
	if state.elite_host:state.clocks.possess += state.mods.elite
	state.clocks.jump = .4
	state.clocks.immune = 1.
	state.clocks.attack = 0.
	sound_requested.emit("leap")
	effect_requested.emit(state.pos, "cyan", "burst", 2., .34, Vector2.ZERO)
	message_requested.emit("Posesión  /  " + species[state.planet][state.host])

func dash() -> void:
	if state.mode != "play" or state.clocks.dash > 0:return
	state.clocks.dash = state.mods.dash
	state.clocks.boost = .18
	if state.perks[19]:state.clocks.cloak = 2.
	state.clocks.immune = maxf(state.clocks.immune, .34)
	effect_requested.emit(state.pos, "lime", "burst", .85, .34, Vector2.ZERO)
	sound_requested.emit("shot")

# Deja el cuerpo actual: memoria genética, aliado, y explosión con réplica según las mutaciones.
func abandon() -> void:
	if state.perks[23]:
		state.memory = state.host
		state.clocks.memory = 6.
	if state.perks[25]:
		if state.allies.size() >= 4:state.allies.pop_front()
		state.allies.append({"p": state.pos, "unit": state.host, "left": 8., "shot": 0.})
	if state.perks[22]:
		blast_requested.emit(state.pos, 3.6, 22.)
		if 5 in state.fusions:aftershock_requested.emit(state.pos, 3.6, .72)
	state.host = -1
	state.elite_host = false
