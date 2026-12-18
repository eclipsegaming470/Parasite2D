---
status: en-revision
depends_on: [survival-boss]
blocks: [survival-challenges]
---

# Supervivencia: puntos, récord y pantalla de muerte

Entrega E5 de [Supervivencia frenética](../../../docs/design/survival.md) (la sección 4 de ese documento es el contrato; esta spec no lo repite entero). Solo cambia el modo Supervivencia (`state.endless`): **Campaña no cambia**.

## Objetivo
Récord por mapa y versión de reglas, aviso discreto de puntos que faltan y pantalla de muerte con tiempo, puntos y reintento de un toque.

## Alcance
- `best` pasa a `best_v<N>` (versión 1); los récords antiguos no se tocan.
- HUD: «te faltan N puntos». Pantalla de muerte: tiempo grande, puntos, diferencia con el récord, botón Reintentar.
- Resultado congelado al morir; las pausas no suman tiempo. Toca `services/save_service.gd`.

## Reglas de diseño
- Reglas puras en `core/survival_system.gd` (sin nodos) y cifras en `data/survival.tres` (`Resource` `SurvivalBalance`); `world_system.gd`, `enemy_system.gd` y `combat_system.gd` solo la consultan. Nada de reglas nuevas en `run.gd` ni `main.gd`.
- Todas las cifras son de prueba y viven en datos.
- No reordenes índices de especies, mutaciones ni claves de guardado.

## Criterios de aceptación
- [ ] El récord no se mezcla entre mapas ni versiones.
- [ ] La pantalla de muerte muestra tiempo, puntos y diferencia con el récord.
- [ ] Reintentar empieza una partida nueva en un toque.
- [ ] Una partida guardada anterior sigue abriéndose.

## Fuera de alcance
Armas (`docs/design/weapons.md`), élites, ranking online, monetización.
