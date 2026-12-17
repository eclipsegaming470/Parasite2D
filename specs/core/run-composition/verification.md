# Verificación

## Quien implementó (2026-12-16, Claude Code, Godot 4.8, Windows)
- `main.gd` pasa de `extends "res://run.gd"` a `extends Node2D`. Tiene `game = Run.new()` y `state = game.state`; lee `state` para dibujar y llama a `game.<función>` para actuar. `run.gd` pasa a `RefCounted`.
- Se quita la fachada de variables de `run.gd` (65 accesores). `run.gd` queda en ~275 líneas: monta los módulos de `core/` por señales y fija el orden del fotograma (`tick`, `start`, `finish`, `effect`, `say`, `show_volley`). Conserva `profile` (apunta al `SaveService`), `sound` y las funciones públicas como API de la partida.
- `RunState` incorpora `shake`, `stick`, `anchor`, `tip` y `notice` (estado de entrada y de aviso sin acceso al sistema). `tick` ya no lee `Input`: `main.gd` calcula el movimiento (`input_move()`) y lo deja en `state.move` antes de cada paso. `project` y `screen` (proyección 2,5D) pasan a `main.gd`.
- `attack_art.gd` lee `g.state.perks` y `g.state.stats` (única referencia suya a variables de la partida).
- Las 5 pruebas se actualizan a `g.state.<variable>` y `g.game.<función>`; `gait_check` pone `state.move = g.input_move()` antes de `tick` para comprobar el stick táctil, como hace `main.gd`. Los asertos no cambian.
- Se comprobó que todo `game.<x>` de `main.gd` y de las pruebas existe en `run.gd`, y todo `state.<x>` existe en `RunState`.
- Importación sin errores. Pasan: `gait_check`, `mutations_test`, `reactions_test`, `attacks_test`, `android_test`.
- **Comparación antes/después:** con la misma semilla, 7300 pasos en infinito y en dos planetas y 1200 pasos del banco dan la misma firma de estado que antes (enemigos, jefe, objetos, marcas, bajas, nivel).
- **Capturas:** las 24 capturas de las pruebas difieren byte a byte entre dos ejecuciones del mismo código (animación sin semilla), así que no se pueden comparar por bytes. Diferencia media de píxeles antes vs. después: 0,63 (peor 13,7, `touch.png`); ruido de dos ejecuciones del mismo código: 0,51 (peor 10,9, `touch.png`). Misma magnitud. Se revisaron a ojo `touch.png` (HUD, stick, botones) y `choices.png` (tarjetas de mutación): correctas.

## Rendimiento (PC, `--headless`, 1200 pasos, mejor de 5)
Antes ~380 ms; después ~389 ms (sin cambio apreciable). El dibujado no corre en `--headless`: los fotogramas con dibujado se miden en el teléfono.

## Qué debe probar otra persona
- **Todas las pantallas:** inicio, selección de planeta, archivo, ayuda, pausa, tienda de órganos, recetas, métricas, reacciones, mejoras, victoria y derrota. Las pruebas automáticas solo capturan algunas.
- **Controles:** teclado, ratón y táctil (stick, Poseer, esquiva, pausa, botón atrás de Android).
- **Opciones:** sonido e intensidad de impacto; reabrir y comprobar que se conservan.
- Una partida por planeta y una infinita; abrir con una partida guardada anterior.
- APK en teléfono: fotogramas durante el dibujado de una oleada grande (es lo único no cubierto aquí).

## Aceptación
_(pendiente: fecha, quién probó, dispositivo)_
