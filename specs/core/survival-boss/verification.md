# Verificación

## Quien implementó (2026-12-18, Claude Code, Godot 4.8, Windows)
- `core/survival_system.gd`: `boss_world(ciclo)` (el elegido y luego los demás en orden ascendente, con vuelta a empezar), `boss_time` (base del jefe + 20 s por ciclo, tope 180 s), fuerza por ciclo (vida +40 %, daño +15 %, frecuencia de ataque +10 %) y la mejora doble tras un escape (`state.double_next`, que solo se gasta en una oleada con mejora).
- La rotación usa **todos los planetas con especies** del catálogo (hoy 4): al crear un mapa nuevo con su jefe, entra solo.
- El tiempo base propio de cada jefe está en su `SpeciesDef.boss_seconds` (0 = 120 s por defecto; 150 s para el Mamut de basalto y el Pangolín de escoria, los de más vida). Cifras de escalado en `data/survival.tres`.
- `world_system.gd`: el jefe sale al empezar cada 5.ª oleada, con su ciclo, vida, daño y reloj; **ya no se borra la mitad de la horda al aparecer** (solo deja de reponerse porque el objetivo baja a la mitad); si escapa, la siguiente mejora vale doble (sustituye a la penalización, que se elimina). `enemy_system.gd`: el jefe ataca más a menudo según su ciclo.
- Prueba nueva `.ohmygame/survival_boss_test.gd`: pasa (orden con 4 mapas eligiendo 0, 1 y 3, tiempos y tope, fuerza por ciclo, primer jefe del mapa elegido al empezar la oleada 5 sin borrar la horda, segundo jefe de otro mapa con 1,4× de vida y 140 s, escape sin premio y mejora doble, premio al vencerlo y Campaña con sus 90 s).
- Importación sin errores; pasan las 5 pruebas anteriores y las de pacing, pressure y orbs. **Campaña intacta:** misma firma de estado.

## Pendiente de validar jugando (regla del diseño)
El tiempo mediano de victoria del primer jefe debe rondar el 55–65 % del reloj y como máximo 20–30 % de los jugadores deben verlo escapar; si no, sumar 15 s a `boss_seconds`/`boss_time_default` en los datos. Hay que medirlo en partidas reales.

## Qué debe probar otra persona
Una partida de Supervivencia hasta el minuto 4: aparece el jefe del mapa elegido, con reloj de 120–150 s en el HUD; vencerlo (premio, tarjeta, respiro) y dejarlo escapar (mensaje y horda más fuerte en la siguiente mejora); en el minuto 9, jefe de otro mapa con más vida.

## Aceptación
_(pendiente: fecha, quién probó, dispositivo)_
