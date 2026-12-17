class_name AttackSystem
extends RefCounted
# Ataques del jugador y de sus mutaciones: disparos, barrido, explosión, rayo, perforación, ataques del huésped
# y efectos pasivos de las mutaciones (aliados, misiles, zonas). Usa CombatSystem para el daño y los efectos.
# Solo datos y reglas: lo visual y el sonido salen por las señales de CombatSystem y por las propias.

const Palette = preload("res://core/palette.gd")

signal volley_requested(origin: Vector2, enemy: Dictionary, slot: int, count: int, clone: bool)
signal whip_requested(pos: Vector2, radius: float)

var state: RunState
var combat: CombatSystem
var mutations: MutationSystem

func _init(run_state: RunState, combat_system: CombatSystem, mutation_system: MutationSystem) -> void:
	state = run_state
	combat = combat_system
	mutations = mutation_system

func _effect(pos: Vector2, color: Color, kind := "burst", size := 1., duration := .34, vector := Vector2.ZERO) -> void:
	combat.effect_requested.emit(pos, color, kind, size, duration, vector)

func _sound(sound_name: String, volume := -7.) -> void:
	combat.sound_requested.emit(sound_name, volume)

func strike(e: Dictionary, power: float, color: Color, slot := 0, count := 1) -> void:
	if color != Palette.CYAN and (state.perks[0] or state.perks[1] or state.perks[3]):volley_requested.emit(state.pos, e, slot, count, false)
	else:_effect(state.pos, color, "ray", 1., .13, combat.rel(e.p))
	combat.damage(e, power, .12, true, "host" if color == Palette.CYAN else "shot")

func sweep(radius: float, power: float, color: Color) -> void:
	if color != Palette.PINK:_effect(state.pos, color, "ring", radius)
	for e in state.mobs.duplicate():
		if combat.rel(e.p).length() < radius:combat.damage(e, power, 1.25, true, "whip" if color == Palette.PINK else "host")

func blast(p: Vector2, r: float, n: float) -> void:
	_effect(p, Color("ff6b26"), "burst", r * .68, .42)
	_sound("boom", -13.)
	for e in state.mobs.duplicate():
		if combat.offset_between(p, e.p).length() < r:combat.damage(e, n, .5, true, "fire")

func lightning(origin: Vector2, n: float) -> void:
	var hit := []
	for j in 4:
		var e := combat.closest(origin, 6. if j == 0 else 4.5, hit)
		if e.is_empty():break
		hit.append(e)
		_effect(origin, Palette.CYAN, "arc", 1., .27, combat.offset_between(origin, e.p))
		origin = e.p
		combat.damage(e, n, 0., true, "shock")
	if not hit.is_empty():_sound("spark", -16.)

func pierce(origin: Vector2, direction: Vector2, length: float, width: float, n: float, c: Color, skip := {}) -> void:
	var axis: Vector2 = direction.normalized() if direction.length_squared() > .001 else state.heading
	if c != Palette.GOLD:_effect(origin, c, "beam", width, .2, axis * length)
	else:_effect(origin, c, "piercing", width, .21, axis * length)
	for e in state.mobs.duplicate():
		if e == skip:continue
		var delta := combat.offset_between(origin, e.p)
		if delta.dot(axis) > 0. and delta.dot(axis) < length and absf(delta.cross(axis)) < width:
			combat.damage(e, n, 0., true, "fire" if c != Palette.GOLD else "shot")

func special_attacks(near: Array, power: float) -> void:
	if state.perks[10] and state.clocks.electric <= 0:
		lightning(state.pos, 6. * power * state.perks[10])
		state.clocks.electric = 2.
	if state.perks[13] and state.clocks.laser <= 0:
		pierce(state.pos, combat.rel(near[0].p), 12., .78, 18. * power * state.perks[13], Color("ff5935"))
		_sound("spark", -11.)
		state.clocks.laser = 3.
	if state.perks[14] and state.clocks.missile <= 0:
		for j in 2:
			state.missiles.append({"p": state.pos, "target": near[j % near.size()], "dir": state.heading.rotated(-1.35 + j * 2.7), "left": 2.})
		state.clocks.missile = 3.
	if state.perks[27] and state.clocks.swarm <= 0:
		for j in mutations.swarm_size():
			var p := mutations.brood_point(j)
			var enemy: Dictionary = near[j % near.size()]
			if enemy.h > 0:
				_effect(p, Palette.GOLD, "ray", 1., .115, combat.offset_between(p, enemy.p))
				combat.damage(enemy, 2.5 * power, 0., true, "infection")
		state.clocks.swarm = .95
	if state.perks[28] and state.clocks.vortex <= 0:
		combat.zone(near[0].p, "vortex", 4.8, 2.5)
		state.clocks.vortex = 7.

func host_attack(unit: int, near: Array, power: float) -> bool:
	if (state.planet * 4 + unit) in [2, 3, 5, 6, 8, 9, 10]:
		if combat.rel(near[0].p).length() < 4.5:sweep(4.6, 14. * power, Palette.CYAN)
		else:return false
	else:
		var count: int = 3 if state.planet == 3 or unit == 3 else (2 if state.planet == 1 else 1)
		for j in count:strike(near[j % near.size()], (9. if count == 1 else 5.) * power, Palette.CYAN)
	return true

