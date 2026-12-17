class_name SaveService
extends RefCounted
# Progreso del jugador en user://parasite.cfg. El formato no cambia: sección "data" con claves por planeta
# (<planeta><clave>, p. ej. "0best", "1host2") y sección "options". Aísla el acceso al archivo del resto del juego.

const PATH := "user://parasite.cfg"

var config := ConfigFile.new()

func load_profile(path := PATH) -> Error:
	return config.load(path)

func flush(path := PATH) -> Error:
	return config.save(path)

func data(key: String, default: Variant = 0) -> Variant:
	return config.get_value("data", key, default)

func set_data(key: String, value: Variant) -> void:
	config.set_value("data", key, value)

func increment(key: String) -> void:
	set_data(key, data(key) + 1)

# Dato por planeta: la clave se antepone con el índice del planeta.
func planet_record(planet: int, key: String) -> Variant:
	return data(str(planet) + key)

func set_planet_record(planet: int, key: String, value: Variant) -> void:
	set_data(str(planet) + key, value)

func option(option_name: String, default: Variant) -> Variant:
	return config.get_value("options", option_name, default)

func set_option(option_name: String, value: Variant) -> void:
	config.set_value("options", option_name, value)
