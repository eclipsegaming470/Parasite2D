# Verificación

## Quien implementó (2026-12-16, Claude Code, Godot 4.8, Windows)
- Nuevo `apps/game/view/menu_view.gd` (`RefCounted`): `space` (fondo), `home`, `header`, `selection`, `archive` y `help`, movidos tal cual desde `main.gd` (pasa de 1072 a 959 líneas). Recibe el lienzo (`cv = main`) y lee `state` y `game`; las primitivas (`txt`, `panel`, `btn`, `sprite`...) y `draw_*` se llaman como `cv.<nombre>`. `main._draw` delega en `menu_view`.
- Importación sin errores. Pasan las 5 pruebas (`gait_check`, `mutations_test`, `reactions_test`, `attacks_test`, `android_test`).
- **Capturas** (`screens.gd`, 18 pantallas: menús, 4 planetas, modales, tarjetas, táctil): diferencia media de píxeles antes vs. después = 0,06, igual que el ruido entre dos ejecuciones del mismo código (0,07). Las diferencias mayores que aparecieron al principio venían del cursor real del ratón sobre las tarjetas (resaltado de `hover`), no del código: se comprobó regenerando la base con el código anterior.
- **Rendimiento:** banco `--headless` 403 ms (antes ~389; el dibujado no corre ahí, diferencia dentro del ruido). Misma firma de estado.

## Qué debe probar otra persona
Inicio, selección de planeta (campaña e infinito), archivo y ayuda: botones, resaltado al pasar, páginas del archivo, texto y fondo animado. En teléfono: toques y fotogramas en estos menús.

## Aceptación
_(pendiente: fecha, quién probó, dispositivo)_
