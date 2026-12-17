---
status: en-revision
depends_on: [run-composition]
blocks: []
---

# Dibujado repartido en escenas de view/

Paso 4 de la migración de [arquitectura por capas](../../../docs/adr/2026-12-16-arquitectura-por-capas.md). Refactor: **el juego se comporta igual y se ve igual**. Spec paraguas: se parte en cuatro specs que se ejecutan en este orden: [menus](../menus/spec.md), [hud](../hud/spec.md), [modals](../modals/spec.md) y [field](../field/spec.md). Esta spec pasa a `hecho` cuando las cuatro lo estén. Decisión: el dibujado se reparte en scripts `view/*_view.gd` que dibujan sobre el mismo lienzo de `main.gd` (un solo `CanvasItem`); convertirlos en nodos hijos queda fuera de alcance por riesgo de orden de dibujo y coste en móvil.

## Objetivo
Repartir el dibujado por código de `main.gd` en escenas y scripts de `view/`, que leen el estado de `core/` y no contienen reglas.

## Alcance
- `home`, `selection`, `archive`, `help`, `modal` → escenas de menú.
- `hud`, `streak_hud`, `reaction_book`, `mutation_view`, `mutation_cards`, `fusion_book`, `metrics_view` → HUD y mejoras.
- `field_view`, `creature`, `spell_view`, `state_view`, `fall_view`, `draw_zones` → campo.
- Entrada táctil y de teclado en un script propio.

## Criterios de aceptación
- **Given** el juego tras el cambio, **When** se juega un planeta completo, **Then** el comportamiento es idéntico al actual.
- **Given** las 5 pruebas de `apps/game/AGENTS.md`, **When** se ejecutan, **Then** pasan igual que antes (salvo la intermitencia conocida de `attacks_test`).
- **Given** una partida guardada anterior, **When** se carga, **Then** funciona sin migrar nada (se conserva el orden de los índices).
- **Given** capturas de cada pantalla antes y después, **When** se comparan, **Then** son visualmente idénticas.
- **Given** un teléfono Android, **When** se juega, **Then** los controles y la legibilidad son los actuales y los fotogramas no empeoran.

## Fuera de alcance
Rediseñar interfaz o arte, cambiar reglas, nuevas pantallas.
