---
status: en-revision
depends_on: [game-data-resources]
blocks: []
---

# Estado de partida explícito

Paso 2a de la migración de [arquitectura por capas](../../../docs/adr/2026-12-16-arquitectura-por-capas.md): primer corte de `run.gd`. Es un refactor: **el juego se comporta igual** y no se mueve ninguna regla.

## Objetivo
Reunir las variables de la partida (hoy ~60 `var` sueltas al inicio de `run.gd`) en una clase tipada `RunState` en `apps/game/core/`, sin nodos, para que los módulos siguientes (mutaciones, posesión, combate, aparición, guardado) puedan recibirla por parámetro y probarse en `--headless`.

## Alcance
- Nueva clase `core/run_state.gd` (`extends RefCounted`, `class_name RunState`) con las variables de **estado de juego**: modo, planeta, tiempo, posición y movimiento, listas de entidades (`mobs`, `bolts`, `items`, `fx`, `hazards`, `zones`, `missiles`, `allies`), huésped y vida (`host`, `hp`, `shell`...), progreso (`fuel`, `pieces`, `kills`, `score`, `level`, `xp`, `wave`), mutaciones (`perks`, `mods`, `offer`, `fusions`...), combo y reacciones, jefe y temporizadores (`clocks`).
- `run.gd` crea un `RunState` y sigue exponiendo cada variable con el mismo nombre (fachada), de modo que `main.gd` y las 5 pruebas no cambian.
- Las entidades siguen siendo diccionarios (claves `e.h`, `e.i`...).

## Criterios de aceptación
- **Given** el juego tras el cambio, **When** se juega un planeta completo, **Then** el comportamiento es idéntico al actual (vida, combate, posesión, mutaciones, guardado).
- **Given** `main.gd` y las 5 pruebas de `apps/game/AGENTS.md`, **When** se ejecutan sin modificarlos, **Then** pasan igual que antes (salvo la intermitencia conocida de `attacks_test`).
- **Given** una partida guardada anterior, **When** se carga, **Then** funciona sin migrar nada.
- **Given** `core/run_state.gd`, **When** se instancia en `--headless` sin escena, **Then** no usa nodos, `_draw`, audio ni `Input`.
- Las variables de estado de juego ya no se declaran como datos propios en `run.gd`; viven en `RunState`.
- Tiempo de fotograma en el teléfono sin empeorar de forma apreciable (ver riesgo de accesores).

## Fuera de alcance
Mover reglas o funciones, tipar las entidades, tocar `main.gd` salvo lo imprescindible, cambiar balance o índices, y las variables de vista o servicio (`shake`, `stick`, `anchor`, `tip`, `notice`, `sound`, `profile`), que se quedan en `run.gd`/`main.gd` hasta los pasos de `view/` y `services/`.
