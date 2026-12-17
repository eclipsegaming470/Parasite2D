---
status: en-revision
depends_on: [mutations]
blocks: [combat]
---

# Posesión a core/

Paso 2c de la migración de [arquitectura por capas](../../../docs/adr/2026-12-16-arquitectura-por-capas.md). Refactor: **el juego se comporta igual**. Reglas en [docs/design/possession.md](../../../docs/design/possession.md) y skill `possession-mechanic`.

## Objetivo
Sacar de `run.gd` la posesión (selección de objetivo, cambio de huésped, expulsión) a un módulo de `core/` sobre `RunState`.

## Alcance
- Desde `run.gd`: `possess`, `dash` y `abandon`. `host_attack` y `closest` son de combate (spec `combat`) y `finish` toca el guardado (spec `save`); `maxhp`, `need` y `target` se quedan.
- Fachada en `run.gd`.

## Criterios de aceptación
- **Given** el juego tras el cambio, **When** se juega un planeta completo, **Then** el comportamiento es idéntico al actual.
- **Given** las 5 pruebas de `apps/game/AGENTS.md`, **When** se ejecutan, **Then** pasan igual que antes (salvo la intermitencia conocida de `attacks_test`).
- **Given** una partida guardada anterior, **When** se carga, **Then** funciona sin migrar nada (se conserva el orden de los índices).
- **Given** los umbrales de posesión de `docs/design/possession.md`, **When** se posee o se expulsa un huésped, **Then** el resultado es el actual (vida, tiempo del cuerpo, mutaciones que interactúan).
- **Given** `android_test` y `mutations_test`, **When** se ejecutan sin cambiarlos, **Then** pasan.

## Fuera de alcance
Cambiar umbrales o balance, nuevas reglas de posesión, tocar el dibujado.
