class_name MutationSystem
extends RefCounted
# Reglas de mutaciones de la partida: oferta, elección, rechazo, mejoras de órganos, fusiones y puntos de las crías.
# Solo datos y reglas: nada de nodos, dibujado ni audio. Lo que la vista debe mostrar u oír sale por señales.

signal sound_requested(sound_name: String)
signal message_requested(text: String)
signal fusion_unlocked

const Mutations = preload("res://mutations.gd")
const PASS_REWARD := 15

var state: RunState

func _init(run_state: RunState) -> void:
	state = run_state

func max_hp() -> float:
	return state.mods.life

# Abre la oferta de tres mutaciones. El modo pasa a "cards".
func upgrade() -> void:
	state.mode = "cards"
	state.offer = []
	for slot in 3:
		var id: int = Mutations.draw(state.perks, state.offer)
		if id < 0:break
		state.offer.append(id)
	state.bonus_id = Mutations.draw(state.perks, [7, 31]) if 31 in state.offer else -1
	update_previews()
	sound_requested.emit("leap")

func update_previews() -> void:
	state.previews.clear()
	for id in Mutations.CARDS.size():
		var next: Array = state.perks.duplicate()
		next[id] += 1
		if id == 31 and state.bonus_id >= 0:next[state.bonus_id] += 1
		state.previews.append(Mutations.modifiers(next, state.stats))

func decline() -> void:
	if state.mode != "cards":return
	state.mass += PASS_REWARD
	state.mode = "play"
	message_requested.emit("Sin mutación   /   +%d de biomasa" % PASS_REWARD)
	sound_requested.emit("pick")

func refresh_stats() -> void:
	state.mods = Mutations.modifiers(state.perks, state.stats)
	state.hp = minf(state.hp, max_hp())
	if state.host >= 0:
		var fraction: float = state.shell / state.shell_max
		state.shell_max = state.host_base * state.mods.shell
		state.shell = state.shell_max * fraction

func grant(k: int) -> void:
	state.perks[k] += 1
	refresh_stats()
	if state.mode == "cards":update_previews()
	if k == 7:
		state.mass += 60
		state.hp = maxf(1., state.hp - 4.)
	if k == 18:state.shield = true
	if k == 30:state.clocks.copy = 0.
	for index in Mutations.FUSIONS.size():
		var pair: Array = Mutations.FUSIONS[index]
		if index not in state.fusions and state.perks[pair[0]] and state.perks[pair[1]]:
			state.fusions.append(index)
			state.mutation_message = "FUSIÓN   /   " + pair[2]
			fusion_unlocked.emit()
			sound_requested.emit("fusion")

func choose(i: int) -> void:
	if state.mode != "cards" or i < 0 or i >= state.offer.size():return
	var k: int = state.offer[i]
	state.mode = "play"
	state.mutation_message = Mutations.CARDS[k][0]
	grant(k)
	if k == 31:
		var bonus: int = state.bonus_id if state.bonus_id >= 0 else 7
		grant(bonus)
		state.mutation_message = Mutations.CARDS[bonus][0] + "   •   " + state.mutation_message
	state.mutation_time = 3.
	if k != 7 and not (k == 31 and state.bonus_id < 0):state.hp = minf(max_hp(), state.hp + 3.)
	state.mode = "play"

func buy(i: int) -> void:
	var price: int = 30 + state.stats[i] * 15
	if state.stats[i] < 10 and state.mass >= price:
		state.mass -= price
		var previous := max_hp()
		state.stats[i] += 1
		refresh_stats()
		state.hp += max_hp() - previous
		sound_requested.emit("pick")

func swarm_size() -> int:
	return state.perks[27] * 2 + (4 if 4 in state.fusions and state.clocks.clone > 0 else 0)

func brood_point(j: int) -> Vector2:
	return state.pos + Vector2.RIGHT.rotated(state.elapsed * 2.4 + TAU * j / maxi(1, swarm_size())) * (1.55 + .23 * sin(state.elapsed * 5. + j))

func clone_point() -> Vector2:
	return state.pos + Vector2(-1.55 * state.look, -.65)
