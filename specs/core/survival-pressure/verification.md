# Verificación

## Quien implementó (2026-12-18, Claude Code, Godot 4.8, Windows)
- `core/survival_system.gd` añade: seguimiento de línea recta y de quietud, `spawn_position` (adelantada y anillo cercano), `intercept_direction` (cazadores), `update` (avisos, ráfagas y cerco), con sus cifras en `data/survival_balance.gd` / `data/survival.tres`. `RunState` añade `straight_time`, `park_time`, `burst_clock`, `ring_wave` y `alerts`.
- `world_system.gd` genera los grupos cuando se agota el aviso y usa `spawn_position`; `enemy_system.gd` hace que los cazadores corran hacia la posición futura del parásito; `run.gd` solo conecta el sonido; `view/hud_view.gd` dibuja las flechas del borde.
- Prueba nueva `.ohmygame/survival_pressure_test.gd`: pasa (adelantada ~69 %, interceptor, anillo 7–9 u al estar quieto 4 s, ráfaga de 5+n con aviso, cerco de 12+n a 9,5 u con hueco ≥70°, una vez por oleada y nunca con jefe, sin avisos en el respiro y Campaña sin avisos). Pasan también las 5 pruebas anteriores y la de `survival-pacing`.
- **Campaña intacta:** misma firma de estado que el commit anterior (3000 pasos en 3 planetas).
- Captura con avisos activos: flechas rosas en el borde, legibles; el tamaño se puede subir si en teléfono se pierden.

## Decisiones de criterio
- «Ninguna aparición cae dentro de la pantalla visible»: la pantalla muestra ~13 unidades a cada lado, así que se cumple en el flujo normal, adelantada y ráfagas (13–14,5 u). **No** puede cumplirse en el anillo anti-aparcamiento (7–9 u) ni en el cerco (9,5 u), que aparecen cerca por diseño; el cerco va avisado 1,5 s antes y el anillo solo castiga estar quieto.
- «Los cazadores no esperan» en el anillo: nacen con `wait ≤ 0,5 s`, así que empiezan a atacar casi al aparecer.
- Los grupos de ráfaga y cerco respetan el techo de seguridad y el respiro tras el jefe.

## Rendimiento
Supervivencia a los 5 min sin matar: 252 enemigos (antes de esta entrega 187), ~2,3 ms por paso de reglas en `--headless`. Medir en teléfono; el techo se baja en `data/survival.tres`.

## Qué debe probar otra persona
Correr recto y ver que salen enemigos por delante; que un cazador te corta el paso; que quedarse quieto 4 s trae enemigos cerca; que cada ráfaga y cada cerco avisan con flechas y sonido antes y el cerco deja un hueco por donde escapar.

## Aceptación
_(pendiente: fecha, quién probó, dispositivo)_
