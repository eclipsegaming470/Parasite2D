class_name WorldSystem
extends RefCounted
# El mundo de la partida: aparición de enemigos y objetos, decorado inicial, oleadas y jefe, avisos de zona,
# marcas y recogida de objetos. Solo datos y reglas: nada de nodos, dibujado ni audio; lo que la vista debe
# mostrar u oír sale por las señales de CombatSystem y por las propias.

const Palette = preload("res://core/palette.gd")
const Torus = preload("res://core/torus.gd")

signal message_requested(text: String)
signal progress_recorded(key: String, per_planet: bool)

var state: RunState
var combat: CombatSystem
var enemies: EnemySystem
var survival: SurvivalSystem
var lives: Array
var species: Array
var props: Array

func _init(run_state: RunState, combat_system: CombatSystem, enemy_system: EnemySystem, survival_system: SurvivalSystem, life_table: Array, species_names: Array, prop_table: Array) -> void:
	state = run_state
	survival = survival_system
	combat = combat_system
	enemies = enemy_system
	lives = life_table
	species = species_names
	props = prop_table

func _effect(pos: Vector2, color: Color, kind := "burst", size := 1., duration := .34, vector := Vector2.ZERO) -> void:
	combat.effect_requested.emit(pos, color, kind, size, duration, vector)

func _sound(sound_name: String, volume := -7.) -> void:
	combat.sound_requested.emit(sound_name, volume)

func max_hp() -> float:
	return state.mods.life

func drop(p: Vector2, i: int) -> void:
	var item := {"p": p, "i": i}
	# Supervivencia: los orbes de las bajas (XP y vida) caducan; los del mapa no.
	if state.endless and i < 2:item.left = survival.balance.orb_life
	state.items.append(item)

func spawn(i: int, p: Vector2, thief := false) -> void:
	var life = 80 if i == 5 else lives[state.boss_world if i == 4 else state.planet][i]
	if state.endless and i == 4:life = float(life) * survival.boss_life_multiplier(state.boss_cycle)
	if state.endless and i < 4:life = survival.life(life)
	var e := {"cast": 0., "recoil": 0., "walk": randf(), "moving": true, "i": i, "p": p, "h": float(life), "cap": life, "thief": thief, "wait": randf_range(2.4, 6.5), "flash": 0., "charge": 0., "aim": Vector2.ZERO, "seed": randf() * 9., "dir": -1, "dmg": 1., "spd": 1., "hunter": false, "rate": 1.}
	for key in ["bleed", "poison", "ice", "shock", "fire", "weak", "infection", "acid", "mutant", "lock"]:e[key] = 0.
	e.sepsis = false
	e.elite = false
	if i < 4 and not thief:
		state.serial += 1
		if state.serial % 11 == 0:
			e.elite = true
			e.cap *= 1.5
			e.h = e.cap
	if state.endless:
		e.dmg = survival.damage_multiplier()
		if i == 4:
			e.dmg = survival.boss_damage_multiplier(state.boss_cycle)
			e.rate = survival.boss_rate(state.boss_cycle)
		if i < 4 and not thief:
			e.hunter = survival.is_hunter(state.planet, i)
			if not e.hunter:e.spd = survival.speed_multiplier()
	state.mobs.append(e)
	if i < 4:progress_recorded.emit("seen" + str(i), true)
	if i == 4:
		state.boss = e
		e.wait = 1.
		progress_recorded.emit(str(state.boss_world) + "seen4", false)
		state.clocks.escape = survival.boss_time(state.boss_world, state.boss_cycle) if state.endless else 90.
		message_requested.emit(species[state.boss_world][4].to_upper())
		_sound("boom")

# Decorado, marcas, enemigos y objetos iniciales de la partida recién empezada.
func populate() -> void:
	for i in 237:
		var p := Vector2(randf_range(-26, 26), randf_range(-26, 26))
		if p.length() < 3.5 or p.distance_to(state.pos) < 4.:continue
		var idx: int = randi() % props[state.planet].size()
		state.decor.append({"p": p, "id": "a" + props[state.planet][idx], "s": randf_range(2.35, 3.7) if idx < 4 else randf_range(.62, 1.95)})
	if state.planet < 4:
		if not state.endless:
			for i in 3:
				var p := Vector2.RIGHT.rotated(-.35 + i * TAU / 3) * (10 + i * 4)
				state.marks.append({"p": p, "i": i})
				if state.planet == 3:spawn(i, p, true)
			if state.planet == 0:spawn(5, Vector2(-10, -10))
		for i in (survival.balance.target_per_wave if state.endless else 23):
			spawn(i % 4, Vector2.RIGHT.rotated(i * 2.4) * randf_range(6., 20.))
		spawn(0, state.pos + Vector2(3.6, 1.6))
		spawn(1, state.pos + Vector2(-4, -3))
		for i in 42:
			drop(Vector2(randf_range(-25, 25), randf_range(-25, 25)), 2)
		message_requested.emit("Debilita y posee al rival marcado" if state.planet != 2 or state.endless else "El mamut llegará en 90 s")

