# Plan

1. Retos como recursos de `data/`; `MutationSystem` los ofrece y aplica; `modal_view` los muestra.
2. Riesgo: interacción con mutaciones y órganos; validar con las pruebas de mutaciones.

## Cómo se comprueba
Importación sin errores, las 5 pruebas (`apps/game/AGENTS.md`), una prueba nueva `.ohmygame/survival_challenges_test.gd` con los criterios medibles, banco de rendimiento (no debe empeorar >20 % con la población normal) y comprobación de que Campaña da la misma firma de estado que antes. Lo que depende de jugar (sensación, equilibrio, teléfono) queda en `verification.md` como pendiente para otra persona.
