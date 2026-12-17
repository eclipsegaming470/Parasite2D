# Verificación

## Quien implementó (2026-12-16, Claude Code, Godot 4.8, Windows)
- Nuevo `apps/game/view/modal_view.gd` (`RefCounted`): `modal`, `mutation_cards`, `mutation_art`, `metrics_view`, `metric`, `price_text`, `fusion_book` y `reaction_book`, movidos desde `main.gd` (de 885 a 719 líneas). `main._draw` llama a `modal_view.modal()`. Las vistas de arte (`AttackArt.preview`) reciben el lienzo (`cv`).
- `mutations_test` llama ahora a `g.modal_view.price_text`; sus asertos no cambian.
- Importación sin errores. Pasan las 5 pruebas.
- **Capturas** (`screens.gd`, 18 pantallas, incluidas pausa, victoria, derrota, tienda, recetas, métricas, reacciones y tarjetas): base y después generadas seguidas con el mismo ratón, diferencia media 0,056 (ruido 0,07).
- **Rendimiento:** banco `--headless` 392 ms (antes ~389; no dibuja). Misma firma de estado.
- Fallos encontrados y corregidos en el camino: el prefijado generó `cv.cv` al pasar `self` a `AttackArt.preview`, y una prueba llamaba a `price_text` en `main`.

## Qué debe probar otra persona
Subir de nivel y elegir mutación (tarjetas, vista previa animada, fusiones, rechazar, repetir sorteo), pausa, tienda de órganos, recetas, métricas, reacciones, victoria y derrota. En teléfono: toques en tarjetas y botones, y fotogramas con la vista previa.

## Aceptación
_(pendiente: fecha, quién probó, dispositivo)_
