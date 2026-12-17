---
status: en-revision
depends_on: [modals]
blocks: []
---

# Campo y criaturas a view/

Parte de [scenes](../scenes/spec.md), paso 4 de la migración de [arquitectura por capas](../../../docs/adr/2026-12-16-arquitectura-por-capas.md). Refactor: **el juego se ve y se comporta igual**.

## Objetivo
Sacar de `main.gd` el dibujado de Campo y criaturas a un script propio de `view/`, sin reglas de juego, que lee `state` y usa las primitivas de dibujo de `main.gd` (`txt`, `panel`, `btn`, `sprite`...).

## Alcance
- Funciones de `main.gd`: `field_view`, `mutation_view`, `draw_zones`, `landmark`, `indicator`, `spell_view`, `creature`, `shard`, `state_view` y `fall_view`.
- Un script `view/field_view.gd` (`RefCounted`) que recibe el lienzo (`main`) y dibuja sobre él; `main._draw` delega. Sigue habiendo un solo `CanvasItem`, así que no cambian el orden de dibujo ni el coste por fotograma.
- Las primitivas compartidas (`txt`, `panel`, `oval`, `btn`, `sprite`, `light`, `poly`, `pic`, `mounted`, `tex`, `bar`, `timer`, `project`, `screen`) y los botones (`buttons`, `act`) se quedan en `main.gd`.

## Criterios de aceptación
- **Given** las 18 capturas de referencia (`screens.gd`: menús, planetas, modales, tarjetas y táctil), **When** se regeneran, **Then** la diferencia media de píxeles con las de antes es la del ruido entre dos ejecuciones del mismo código (≈0,07).
- **Given** las 5 pruebas de `apps/game/AGENTS.md`, **When** se ejecutan, **Then** pasan igual que antes.
- **Given** el banco de 1200 pasos, **When** se mide, **Then** no empeora.
- **Given** el teléfono, **When** se juega, **Then** controles y legibilidad son los actuales y los fotogramas no empeoran (otra persona).

## Fuera de alcance
Convertir el dibujado en nodos hijos (cada capa en su `CanvasItem`): cambia el orden de dibujo y el coste en móvil, y se decide aparte si hace falta. Rediseñar interfaz o arte, cambiar reglas o botones.
