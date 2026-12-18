---
status: en-revision
depends_on: [survival-pressure]
blocks: [survival-boss]
---

# Supervivencia: orbes que caducan y botín del respiro

Entrega E3 de [Supervivencia frenética](../../../docs/design/survival.md) (la sección 4 de ese documento es el contrato; esta spec no lo repite entero). Solo cambia el modo Supervivencia (`state.endless`): **Campaña no cambia**.

## Objetivo
Los orbes de XP y vida duran 20 s (parpadeo en los últimos 5) y el jefe vencido suelta botín extra para el respiro.

## Alcance
- `left` en los orbes sueltos por bajas (no en los iniciales del mapa), parpadeo en `field_view.gd`.
- Botín extra al vencer al jefe (cantidad en datos).

## Reglas de diseño
- Reglas puras en `core/survival_system.gd` (sin nodos) y cifras en `data/survival.tres` (`Resource` `SurvivalBalance`); `world_system.gd`, `enemy_system.gd` y `combat_system.gd` solo la consultan. Nada de reglas nuevas en `run.gd` ni `main.gd`.
- Todas las cifras son de prueba y viven en datos.
- No reordenes índices de especies, mutaciones ni claves de guardado.

## Criterios de aceptación
- [ ] El orbe desaparece a los 20 s y parpadea al final.
- [ ] Tras vencer al jefe hay botín y no aparecen enemigos durante 15 s.
- [ ] Los orbes del mapa (biomasa, combustible) no caducan.

## Fuera de alcance
Armas (`docs/design/weapons.md`), élites, ranking online, monetización.
