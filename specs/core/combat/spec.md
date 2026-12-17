---
status: en-revision
depends_on: [possession]
blocks: [combat-attacks]
---

# Combate, estados y reacciones a core/

Paso 2d de la migración de [arquitectura por capas](../../../docs/adr/2026-12-16-arquitectura-por-capas.md). Refactor: **el juego se comporta igual**. Es el módulo más grande y probablemente se parta en 2 specs al llegar.

## Objetivo
Sacar de `run.gd` daño, estados alterados, reacciones y ataques a módulos de `core/` sobre `RunState`.

## Alcance
- Bloque 1 (esta spec): `multiplier`, `register_kill`, `impact`, `react`, `apply_state`, `status_tick`, `death_view`, `damage`, `hurt`, `closest` y `zone`, más las tablas `ELEMENT`, `REACTIONS` y `COMBO_WINDOW`, en `core/combat_system.gd`.
- Bloque 2, que pasa a la spec [combat-attacks](../combat-attacks/spec.md): `strike`, `sweep`, `launch`, `advance_spells`, `walk_enemy`, `blast`, `lightning`, `pierce`, `special_attacks`, `host_attack`, `combat`, `smash`, `show_volley`, `danger`, `process_mutations`.
- Tablas `ELEMENT` y `REACTIONS`, y la lógica de combo.
- Fachada en `run.gd`.

## Criterios de aceptación
- **Given** el juego tras el cambio, **When** se juega un planeta completo, **Then** el comportamiento es idéntico al actual.
- **Given** las 5 pruebas de `apps/game/AGENTS.md`, **When** se ejecutan, **Then** pasan igual que antes (salvo la intermitencia conocida de `attacks_test`).
- **Given** una partida guardada anterior, **When** se carga, **Then** funciona sin migrar nada (se conserva el orden de los índices).
- **Given** `reactions_test` y `attacks_test`, **When** se ejecutan sin cambiarlos, **Then** pasan.
- **Given** `gait_check`, **When** se ejecuta, **Then** sin fallos.
- **Given** una oleada con efectos simultáneos, **When** se mide en el teléfono, **Then** los fotogramas no empeoran de forma apreciable.

## Fuera de alcance
Cambiar daños o balance, armas nuevas, convertir ataques en Strategy (spec de `weapons-and-enemies` posterior), dibujado de efectos.
