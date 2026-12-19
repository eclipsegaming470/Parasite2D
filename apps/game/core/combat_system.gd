class_name CombatSystem
extends RefCounted
# Reglas de daño de la partida: combo y puntuación, estados alterados, reacciones, daño a enemigos y al jugador.
# Solo datos y reglas: nada de nodos, dibujado ni audio. Lo que la vista debe mostrar u oír, y lo que toca al
# mundo (soltar objetos, guardar kills, terminar la partida), sale por señales que conecta run.gd.

const Palette = preload("res://core/palette.gd")
const Torus = preload("res://core/torus.gd")

signal effect_requested(pos: Vector2, color: Color, kind: String, size: float, duration: float, vector: Vector2)
signal sound_requested(sound_name: String, volume: float)
signal message_requested(text: String)
signal drop_requested(pos: Vector2, kind: int)

# Orbes extra al vencer al jefe en Supervivencia (data/survival.tres).
var boss_loot: int = 0
signal kill_counted(key: String)
signal run_finished(won: bool)


const COMBO_WINDOW := 4.
const ELEMENT := {
	"bleed": Color("ff3457"), "poison": Color("93ed35"), "fire": Color("ff7425"),
	"shock": Color("57adff"), "ice": Color("95faff"), "infection": Color("c570ff"),
	"acid": Color("ffda42"), "weak": Color("9077ce"), "mutant": Color("ff68bf"),
	"whip": Color("ff83ce"), "critical": Color("ffeb85")
}
const REACTIONS := [
	["Combustión tóxica", "Veneno + fuego", "Explosión en área", "fire"],
	["Fractura molecular", "Hielo + electricidad", "Rompe el hielo e inflige daño", "ice"],
	["Drenaje sanguíneo", "Sangrado + vampirismo", "Recupera 1 PV extra por baja", "bleed"],
	["Sobrecarga", "Ácido + electricidad", "Descarga en área", "shock"],
	["Asimilación", "Infección + posesión", "El huésped gana 20 % de resistencia", "infection"],
	["Sepsis", "Veneno + sangrado", "Duplica el daño de ambos estados", "poison"],
	["Quebrantamiento", "Hielo + tentáculos", "Gran impacto al romper el hielo", "whip"]
]

var state: RunState

func _init(run_state: RunState) -> void:
	state = run_state

func max_hp() -> float:
	return state.mods.life

# XP para el siguiente nivel; en Supervivencia crece de forma exponencial (data/survival.tres).
var xp_base: float = 10.
var xp_growth: float = 1.3

func need() -> int:
	if state.endless:return int(ceil(xp_base * pow(xp_growth, state.level - 1)))
	return 4 + state.level * 2

# Distancia con signo sobre el toro, de a hacia b. Fórmula en línea (igual que Torus.offset): son caminos calientes.
func offset_between(a: Vector2, b: Vector2) -> Vector2:
	return (b - a + Vector2.ONE * 26.).posmod(Torus.SIZE) - Vector2.ONE * 26.

func rel(p: Vector2) -> Vector2:
	return (p - state.pos + Vector2.ONE * 26.).posmod(Torus.SIZE) - Vector2.ONE * 26.

func _effect(pos: Vector2, color: Color, kind := "burst", size := 1., duration := .34, vector := Vector2.ZERO) -> void:
	effect_requested.emit(pos, color, kind, size, duration, vector)

func multiplier() -> float:
	if state.combo >= 50:return 5.
	if state.combo >= 35:return 3.
	if state.combo >= 20:return 2.
	if state.combo >= 10:return 1.5
	if state.combo >= 5:return 1.2
	return 1.

func register_kill() -> void:
	state.combo += 1
	state.best_combo = maxi(state.combo, state.best_combo)
	state.clocks.combo = COMBO_WINDOW
	state.score += roundi(10 * multiplier())
	state.mass += 6
	if state.combo in [5, 10, 20, 35, 50]:
		state.mass += roundi(5 * multiplier())
		sound_requested.emit("fusion", -14.)
		state.clocks.milestone = 1.

func impact() -> void:
	if state.clocks.impact > 0 or state.impact_scale <= 0:return
	state.clocks.impact = .48
	state.hit_pause = .042 * state.impact_scale
	state.clocks.rumble = maxf(.12, state.clocks.rumble)

