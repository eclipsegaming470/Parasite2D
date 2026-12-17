# Verificación

## Quien implementó (2026-12-16, Claude Code, Godot 4.8, Windows)
- `services/save_service.gd` (`SaveService`, `RefCounted`) envuelve el `ConfigFile` de `user://parasite.cfg`: `load_profile`, `flush`, `data`, `set_data`, `increment`, `planet_record`, `set_planet_record`, `option`, `set_option`. **Mismas secciones y claves** (`data` con `<planeta><clave>`, `options`); el formato no cambia.
- `run.gd` crea el servicio; `record`, `save`, el conteo de bajas, las marcas de progreso, el récord al terminar y la opción de impacto lo usan. `profile` sigue siendo un `ConfigFile` (propiedad que apunta al del servicio), de modo que `main.gd` y las pruebas (`g.profile=ConfigFile.new()`) no se tocaron.
- No es autoload: lo posee la partida y se pasa por parámetro, como pide `game-architecture`.
- **Pendiente para `run-composition`:** `main.gd` todavía lee y escribe `profile` directamente (opciones de sonido e impacto, pantalla de archivo, carga inicial); pasará a usar el servicio al quitar la herencia.
- **Archivo de guardado anterior:** se creó un `.cfg` de prueba con claves de la versión anterior (`0best`, `1won`, `2host3`, `0kills1`, `0seen2`, opciones `sound` e `impact`); el servicio lo carga, lee los mismos valores, incrementa, guarda en otro archivo y los valores se conservan. No se tocó el `parasite.cfg` real del jugador.
- Importación sin errores. Pasan: `gait_check`, `mutations_test`, `reactions_test`, `attacks_test`, `android_test`.
- Con la misma semilla, 7300 pasos en infinito y en dos planetas dan el mismo estado que antes; sin cambio de rendimiento (~378 ms en el banco).

## Qué debe probar otra persona
- Abrir el juego con una partida guardada anterior: récords, planetas completados, especies vistas y desbloqueos intactos.
- Ganar un planeta o morir en infinito y reabrir: el progreso se conserva.
- Cambiar el sonido y la intensidad de impacto y reabrir.
- APK en teléfono (primer arranque y arranque con datos antiguos).

## Aceptación
_(pendiente: fecha, quién probó, dispositivo)_
