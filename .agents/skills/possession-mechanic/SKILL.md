---
name: possession-mechanic
description: Reglas de la posesión de PARASITE - umbrales, selección de objetivo, cambio de huésped y expulsión. Úsalo al tocar posesión, huéspedes o selección de objetivo.
---

# possession-mechanic

Reglas y valores actuales: [docs/design/possession.md](../../../docs/design/possession.md). Código: `core/possession_system.gd` (`possess`, `dash`, `abandon`), `core/enemy_system.gd` (`step`), `core/combat_system.gd` (`hurt`) y `tick()` en `apps/game/run.gd`.

- El objetivo válido se resalta antes del salto; la elección pesa distancia y dirección.
- La salud del huésped es independiente de la del parásito; la partida acaba cuando muere el parásito.
- Los umbrales son parámetros de balance: cambiarlos exige probarlos jugando.
- Comprueba objetivos que mueren durante el salto y la interacción con mutaciones que modifican posesión.
