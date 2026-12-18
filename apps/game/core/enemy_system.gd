class_name EnemySystem
extends RefCounted
# Comportamiento de los enemigos en un fotograma: elección del rival a poseer, movimiento, hechizos, cargas,
# avisos de zona y rotura de marcas. Usa CombatSystem para el daño al jugador y para emitir efectos.
# Solo datos y reglas: nada de nodos, dibujado ni audio.

const Palette = preload("res://core/palette.gd")

var state: RunState
var combat: CombatSystem
var survival: SurvivalSystem

func _init(run_state: RunState, combat_system: CombatSystem, survival_system: SurvivalSystem) -> void:
	state = run_state
	combat = combat_system
	survival = survival_system

func _effect(pos: Vector2, color: Color, kind := "burst", size := 1., duration := .34, vector := Vector2.ZERO) -> void:
	combat.effect_requested.emit(pos, color, kind, size, duration, vector)

func danger(p: Vector2, r: float, delay: float, kind := 0) -> void:
	state.hazards.append({"kind": kind, "p": p, "r": r, "left": delay, "d": delay})

func smash(p: Vector2) -> void:
	for m in state.marks.duplicate():
		if combat.rel(m.p).distance_to(combat.rel(p)) < 2.65:
			state.marks.erase(m)
			state.pieces += 1
			_effect(m.p, Palette.GOLD, "burst", 2.)
			combat.sound_requested.emit("boom", -7.)

# Un hechizo apunta antes de salir; una esquiva nunca lo redirige.
func launch(e: Dictionary) -> void:
	var world: int = state.boss_world if e.i == 4 else state.planet
	var count: int = 5 if e.i == 4 else (3 if e.i == 2 else 1)
	var speed: float = [7.8, 9., 8.5, 7.2][world]
	for index in count:
		var dir: Vector2 = e.aim.rotated((index - (count - 1) * .5) * .25)
		state.bolts.append({"world": world, "p": e.p + dir * .48, "dir": dir, "speed": speed, "life": 1.72, "age": 0., "boss": e.i == 4, "strength": (.65 if e.weak > 0 else 1.) * e.dmg})
	e.recoil = .18
	_effect(e.p, Palette.SPELL[world], "ring", .75, .22)
	combat.sound_requested.emit("spell", -13.)

func advance_spells(dt: float) -> void:
	for b in state.bolts.duplicate():
		b.life -= dt
		b.age += dt
		b.p += b.dir * b.speed * dt
		var hit: bool = combat.rel(b.p).length() < (.73 if b.boss else .57)
		if hit or b.life <= 0.:
			state.bolts.erase(b)
			_effect(b.p, Palette.SPELL[b.world], "burst", .64 if hit else .34, .2)
			if hit and state.clocks.boost <= 0:combat.hurt((6 if b.boss else 3) * b.strength)

# Solo el movimiento propio hace avanzar los pies; la separación y el retroceso son deslizamientos.
func walk_enemy(e: Dictionary, delta: Vector2) -> void:
	e.p += delta
	var distance := delta.length()
	e.moving = distance > .0001
	if not e.moving:return
	if absf(delta.x) > .045 * distance:e.dir = 1 if delta.x > 0 else -1
	var stride: float = [1.02, .95, 1.24, 1.14, 2.18][e.i]
	e.walk = fposmod(e.walk + distance / stride, 1.)

