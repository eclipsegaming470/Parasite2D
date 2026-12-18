---
status: en-revision
depends_on: []
blocks: [survival-pressure]
---

# Supervivencia: horda, dificultad y velocidad

Entrega E1 de [Supervivencia frenética](../../../docs/design/survival.md) (la sección 4 de ese documento es el contrato; esta spec no lo repite entero). Solo cambia el modo Supervivencia (`state.endless`): **Campaña no cambia**.

## Objetivo
Calendario de mejoras por turnos, población incremental por flujo con techo de seguridad y cazadores que superan al parásito pasado el minuto 6,5.

## Alcance
- `data/survival_balance.gd` + `data/survival.tres`; `core/survival_system.gd`.
- `SpeciesDef.hunter` (por defecto la especie 0 de cada planeta).
- Vida, daño y velocidad con valores fijados al nacer; objetivo `T(n)=20·n`, flujo ×2 / ×0,35, techo `S=500`.
- Sustituye la fórmula `+12 % por oleada + penalización` solo en Supervivencia.

## Reglas de diseño
- Reglas puras en `core/survival_system.gd` (sin nodos) y cifras en `data/survival.tres` (`Resource` `SurvivalBalance`); `world_system.gd`, `enemy_system.gd` y `combat_system.gd` solo la consultan. Nada de reglas nuevas en `run.gd` ni `main.gd`.
- Todas las cifras son de prueba y viven en datos.
- No reordenes índices de especies, mutaciones ni claves de guardado.

## Criterios de aceptación
- [ ] Minuto 1 con ~20 enemigos; objetivos 40, 60, 80 y 100 (50 con jefe) en las oleadas 2 a 5.
- [ ] Sin matar, la cantidad sube hasta el techo; matando, se mantiene cerca del objetivo.
- [ ] El HUD solo muestra `OLEADA N`.
- [ ] Antes del minuto 6,5 un cazador no supera la velocidad base del parásito; después sí.
- [ ] El daño de contacto y de proyectiles sube con los turnos de daño; Campaña no cambia.

## Fuera de alcance
Armas (`docs/design/weapons.md`), élites, ranking online, monetización.
