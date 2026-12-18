# Plan

1. Duración y botín en `SurvivalBalance`.
2. `world_system.drop` y la actualización de orbes con caducidad; `combat_system` suelta el botín.
3. Parpadeo en la vista. Riesgo bajo.

## Cómo se comprueba
Importación sin errores, las 5 pruebas (`apps/game/AGENTS.md`), una prueba nueva `.ohmygame/survival_orbs_test.gd` con los criterios medibles, banco de rendimiento (no debe empeorar >20 % con la población normal) y comprobación de que Campaña da la misma firma de estado que antes. Lo que depende de jugar (sensación, equilibrio, teléfono) queda en `verification.md` como pendiente para otra persona.
