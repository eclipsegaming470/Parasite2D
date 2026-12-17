---
status: en-revision
depends_on: [run-state]
blocks: [possession]
---

# Mutaciones a core/

Paso 2b de la migración de [arquitectura por capas](../../../docs/adr/2026-12-16-arquitectura-por-capas.md). Refactor: **el juego se comporta igual**. Plan sujeto a ajuste al llegar aquí, según cómo quede `RunState`.

## Objetivo
Sacar de `run.gd` la lógica de mutaciones a un módulo de `core/` que recibe `RunState` y los datos de `data/`, sin nodos.

## Alcance
- Desde `run.gd`: `upgrade`, `update_previews`, `decline`, `refresh_stats`, `grant`, `choose`, `buy`, `process_mutations`, `swarm_size`, `brood_point`, `clone_point`.
- `mutations.gd` (modificadores, coste, sorteo, fusiones) pasa a `core/` sin cambiar sus firmas públicas.
- `run.gd` conserva la fachada: `g.grant()`, `g.cards`, `g.perks` siguen funcionando.

## Criterios de aceptación
- **Given** el juego tras el cambio, **When** se juega un planeta completo, **Then** el comportamiento es idéntico al actual.
- **Given** las 5 pruebas de `apps/game/AGENTS.md`, **When** se ejecutan, **Then** pasan igual que antes (salvo la intermitencia conocida de `attacks_test`).
- **Given** una partida guardada anterior, **When** se carga, **Then** funciona sin migrar nada (se conserva el orden de los índices).
- **Given** `mutations_test` y `reactions_test`, **When** se ejecutan sin cambiarlos, **Then** pasan.
- **Given** el módulo, **When** se instancia en `--headless` con un `RunState`, **Then** no usa nodos, `_draw`, audio ni `Input`.

## Fuera de alcance
Cambiar balance, añadir mutaciones, convertir cada mutación en Strategy (spec posterior si se necesita), tocar `main.gd` salvo lo imprescindible.
