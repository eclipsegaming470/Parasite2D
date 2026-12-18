# Verificación

## Quien implementó (2026-12-18, Claude Code, Godot 4.8, Windows)
- `core/survival_system.gd`: `record_key()` (`best_v<versión>`), `points_to_record()` y `finish_run()`; `data/survival_balance.gd` guarda `rules_version` (1). `RunState` añade `record_before` y `new_record`.
- Guardado: el récord de Supervivencia pasa de la clave `<planeta>best` a `<planeta>best_v1` (por mapa y versión). **Los récords antiguos no se borran ni se mezclan**: la clave `best` queda intacta y simplemente deja de leerse. El selector de planeta muestra el récord de la versión actual. Cambiar los puntos de forma que no sean comparables = subir `rules_version` en `data/survival.tres`.
- HUD: «RÉCORD n / FALTAN m» discreto bajo el marcador, que pasa a «¡NUEVO RÉCORD!» al superarlo (`view/hud_view.gd`).
- Pantalla de muerte de Supervivencia (`view/modal_view.gd`): tiempo sobrevivido en grande, puntos y bajas, «Faltaron N puntos para el récord» o «¡NUEVO RÉCORD!», y botón REINTENTAR grande de un toque; Campaña conserva su pantalla de siempre. El tiempo y los puntos quedan congelados al morir y las pausas no suman tiempo (`tick` solo corre en juego).
- Prueba nueva `.ohmygame/survival_records_test.gd`: pasa (clave versionada, récord antiguo intacto, nuevo récord, puntos que faltan, resultado congelado, récord separado por mapa y por versión, Campaña sin récord de Supervivencia). Pasan también las 5 pruebas anteriores y las de pacing, pressure, orbs y boss. **Campaña intacta:** misma firma de estado.
- Capturas del HUD con el aviso y de la pantalla de muerte (con y sin récord) revisadas a ojo: legibles.
- Nota de seguridad: `finish()` escribe en `user://parasite.cfg`; esta prueba y las anteriores sobrescriben ese archivo al ejecutarse. Hazlo con una copia del archivo (`%APPDATA%\Godot\app_userdata\PARASITE\parasite.cfg`).

## Qué debe probar otra persona
Morir en Supervivencia: pantalla con el tiempo en grande, puntos y diferencia con el récord, y que REINTENTAR empieza otra partida de un toque; durante la partida el aviso de puntos que faltan; abrir el juego con una partida guardada anterior (el récord antiguo no aparece, pero tampoco se pierde); récord distinto por planeta.

## Aceptación
_(pendiente: fecha, quién probó, dispositivo)_
