---
status: en-revision
depends_on: [combat]
blocks: [spawning]
---

# Ataques y bucle de combate a core/

Paso 2e de la migración de [arquitectura por capas](../../../docs/adr/2026-12-16-arquitectura-por-capas.md). Refactor: **el juego se comporta igual**. Segunda mitad de [combat](../combat/spec.md), partida en dos por tamaño y por acoplamiento.

## Objetivo
Sacar de `run.gd` los ataques, proyectiles, el movimiento de enemigos y el bucle de combate a `core/`, reutilizando `CombatSystem` (daño, estados, reacciones) ya extraído.

## Alcance
- Desde `run.gd`: `strike`, `sweep`, `launch`, `advance_spells`, `walk_enemy`, `blast`, `lightning`, `pierce`, `special_attacks`, `host_attack`, `combat`, `smash`, `show_volley`, `danger`, `process_mutations`, `tick` (la parte de reglas).
- Los ataques que dibujan (`show_volley`) separan lo que calcula de lo que muestra; lo visual sale por señales como en `CombatSystem`.
- Fachada en `run.gd`.

## Criterios de aceptación
- **Given** el juego tras el cambio, **When** se juega un planeta completo, **Then** el comportamiento es idéntico al actual.
- **Given** las 5 pruebas de `apps/game/AGENTS.md`, **When** se ejecutan sin cambiarlas, **Then** pasan igual que antes (salvo la intermitencia conocida de `attacks_test`).
- **Given** una oleada con efectos simultáneos, **When** se mide en el teléfono, **Then** los fotogramas no empeoran de forma apreciable.

## Fuera de alcance
Cambiar daños o balance, armas nuevas, convertir ataques en Strategy (spec de `weapons-and-enemies`), dibujado de efectos, aparición de enemigos (spec `spawning`).
