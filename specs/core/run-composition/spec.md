---
status: en-revision
depends_on: [save]
blocks: [scenes]
---

# main.gd usa la partida por composición

Paso 3 de la migración de [arquitectura por capas](../../../docs/adr/2026-12-16-arquitectura-por-capas.md). Refactor: **el juego se comporta igual**.

## Objetivo
Que `main.gd` deje de heredar de `run.gd` y use el estado y los módulos de `core/` por composición; quitar la fachada.

## Alcance
- `main.gd` pasa de `extends "res://run.gd"` a `extends Node2D` con una partida (`game = Run.new()`, `state = game.state`) y la llama. `run.gd` pasa a `RefCounted`.
- Reemplazar las referencias heredadas (`hp`, `mobs`, `planets`, `cards`, `perks`...) por accesos a la partida.
- Actualizar las 5 pruebas (`.ohmygame/`) para que usen la partida y no `run.gd`.
- `run.gd` queda como el montaje de la partida: conecta los módulos de `core/` por señales y fija el orden del fotograma. Sin reglas propias salvo ese orden.
- Fuera de `run.gd` y a `main.gd` (vista): `project`, `screen`, la lectura de entrada (`input_move`); `shake`, `stick`, `anchor`, `tip` y `notice` pasan a `RunState`.

## Criterios de aceptación
- **Given** el juego tras el cambio, **When** se juega un planeta completo, **Then** el comportamiento es idéntico al actual.
- **Given** las 5 pruebas de `apps/game/AGENTS.md`, **When** se ejecutan, **Then** pasan igual que antes (salvo la intermitencia conocida de `attacks_test`).
- **Given** una partida guardada anterior, **When** se carga, **Then** funciona sin migrar nada (se conserva el orden de los índices).
- **Given** `main.gd`, **When** se abre el proyecto, **Then** no hereda de `run.gd`.
- **Given** las 5 pruebas actualizadas, **When** se ejecutan, **Then** comprueban lo mismo que antes y pasan.
- **Given** una partida en el teléfono, **When** se juega, **Then** los controles táctiles y los fotogramas son los actuales.

## Fuera de alcance
Repartir el dibujado en escenas (spec `scenes`), cambiar reglas o balance.