# Ataques del jugador de un fotograma: ráfaga, barrido, huésped, memoria y mutaciones. near está ordenado de cerca a lejos.
func fire(near: Array) -> void:
	near.sort_custom(func(a, b): return combat.rel(a.p).length_squared() < combat.rel(b.p).length_squared())
	var power := 1. + .04 * (state.level - 1)
	if state.clocks.shot <= 0:
		state.clocks.shot = .8 / state.mods.rate
		state.clocks.fire = .18
		_sound("spines" if state.perks[1] else "shot", -13.)
		var volley: float = power * state.mods.shot
		var count: int = 1 + state.perks[1] + int(state.stats[1] / 2)
		for j in count:
			var e: Dictionary = near[j % near.size()]
			if state.clocks.clone > 0:
				volley_requested.emit(mutations.clone_point(), e, j, count, true)
				combat.damage(e, (3. if j == 0 else 5.) * volley)
			if 2 in state.fusions:pierce(state.pos, combat.rel(e.p), 10., .38, 3. * volley, Palette.GOLD, e)
			if e.i == 4 and j > 0 and near.size() == 1:
				strike(e, 2. * volley, Palette.GOLD, j, count)
				continue
			strike(e, (3. if j == 0 else 7.) * volley, Palette.LIME if j == 0 else Palette.GOLD, j, count)
			if state.perks[3] > 0 and j == 0:
				_sound("acid", -16.)
				for a in near:
					if combat.offset_between(a.p, e.p).length() < 1.7:
						if 0 in state.fusions:a.poison = 3.
						combat.damage(a, state.perks[3] * 4., 0., true, "acid")
	if state.perks[2] > 0 and state.clocks.whip <= 0:
		sweep(3.4, 10. * state.perks[2] * power, Palette.PINK)
		whip_requested.emit(state.pos, 3.4)
		_sound("lash", -12.)
		if 1 in state.fusions:lightning(state.pos, 8. * power)
		state.clocks.whip = 1.7
	if state.host >= 0 and state.clocks.attack <= 0:
		if host_attack(state.host, near, power * state.mods.host * (1.6 if state.elite_host else 1.)):state.clocks.attack = .48 / (1. + state.perks[0] * .12)
	if state.clocks.memory > 0 and state.clocks.echo <= 0:
		if host_attack(state.memory, near, power * .6):state.clocks.echo = .58
	special_attacks(near, power)

# Efectos pasivos de las mutaciones: temporizadores, aliados, misiles y zonas.
func process_mutations(dt: float) -> void:
	state.mutation_time = maxf(0., state.mutation_time - dt)
	if state.perks[18] and state.clocks.shield <= 0:state.shield = true
	if state.perks[30] and state.clocks.copy <= 0:
		state.clocks.copy = 12.
		state.clocks.clone = 5.
		_effect(mutations.clone_point(), Palette.VIOLET, "burst")
	if 3 in state.fusions and state.clocks.blood > 0:state.clocks.regen = maxf(0., state.clocks.regen - 2. * dt)
	for a in state.allies.duplicate():
		a.left -= dt
		if a.left <= 0:
			state.allies.erase(a)
			continue
		var delta := combat.offset_between(a.p, state.pos + Vector2.RIGHT.rotated(state.elapsed + a.unit * 2. + a.get("side", 0)) * 2.3)
		a.p += delta.limit_length(dt * 6.)
		a.shot -= dt
		if a.shot <= 0:
			a.shot = .72
			var victim := combat.closest(a.p, 7.)
			if not victim.is_empty():
				_effect(a.p, Palette.CYAN, "ray", 1., .17, combat.offset_between(a.p, victim.p))
				combat.damage(victim, 3. if a.unit < 0 else 7.)
	for m in state.missiles.duplicate():
		m.left -= dt
		if m.target.h <= 0 or not state.mobs.has(m.target):m.target = combat.closest(m.p, 9.)
		if m.target.is_empty() or m.left <= 0:
			state.missiles.erase(m)
			continue
		var delta := combat.offset_between(m.p, m.target.p)
		m.dir = m.dir.lerp(delta.normalized(), minf(1., dt * 10.)).normalized()
		m.p += m.dir * dt * 11.
		if delta.length() < .65:
			state.missiles.erase(m)
			_effect(m.p, Palette.PINK, "burst", .95)
			combat.damage(m.target, 10. * state.perks[14], 0., true, "fire")
	for z in state.zones.duplicate():
		z.left -= dt
		if z.left <= 0:
			state.zones.erase(z)
			continue
		z.pulse -= dt
		if z.kind == "aftershock":
			if z.left <= .48 and z.pulse <= 0:
				z.pulse = .28
				blast(z.p, z.radius, 12.)
			continue
		if z.kind == "spore" and z.pulse > 0:continue
		z.pulse = .5
		for e in state.mobs.duplicate():
			var delta := combat.offset_between(e.p, z.p)
			if delta.length() > z.radius:continue
			if z.kind == "spore":
				combat.apply_state(e, "poison")
			elif e.i < 4 and not e.thief:
				e.weak = 2.5
				e.p += delta.limit_length(5.5 * dt)
	if state.clocks.status <= 0:
		state.clocks.status = .5
		combat.status_tick()
