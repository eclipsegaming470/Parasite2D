---
status: en-revision
depends_on: [combat-attacks]
blocks: [save]
---

# Aparición de enemigos y mundo a core/

Paso 2e de la migración de [arquitectura por capas](../../../docs/adr/2026-12-16-arquitectura-por-capas.md). Refactor: **el juego se comporta igual**.

## Objetivo
Sacar de `run.gd` la aparición de enemigos, objetos, decorado y el avance de oleadas y jefe a `core/`, leyendo los planetas y especies de `data/`.

## Alcance
- Desde `run.gd`: `spawn`, `drop`, la generación del mundo de `start` (decorado, marcas, enemigos y objetos iniciales) y el avance del mundo de `tick` (oleadas, jefe, aparición, marcas, tormenta, avisos de zona y objetos), en `core/world_system.gd`; geometría del toro en `core/torus.gd`. `danger` ya pasó a `EnemySystem`. `tick` (entrada y movimiento), `ready_ship`, `project` y `screen` se quedan.
- Decorado (`decor`, `props`) y jefe (`boss`, `boss_world`).
- Fachada en `run.gd`.

## Criterios de aceptación
- **Given** el juego tras el cambio, **When** se juega un planeta completo, **Then** el comportamiento es idéntico al actual.
- **Given** las 5 pruebas de `apps/game/AGENTS.md`, **When** se ejecutan, **Then** pasan igual que antes (salvo la intermitencia conocida de `attacks_test`).
- **Given** una partida guardada anterior, **When** se carga, **Then** funciona sin migrar nada (se conserva el orden de los índices).
- **Given** un planeta y una semilla fija, **When** arranca la partida, **Then** aparecen los mismos enemigos, objetos y decorado que antes.
- **Given** el modo infinito, **When** avanza la oleada, **Then** el ritmo y la dificultad son los actuales.

## Fuera de alcance
Nuevos enemigos o planetas, cambiar tasas de aparición, tocar el dibujado.
