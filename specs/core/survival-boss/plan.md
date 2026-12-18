# Plan

1. `SurvivalBalance`: `base_del_jefe` por jefe, +20 s por ciclo, escalado por ciclo.
2. `SurvivalSystem`: orden de jefes y fuerza por ciclo; `world_system` y `combat_system` lo consultan.
3. Pregunta abierta: 3 o 4 mapas en la rotación. Riesgo: equilibrio (validar jugando).

## Cómo se comprueba
Importación sin errores, las 5 pruebas (`apps/game/AGENTS.md`), una prueba nueva `.ohmygame/survival_boss_test.gd` con los criterios medibles, banco de rendimiento (no debe empeorar >20 % con la población normal) y comprobación de que Campaña da la misma firma de estado que antes. Lo que depende de jugar (sensación, equilibrio, teléfono) queda en `verification.md` como pendiente para otra persona.
