# Plan

1. Ampliar `SurvivalBalance` con ángulos, tiempos y tamaños.
2. `SurvivalSystem`: punto de aparición (rumbo, anillo), objetivo del interceptor, temporizadores de ráfaga y cerco.
3. Avisos por señal hacia la vista (flechas y marcadores en el borde; sonido).
4. Riesgo: nunca aparecer en pantalla y cerco sin hueco; cubrirlo con la prueba.

## Cómo se comprueba
Importación sin errores, las 5 pruebas (`apps/game/AGENTS.md`), una prueba nueva `.ohmygame/survival_pressure_test.gd` con los criterios medibles, banco de rendimiento (no debe empeorar >20 % con la población normal) y comprobación de que Campaña da la misma firma de estado que antes. Lo que depende de jugar (sensación, equilibrio, teléfono) queda en `verification.md` como pendiente para otra persona.
