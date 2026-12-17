---
status: en-revision
depends_on: []
blocks: []
---

# Datos del juego a recursos

Paso 1 de la migración de [arquitectura por capas](../../../docs/adr/2026-12-16-arquitectura-por-capas.md). Es un refactor: **el juego se comporta igual**.

## Objetivo
Sacar de `run.gd` y `mutations.gd` los datos de contenido y balance a `Resource` en `apps/game/data/`, para que añadir contenido no requiera editar reglas.

## Alcance
- `run.gd`: `planets`, `species`, `lives`, `missions`, `goals`, `props` (líneas 10–24).
- `mutations.gd`: `CARDS`, `RARITY`, `TINT`, `WEIGHTS`.
- Un recurso por especie y por planeta, y uno por mutación. Esquema tipado (`class_name`), con los mismos valores actuales.

## Criterios de aceptación
- **Given** el juego tras el cambio, **When** se juega un planeta completo, **Then** nombres, vidas, misiones, metas y mutaciones son idénticos a los actuales.
- **Given** una partida guardada anterior (`user://parasite.cfg`), **When** se carga, **Then** funciona sin migrar nada (se conserva el orden de los índices).
- **Given** las 5 pruebas de `apps/game/AGENTS.md`, **When** se ejecutan, **Then** pasan igual que antes (salvo la intermitencia conocida de `attacks_test`).
- `run.gd` y `mutations.gd` ya no contienen esos literales; leen los recursos.

## Fuera de alcance
Partir `run.gd`, tocar `main.gd` salvo lo imprescindible, cambiar balance, añadir contenido nuevo, reordenar índices, mover el arte.