func closest(p: Vector2, r: float, skip: Array = []) -> Dictionary:
	var found := {}
	var limit := r * r
	for e in state.mobs:
		if e in skip:continue
		var d := offset_between(p, e.p).length_squared()
		if d < limit:
			found = e
			limit = d
	return found

func zone(p: Vector2, kind: String, r: float, duration: float) -> void:
	if state.zones.size() >= 20:
		for old in state.zones:
			if old.kind == "spore":
				state.zones.erase(old)
				break
	state.zones.append({"p": p, "kind": kind, "radius": r, "left": duration, "pulse": 0.})

func react(id: int, p: Vector2) -> void:
	state.reaction_count += 1
	if state.clocks.reaction < 1. or id == 4:
		state.reaction_id = id
		state.clocks.reaction = 1.4
	var c: Color = ELEMENT[REACTIONS[id][3]]
	_effect(p, c, "ring", 1.9, .38)
	if id in [0, 3]:
		_effect(p, c, "burst", 1.18, .3)
		for other in state.mobs.duplicate():
			if offset_between(p, other.p).length() < 2.65:
				damage(other, 8. if id == 0 else 6., .22, false, REACTIONS[id][3])
	if id in [0, 1, 6]:impact()

func apply_state(e: Dictionary, kind: String) -> void:
	if e.i == 5 or e.h <= 0:return
	match kind:
		"fire":e.fire = 2.5
		"poison":e.poison = maxf(e.poison, 2. if 0 in state.fusions else 1.)
		"shock":e.shock = .34
		"acid":e.acid = 3.
		"ice":e.ice = 2.5
		"infection":e.infection = 3.
		"weak":e.weak = 2.5
	if e.poison > 0 and e.bleed > 0 and not e.sepsis:
		e.sepsis = true
		react(5, e.p)
	if e.lock > 0:return
	var id := -1
	if e.poison > 0 and e.fire > 0:id = 0
	elif e.ice > 0 and e.shock > 0:id = 1
	elif e.acid > 0 and e.shock > 0:id = 3
	elif kind == "whip" and e.ice > 0:id = 6
	if id < 0:return
	e.lock = 1.
	if id == 0:
		e.poison = 0.
		e.fire = 0.
		e.sepsis = false
	elif id == 3:e.acid = 0.
	else:e.ice = 0.
	react(id, e.p)
	if id in [1, 6]:damage(e, 15. if id == 1 else 12., .3, false, "ice")

func status_tick() -> void:
	for e in state.mobs.duplicate():
		if e.bleed > 0:
			damage(e, state.perks[9] * (2 if e.sepsis else 1), 0., false, "bleed")
			e.bleed -= .5
		if e.poison > 0 and e.h > 0:
			if 0 in state.fusions and e.poison > 1.:
				var other := closest(e.p, 2.8, [e])
				if not other.is_empty() and other.poison <= 0:
					other.poison = e.poison - .5
					apply_state(other, "poison")
					_effect(e.p, Palette.LIME, "ray", 1., .14, offset_between(e.p, other.p))
			damage(e, state.perks[11] * (4 if e.sepsis else 2), 0., false, "poison")
			e.poison -= .5
		if e.fire > 0 and e.h > 0:
			damage(e, 1.5, 0., false, "fire")
			e.fire -= .5
		if e.poison <= 0 or e.bleed <= 0:e.sepsis = false

func death_view(e: Dictionary, kind: String) -> void:
	var key := kind
	if key not in ELEMENT:
		key = "infection" if e.infection > 0 else ("ice" if e.ice > 0 else ("acid" if e.acid > 0 else "bleed"))
	if e.infection > 0 and e.i < 4:
		for j in [-1, 1]:
			if state.allies.size() >= 6:break
			state.allies.append({"p": e.p + Vector2(j * .38, 0), "unit": -1, "left": 3., "shot": .32, "side": j})
	if key == "critical" or e.i == 4:impact()
	if e.i >= 4:_effect(e.p, Palette.GOLD, "burst", 1.8)
	if e.i == 5:return
	if state.fx.size() < 95 and rel(e.p).length() < 15.:
		_effect(e.p, ELEMENT[key], "fall", 1., .48, rel(e.p).normalized())
		# effect_requested es síncrona: el efecto recién creado es el último de la lista.
		state.fx.back().style = key
		state.fx.back().unit = (state.boss_world if e.i == 4 else state.planet) * 5 + e.i
		state.fx.back().flip = e.dir < 0

