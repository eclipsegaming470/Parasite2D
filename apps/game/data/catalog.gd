extends RefCounted
# Único punto de carga de los recursos de contenido. Conserva el orden de los índices
# (los archivos se numeran 00, 01, ...): guardados y arte dependen de él, no lo reordenes.
# Las funciones *_names/lives/... devuelven la misma forma que tenían los literales de run.gd y mutations.gd.

const DIR := "res://data/"

static var _planets: Array = []
static var _mutations: Array = []
static var _rarities: Array = []

static func planets() -> Array:
	if _planets.is_empty():_planets = _load_all("planets")
	return _planets

static func mutations() -> Array:
	if _mutations.is_empty():_mutations = _load_all("mutations")
	return _mutations

static func rarities() -> Array:
	if _rarities.is_empty():_rarities = _load_all("rarities")
	return _rarities

static func _load_all(folder: String) -> Array:
	var out := []
	while true:
		var path := "%s%s/%02d.tres" % [DIR, folder, out.size()]
		if not ResourceLoader.exists(path):break
		out.append(load(path))
	return out

# Solo los planetas con especies: el último (vista previa) no tiene filas.
static func _with_species() -> Array:
	return planets().filter(func(p): return not p.species.is_empty())

static func planet_names() -> Array:
	return planets().map(func(p): return p.display_name)

static func species_names() -> Array:
	return _with_species().map(func(p): return p.species.map(func(s): return s.display_name))

static func lives() -> Array:
	return _with_species().map(func(p): return p.species.map(func(s): return s.life))

static func missions() -> Array:
	return planets().map(func(p): return p.mission)

static func goals() -> Array:
	return planets().map(func(p): return p.goal)

static func props() -> Array:
	return planets().map(func(p): return Array(p.props))

# [nombre, beneficio, [estadística, cambio por rango], rareza, tope de rangos]
static func mutation_cards() -> Array:
	return mutations().map(func(m): return [m.display_name, m.benefit, [m.cost_stat, m.cost_per_rank], m.rarity, m.rank_cap])

static func rarity_names() -> Array:
	return rarities().map(func(r): return r.display_name)

static func rarity_tints() -> Array:
	return rarities().map(func(r): return r.tint)

static func rarity_weights() -> Array:
	return rarities().map(func(r): return r.weight)

static func hunters() -> Array:
	return _with_species().map(func(p): return p.species.map(func(s): return s.hunter))

static func survival() -> SurvivalBalance:
	return load(DIR + "survival.tres")

# Segundos base de cada jefe por planeta (0 = por defecto).
static func boss_seconds() -> Array:
	return _with_species().map(func(p): return p.species[4].boss_seconds)
