# Verificación

## Quien implementó (2026-12-16, Claude Code, Godot 4.8, Windows)
- `core/world_system.gd` (`WorldSystem`): `spawn`, `drop`, `populate` (decorado, marcas, enemigos y objetos iniciales) y `update(dt)` (oleadas y jefe en infinito, jefe a los 90 s, aparición con tope, marcas, tormenta, avisos de zona y recogida de objetos). Recibe `RunState`, `CombatSystem`, `EnemySystem` y las tablas de vidas, especies y decorado de `data/`. Sin nodos, dibujado ni audio.
- Mensajes y marcas de progreso (`seen<i>`, `<mundo>seen4`) salen por señales; `run.gd` las conecta a `say`, `save` y `profile`.
- `core/torus.gd` define el tamaño del toro (52) y `Torus.offset`. Las funciones de geometría de los caminos calientes (`rel`, `offset_between` en `run.gd` y `CombatSystem`) usan la misma fórmula en línea con `Torus.SIZE`: llamar a `Torus.offset` costaba +13 % en el banco. `PossessionSystem` sí lo llama.
- `run.gd` conserva `spawn` y `drop` como fachada; `start()` y `tick()` llaman a `world_core.populate()` y `world_core.update(dt)`. `main.gd` y las pruebas no se tocaron.
- Se quedan en `run.gd`: la parte de `tick` que lee `Input` y mueve al jugador, la expulsión por desgaste del huésped, `ready_ship`, `project` y `screen`.
- Importación sin errores. Pasan: `gait_check`, `mutations_test`, `reactions_test`, `attacks_test`, `android_test`.
- **Comparación antes/después:** con la misma semilla, 7300 pasos (más de 2 minutos de juego) en infinito del planeta 0, planeta 2 (con jefe) y planeta 1, y 1200 pasos del banco: oleada, enemigos, jefe, objetos, marcas, piezas, bajas, nivel y firma de posiciones y vida **idénticos** a los de la versión anterior.
- El módulo corre en `--headless` sin escena.

## Rendimiento (PC, `--headless`, 1200 pasos, mejor de 5)
Antes ~380 ms; después ~380 ms (sin cambio).

## Qué debe probar otra persona
- Una partida por planeta: aparición de enemigos al empezar, decorado, objetos y mensaje inicial.
- Planeta 0: Núcleo; planeta 1: tormenta y giroscopio; planeta 2: mamut a los 90 s y pilares; planeta 3: ladrones de piezas.
- Modo infinito: oleadas, jefe cada 5 oleadas y su huida.
- Recoger objetos (vida, biomasa, combustible) y mejoras de nivel.
- APK en teléfono: fotogramas con muchos enemigos.

## Aceptación
_(pendiente: fecha, quién probó, dispositivo)_