# Supervivencia: la aparición no se frena al llegar al objetivo, solo cambia de ritmo (core/survival_system.gd).
func flow_spawn(dt: float) -> void:
	state.spawn_acc = minf(state.spawn_acc + survival.spawn_rate() * dt, 30.)
	while state.spawn_acc >= 1.:
		state.spawn_acc -= 1.
		if survival.at_safety_cap():
			state.spawn_acc = 0.
			return
		spawn(pick_species(), survival.spawn_position())
		var born: Dictionary = state.mobs.back()
		if survival.parked() and born.hunter:born.wait = minf(born.wait, .5)

# Especie al azar; los cazadores no pasan de su cuota de la horda.
func pick_species() -> int:
	var i := randi() % 4
	if not survival.is_hunter(state.planet, i):return i
	var count := 0
	for e in state.mobs:
		if e.hunter:count += 1
	if float(count) < survival.balance.hunter_max_share * state.mobs.size():return i
	for k in 4:
		var j := (i + 1 + k) % 4
		if not survival.is_hunter(state.planet, j):return j
	return i

# Avance del mundo en un fotograma: oleadas y jefe, aparición, marcas, tormenta, avisos de zona y objetos.
func update(dt: float) -> void:
	if state.endless:
		var n := 1 + int(state.elapsed / 60)
		if state.wave < n:
			while state.wave < n:
				state.wave += 1
				survival.advance_wave(state.wave)
			message_requested.emit("Oleada " + str(state.wave))
			if state.wave % 5 == 0:
				state.boss_cycle = int(state.wave / 5)
				state.boss_world = survival.boss_world(state.boss_cycle)
				spawn(4, state.pos + Vector2(0, -9))
		if not state.boss.is_empty() and state.clocks.escape <= 0:
			state.mobs.erase(state.boss)
			state.boss = {}
			state.double_next = true
			message_requested.emit("El jefe escapó • Horda reforzada")
	elif state.elapsed >= 90 and state.boss.is_empty() and not state.defeated:
		spawn(4, state.pos + Vector2(0, -9))
	if state.endless:
		for p in survival.update(dt):
			if not survival.at_safety_cap():spawn(pick_species(), p)
		if state.clocks.rest <= 0:flow_spawn(dt)
	elif state.clocks.spawn <= 0 and state.clocks.rest <= 0:
		state.clocks.spawn = .85
		var cap := mini(48, 22 + int(state.elapsed / 5))
		if state.mobs.size() < cap:spawn(randi() % 4, state.pos + Vector2.RIGHT.rotated(randf() * TAU) * 13.)
	for m in state.marks.duplicate():
		if state.planet == 0 or (state.planet == 1 and m.i < 2):
			if combat.rel(m.p).length() < 1.45:
				state.marks.erase(m)
				state.pieces += 1
				_sound("pick")
				_effect(m.p, Palette.GOLD, "burst")
				message_requested.emit("Pieza recuperada")
	if state.planet == 1 and state.clocks.storm <= 0:
		enemies.danger(state.pos, 2.1, 1.35, 1)
		state.clocks.storm = 5.
	for h in state.hazards.duplicate():
		h.left -= dt
		if h.left <= 0:
			state.hazards.erase(h)
			if h.kind == 1:_effect(h.p, Palette.CYAN, "bolt", 1., .37)
			if h.kind == 2:enemies.danger(h.p, h.r * .9, 1.8, 5)
			_effect(h.p, Palette.PINK, "burst", h.r)
			if combat.rel(h.p).length() < h.r:combat.hurt(7)
			for m in state.marks.duplicate():
				if h.kind == 1 and state.planet == 1 and m.i == 2 and combat.rel(h.p).distance_to(combat.rel(m.p)) < 2.7:
					state.marks.erase(m)
					state.pieces += 1
					message_requested.emit("Giroscopio liberado")
	for a in state.items.duplicate():
		if a.has("left"):
			a.left -= dt
			if a.left <= 0.:
				state.items.erase(a)
				continue
		var r := combat.rel(a.p)
		if r.length() < 3.3 + state.perks[5] * 1.6:
			a.p -= r.normalized() * dt * 12.
			if r.length() < .68:
				state.items.erase(a)
				_sound("pick", -14.)
				if a.i == 0:state.xp += survival.balance.orb_xp if state.endless else 3
				if a.i == 1:state.hp = minf(max_hp(), state.hp + 7. * state.mods.pickup)
				if a.i == 2:
					state.fuel += 4
					state.mass += 5
					state.xp += 1