# Mueve y hace actuar a todos los enemigos un fotograma. Elige el rival a poseer (state.target)
# y devuelve los enemigos al alcance del jugador.
func step(dt: float) -> Array:
	var near := []
	var best := INF
	state.target = {}
	var grid := {}
	var hunter_speed: float = survival.hunter_speed() if state.endless else 0.
	var can: bool = state.clocks.possess <= 0 and (state.host < 0 or state.clocks.chain > 0 or state.shell <= state.shell_max * .4)
	for e in state.mobs.duplicate():
		var r := combat.rel(e.p)
		var d := r.length()
		var i: int = e.i
		if d < state.mods.range:near.append(e)
		var threshold: float = .4 if e.elite else minf(1., (.9 if state.perks[21] else .75) + (.12 if e.infection > 0 else 0.))
		if can and i < 4 and not e.thief and (not e.elite or state.perks[26]) and d <= 5. * (1. + state.perks[6] * .4 + state.stats[4] * .03) and e.h <= e.cap * threshold:
			var priority := d - state.heading.dot(r.normalized()) * .85
			if priority < best:
				state.target = e
				best = priority
		e.flash -= dt
		if i == 5:continue
		e.moving = false
		if e.shock > 0 and i < 4:continue
		e.recoil = maxf(0., e.recoil - dt)
		if e.cast > 0:
			e.cast = maxf(0., e.cast - dt)
			if e.cast == 0:launch(e)
			continue
		if state.clocks.cloak > 0 and e.charge <= 0:continue
		if not e.thief and e.charge <= 0 and absf(r.x) > .22:e.dir = -1 if r.x > 0 else 1
		e.wait -= dt
		var big := i == 4
		var speed: float = hunter_speed if e.hunter else [2.15, 1.22, 1.72, 1.55, 2.35][i] * (1. + minf(.95, state.elapsed * .0018)) * e.spd
		if e.ice > 0:speed *= .75 if big else .4
		if e.thief:
			if d < 7:
				walk_enemy(e, r.normalized() * dt * (1.1 if e.ice > 0 else 2.75))
			continue
		if not big and state.clocks.volley <= 0 and e.charge <= 0 and d > 4. and d < 9.5 and e.wait < 5.4 and state.bolts.size() < 10:
			e.cast = .62
			e.aim = -r.normalized()
			e.wait = randf_range(6., 8.)
			state.clocks.volley = maxf(.68, 1.22 - state.elapsed * .003)
			continue
		if d < 15. and not big and e.charge <= 0:
			var cell := Vector2i((r / 1.4).floor())
			for offset in [Vector2i.ZERO, Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				if grid.has(cell + offset):
					var diff: Vector2 = r - grid[cell + offset]
					var space := 1.36 - diff.length()
					if space > 0:e.p += diff.normalized() * space * minf(.5, dt * 6.)
			grid[cell] = r
		if big and state.planet == 2 and not state.endless and d < 3.:smash(e.p)
		if e.charge > 0:
			if absf(e.aim.x) > .045:e.dir = 1 if e.aim.x > 0 else -1
			e.charge -= dt
			if e.charge < .42:
				e.p += e.aim * dt * 18.
				if big and state.planet == 2 and not state.endless:smash(e.p)
		elif d < 6 and e.wait <= 0 and state.planet * 4 + i in [5, 6, 9, 10, 13, 14, 15] and not big:
			e.wait = 5. + randf() * 3.
			danger(state.pos, 1.32, 1.18)
		elif d < 8 and e.wait <= 0 and (big or state.planet * 4 + i in [3, 4, 8, 11, 12]):
			e.wait = 3.2 / e.rate if big else 5.
			if big:
				e.aim = -r.normalized()
				launch(e)
			if big and state.boss_world <= 1:
				if state.boss_world == 0:
					for j in [-1, 0, 1]:danger(state.pos + Vector2(j * 2.7, 0).rotated(state.elapsed), 1.85, 1.1, 2)
				else:
					for j in 5:danger(state.pos + r.normalized() * (j - 2) * 2., 1.55, .85 + j * .19, 3)
			elif big and state.boss_world == 2 and d < 3.4:
				danger(e.p, 3.7, .92, 4)
				if not state.endless:smash(e.p)
			elif big and state.boss_world == 3 and d > 5.5:
				for j in 6:danger(state.pos + Vector2.RIGHT.rotated(j * TAU / 6.) * 2.75, 1.5, 1.05)
				danger(state.pos, 1.55, 1.4)
			else:
				e.aim = -r.normalized()
				e.charge = 1.22
		elif d > .68:
			walk_enemy(e, (survival.intercept_direction(r, speed) if e.hunter else -r.normalized()).rotated(sin(state.elapsed * (8. if e.mutant > 0 else 2.) + e.seed) * (1.18 if e.mutant > 0 else .19)) * dt * speed)
		if d < (1.45 if big else .8):combat.hurt((8 if big else 3 + i * .65) * (.65 if e.weak > 0 else 1.) * e.dmg)
	return near
