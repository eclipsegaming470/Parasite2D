---
status: en-revision
depends_on: [survival-orbs]
blocks: [survival-records]
---

# Supervivencia: jefe periódico escalado

Entrega E4 de [Supervivencia frenética](../../../docs/design/survival.md) (la sección 4 de ese documento es el contrato; esta spec no lo repite entero). Solo cambia el modo Supervivencia (`state.endless`): **Campaña no cambia**.

## Objetivo
Jefe cada 5.ª oleada en el orden elegido, con reloj proporcional a la dificultad, fuerza por ciclo, premio al vencerlo y mejora doble si escapa.

## Alcance
- `boss_world` respeta el mapa elegido y recorre el resto en orden ascendente (cuántos mapas entran: ver pregunta abierta en el plan).
- Tiempo `base + 20 s·(ciclo−1)` con tope 180 s; vida +40 %, daño +15 % y frecuencia +10 % por ciclo.
- Premio (+500, tarjeta gratis, cambio, 15 s de respiro) y, si escapa, la siguiente mejora de turno se aplica dos veces (sustituye a la penalización).

## Reglas de diseño
- Reglas puras en `core/survival_system.gd` (sin nodos) y cifras en `data/survival.tres` (`Resource` `SurvivalBalance`); `world_system.gd`, `enemy_system.gd` y `combat_system.gd` solo la consultan. Nada de reglas nuevas en `run.gd` ni `main.gd`.
- Todas las cifras son de prueba y viven en datos.
- No reordenes índices de especies, mutaciones ni claves de guardado.

## Criterios de aceptación
- [ ] El 1.er jefe es el del mapa elegido; el 2.º y 3.º siguen el orden.
- [ ] El reloj depende del jefe y del ciclo (tope 180 s).
- [ ] Vencerlo da premio y respiro; escapar duplica la siguiente mejora.
- [ ] Campaña conserva sus 90 s.

## Fuera de alcance
Armas (`docs/design/weapons.md`), élites, ranking online, monetización.
