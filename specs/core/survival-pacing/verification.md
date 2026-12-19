# Verificación

## Quien implementó (2026-12-18, Claude Code, Godot 4.8, Windows)
- Nuevo `core/survival_system.gd` (`SurvivalSystem`): turnos del ciclo de 5 oleadas (resistencia, cantidad, velocidad, daño; ×1,5 desde el minuto 20), vida/daño/velocidad que cada enemigo conserva desde que nace, objetivo `20·n` (×1,25 por turno de cantidad, mitad con jefe), flujo de aparición (×2 bajo el objetivo, ×0,35 sobre él), techo `S` y velocidad de los cazadores por curva de minutos.
- Cifras en `data/survival_balance.gd` (`SurvivalBalance`) y `data/survival.tres`; `SpeciesDef.hunter` (la especie 0 de cada planeta); `Catalog.survival()` y `Catalog.hunters()`.
- `world_system.gd` y `enemy_system.gd` consultan el sistema solo con `state.endless`; `run.gd` solo lo monta. `RunState` añade `turns` y `spawn_acc`.
- Prueba nueva `.ohmygame/survival_pacing_test.gd`: pasa (arranque con 20+2, objetivos 20–100 y mitad con jefe, turnos, vida y daño fijados al nacer, curva del cazador antes/después del minuto 6,5, la horda supera el objetivo sin matar y no pasa del techo, cazadores ≤25 %, Campaña sin cazadores ni multiplicadores).
- Importación sin errores; pasan las 5 pruebas anteriores.
- **Campaña intacta:** misma firma de estado (oleada, enemigos, bajas, suma de posiciones y vida) tras 3000 pasos en los planetas 0, 1 y 2, comparada con el commit anterior.

## Rendimiento
Supervivencia ahora tiene más enemigos a propósito (decisión del diseño): a los 5 min de juego sin matar hay 187 enemigos frente a 50 antes; el coste de reglas en `--headless` pasa de ~1,0 a ~1,7 ms por paso. A 500 enemigos será mayor. **Hay que medir en teléfono** y, si baja de 30 FPS sostenidos, bajar `safety_cap` en `data/survival.tres`.

## Notas de criterio
- El criterio «objetivos 40, 60, 80 y 100» se lee como el objetivo base; desde la oleada 3 se aplica además ×1,25 por turno de cantidad (75, 100, 125…), como describe la sección E1.
- La penalización por jefe que escapa sigue siendo una mejora extra de resistencia hasta la entrega `survival-boss`, que la sustituye.

## Qué debe probar otra persona
Una partida de Supervivencia: arranque más tranquilo (20 enemigos), horda que sube cada minuto, enemigos rápidos que a partir del minuto ~6,5 alcanzan al parásito, y que Campaña se siente igual. En teléfono: fotogramas con la horda grande.

## Aceptación
_(pendiente: fecha, quién probó, dispositivo)_

## Ajuste tras la primera prueba jugando (2026-12-18)
- **Tirones al minuto 3:** con el techo en 500, a los 3 min había ~205 enemigos y el fotograma de dibujado pasaba de 18 ms a 33 ms en el PC (a los 4 min, 313 enemigos y 48 ms). El coste va sobre todo en dibujar criaturas (~0,1 ms cada una), no en las reglas (3 ms). Se baja `safety_cap` de 500 a **100** en `data/survival.tres` (fotograma ~20 ms a los 3 y 4 min), como prevé el diseño; sigue siendo un parámetro de prueba que hay que medir en teléfono.
- **Subida de nivel demasiado rápida:** con tantas bajas se subía casi cada pocos segundos. Se añade `xp_need_multiplier = 2.5` (solo Supervivencia) a `data/survival.tres`: cada nivel pide 2,5 veces el XP de Campaña. Valor de prueba: ajustar con el equipo.
- Siguiente paso posible: abaratar el dibujado de criaturas si el techo de 100 sigue siendo poco para el efecto «abrumador».

## Segundo ajuste (2026-12-18)
Con el techo en 100 el juego seguía yendo a tirones en el PC de una persona del equipo hacia el minuto 2:30. Medido con un bot: sin fugas de memoria (estable) y ~20 ms por fotograma con 100 enemigos, así que el techo se baja a **60** y el XP de cada orbe en Supervivencia pasa de 3 a **1** (`orb_xp`). Además, las compilaciones de depuración muestran en la esquina inferior derecha «FPS · ENEMIGOS · DIBUJOS» para medir jugando. Valores de prueba: con esas cifras reales (FPS en el PC y en el teléfono) se decide cuánto subir el techo o si abaratar el dibujado de criaturas.

## Tercer ajuste: curva de niveles (2026-12-18)
Quedándose quieto, la aparición cercana (anti-aparcamiento) y el ataque automático forman una cinta de bajas y los niveles seguían subiendo casi sin parar (una tarjeta tras otra). El XP de cada nivel pasa a ser **exponencial en Supervivencia**: `10 · 1,3^(nivel−1)` (10, 13, 17, 22, 29, 37, 48, 62, 81, 105… 303 en el nivel 14), con `xp_need_base` y `xp_need_growth` en `data/survival.tres` (sustituye al multiplicador 2,5). Con un bot que mata ~5 enemigos por segundo, el nivel 14 llega a los 5 min y el ritmo se frena solo. Cifras de prueba: ajustar con partidas reales.
