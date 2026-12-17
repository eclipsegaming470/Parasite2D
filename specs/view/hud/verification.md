# Verificación

## Quien implementó (2026-12-16, Claude Code, Godot 4.8, Windows)
- Nuevo `apps/game/view/hud_view.gd` (`RefCounted`): `hud` y `streak_hud`, movidos tal cual desde `main.gd` (de 959 a 885 líneas). Dibuja sobre el lienzo (`cv = main`) y lee `state` y `game`; `main._draw` llama a `hud_view.hud()`. `bar` y `timer` siguen en `main.gd` porque los usan otras partes.
- Importación sin errores. Pasan las 5 pruebas.
- **Capturas** (`screens.gd`, 18 pantallas): base y después generadas seguidas con el mismo ratón, diferencia media 0,05 (ruido entre dos ejecuciones: 0,07). El resaltado de botones depende del cursor real, por eso la base se regenera en el mismo momento.
- **Rendimiento:** banco `--headless` 393 ms (antes ~389; no dibuja). Misma firma de estado.

## Qué debe probar otra persona
Durante una partida: barras de vida, cáscara y nivel, reloj, barra y nombre del jefe, combustible, piezas o pilares, racha y reacciones. En teléfono: legibilidad del HUD y fotogramas.

## Aceptación
_(pendiente: fecha, quién probó, dispositivo)_
