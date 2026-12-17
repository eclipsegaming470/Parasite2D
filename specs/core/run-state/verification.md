# Verificación

## Quien implementó (2026-12-16, Claude Code, Godot 4.8, Windows)
- `core/run_state.gd` (`RunState`, `RefCounted`) con 65 variables de estado de juego tipadas. Se instancia en `--headless` sin escena ni nodos.
- `run.gd` expone las mismas variables por accesores que leen y escriben en `state` (fachada); `main.gd` y las 5 pruebas no se tocaron.
- En `run.gd`, las funciones usan `state.x` directamente (no la fachada) para no pagar el coste de los accesores en los bucles calientes.
- Se quedan en `run.gd` por ser de vista o servicio: `notice`, `profile`, `sound`, `stick`, `anchor`, `tip`, `shake`.
- `godot --headless --import` sin errores.
- Pasan: `gait_check`, `mutations_test`, `reactions_test`, `attacks_test`, `android_test`.

## Rendimiento (PC, `--headless`, 1200 pasos de `_process` con 25 enemigos, mejor de 5)
| Versión | ms |
|---|---|
| Antes de la spec | ~353 |
| Fachada en todo `run.gd` | ~562 (+59 %) |
| Fachada solo para `main.gd` y pruebas, `state.x` en `run.gd` (entregada) | ~405–420 (+15–19 %) |

El coste restante viene de los accesores que usa `main.gd` y del doble acceso `state.x`. No incluye el dibujado (no corre en `--headless`). Se elimina al quitar la fachada en la spec `run-composition`.

## Qué debe probar otra persona
- Partida corta en cada planeta y en modo infinito: se juega y se ve igual que en `main`.
- Cargar una partida guardada anterior.
- APK en teléfono: fotogramas durante una oleada grande, comparado con la versión anterior. Si se nota peor, avisar antes de seguir con `mutations`.

## Aceptación
_(pendiente: fecha, quién probó, dispositivo)_