func damage(e: Dictionary, n: float, push := 0., direct := true, kind := "") -> void:
	if e.h <= 0:return
	if direct and e.i != 5:
		if state.perks[9]:e.bleed = 4.
		if state.perks[31] and e.i < 4:e.mutant = 2.
		if state.perks[6] and kind == "shot":e.infection = 3.
		apply_state(e, kind)
		if e.h <= 0:return
		if kind == "shot":
			state.critical_meter += 1
			if state.critical_meter % 8 == 0:
				n *= 1.5
				kind = "critical"
				_effect(e.p, Palette.GOLD, "¡CRÍTICO!", 1., .55, Vector2(0, -2.6))
				impact()
	n *= state.mods.power * (1.2 if e.acid > 0 else 1.)
	if e.i == 4:n = 90. * n / (90. + n * 2.)
	e.h -= n
	if state.perks[12] and e.i < 4 and not e.thief and not e.elite and e.h > 0 and e.h < e.cap * .15:
		_effect(e.p, Palette.PINK, "fang", 1., .24)
		e.h = 0.
	if e.i == 4 and state.planet == 2 and not state.endless and state.pieces < 3:e.h = maxf(e.h, e.cap * .15)
	if e.i < 4 and not e.thief:e.p += rel(e.p).normalized() * push
	e.flash = .1
	if direct and state.fx.size() < 90:_effect(e.p, Palette.WHITE, str(roundi(n)), .8, .52, Vector2(randf_range(-1., 1.), -2))
	if e.h > 0:return
	state.mobs.erase(e)
	death_view(e, kind)
	sound_requested.emit("boom" if e.i >= 4 else "hit", -11.)
	if e.i == 5:
		state.core = true
		message_requested.emit("Núcleo destruido")
		return
	if e.thief:
		state.pieces += 1
		message_requested.emit("Pieza recuperada")
	state.kills += 1
	if state.perks[16]:
		if e.bleed > 0:react(2, e.p)
		state.hp = minf(max_hp(), state.hp + state.perks[16] + int(e.bleed > 0))
		_effect(e.p, Palette.PINK, "drain", 1., .35, rel(e.p) * -1.)
		if 3 in state.fusions:state.clocks.blood = 4.
	if state.perks[11]:zone(e.p, "spore", 2.2, 3.)
	state.fuel += 2
	register_kill()
	kill_counted.emit(str(state.boss_world if e.i == 4 else state.planet) + "kills" + str(e.i))
	drop_requested.emit(e.p, 0)
	if randf() < .15:drop_requested.emit(e.p, 1)
	if e.i == 4:
		state.boss = {}
		state.defeated = true
		state.score += 500
		if state.endless:
			state.rerolls += 1
			for k in boss_loot:drop_requested.emit(e.p + Vector2.RIGHT.rotated(randf() * TAU) * randf_range(.6, 2.4), 1 if k % 4 == 0 else 0)
		state.clocks.rest = 15. if state.endless else 0.
		state.xp += need()
		message_requested.emit("¡Jefe abatido!   +500")

# Daño al jugador: escudo, inmunidad, daño al huésped o a la vida, segunda vida.
func hurt(n: float) -> void:
	if state.clocks.immune > 0:return
	if state.shield:
		state.shield = false
		state.clocks.shield = 10.
		state.clocks.immune = .72
		_effect(state.pos, Palette.CYAN, "burst", 1.4)
		return
	state.clocks.immune = .72
	state.clocks.hurt = .3
	state.clocks.rumble = .18
	sound_requested.emit("hit", -7.)
	n *= state.mods.taken
	if state.host >= 0:
		state.shell -= n
	else:state.hp -= n
	state.hp = maxf(0., state.hp)
	if state.hp <= 0 and state.perks[17] and not state.revived:
		state.revived = true
		state.hp = max_hp() * .5
		state.clocks.immune = 2.
		_effect(state.pos, Palette.GOLD, "burst", 2.)
		message_requested.emit("Muda de piel   /   Segunda vida")
	elif state.hp <= 0:run_finished.emit(false)
