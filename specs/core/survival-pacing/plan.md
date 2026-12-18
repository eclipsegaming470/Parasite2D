# Plan

1. `SurvivalBalance` y su `.tres` con todas las cifras de la sección 5.
2. `SurvivalSystem`: turnos, vida/daño/velocidad al nacer, objetivo y tasa de flujo.
3. `world_system.spawn/update/populate` y `enemy_system.step` consultan el sistema solo si `state.endless`.
4. `hunter` en `SpeciesDef` y en los `.tres` de la especie 0 (sin reordenar índices).
5. Riesgo: más enemigos que hoy; medir el banco con 20→500 y el dibujado en ventana real.

## Cómo se comprueba
Importación sin errores, las 5 pruebas (`apps/game/AGENTS.md`), una prueba nueva `.ohmygame/survival_pacing_test.gd` con los criterios medibles, banco de rendimiento (no debe empeorar >20 % con la población normal) y comprobación de que Campaña da la misma firma de estado que antes. Lo que depende de jugar (sensación, equilibrio, teléfono) queda en `verification.md` como pendiente para otra persona.
