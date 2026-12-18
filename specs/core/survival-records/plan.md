# Plan

1. Clave versionada en `SaveService` (señales hacia la vista, sin romper claves previas).
2. `hud_view` y `modal_view` (derrota). Riesgo: compatibilidad de guardado; probar con un `user://parasite.cfg` anterior.

## Cómo se comprueba
Importación sin errores, las 5 pruebas (`apps/game/AGENTS.md`), una prueba nueva `.ohmygame/survival_records_test.gd` con los criterios medibles, banco de rendimiento (no debe empeorar >20 % con la población normal) y comprobación de que Campaña da la misma firma de estado que antes. Lo que depende de jugar (sensación, equilibrio, teléfono) queda en `verification.md` como pendiente para otra persona.
