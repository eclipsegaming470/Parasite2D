---
status: decidido
depends_on: [survival-records]
blocks: []
---

# Supervivencia: retos en las tarjetas (opcional)

Entrega E6 de [Supervivencia frenética](../../../docs/design/survival.md) (la sección 4 de ese documento es el contrato; esta spec no lo repite entero). Solo cambia el modo Supervivencia (`state.endless`): **Campaña no cambia**.

## Objetivo
Como máximo una tarjeta de reto por oferta: castigo temporal a cambio de mejora permanente, con puntos +25 % mientras dura.

## Alcance
- Tres retos (Coraza pesada, Frenesí, Hambre voraz); solo uno activo; velocidad nunca por debajo del 80 % de la base.
- Tarjetas que muestran castigo y duración antes de elegir. Solo si E1–E5 están aceptadas.

## Reglas de diseño
- Reglas puras en `core/survival_system.gd` (sin nodos) y cifras en `data/survival.tres` (`Resource` `SurvivalBalance`); `world_system.gd`, `enemy_system.gd` y `combat_system.gd` solo la consultan. Nada de reglas nuevas en `run.gd` ni `main.gd`.
- Todas las cifras son de prueba y viven en datos.
- No reordenes índices de especies, mutaciones ni claves de guardado.

## Criterios de aceptación
- [ ] Máximo un reto por oferta y solo uno activo.
- [ ] El castigo y su duración se ven antes de elegir.
- [ ] Mientras dura, los puntos valen +25 % y la velocidad no baja del 80 %.

## Fuera de alcance
Armas (`docs/design/weapons.md`), élites, ranking online, monetización.
