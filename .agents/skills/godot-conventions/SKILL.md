---
name: godot-conventions
description: Convenciones de GDScript y del proyecto Godot de PARASITE. Úsalo al escribir o revisar código, escenas o recursos en apps/game.
---

# godot-conventions

Capas, patrones y antipatrones: skill `game-architecture`. Aquí solo el estilo del código.

## Antes de escribir
- Confirma la versión en `docs/stack.md` y verifica la API en Context7 o docs.godotengine.org; no uses memoria (Godot cambia entre versiones menores).

## Código nuevo
- GDScript con tipos (`var hp: float`), nombres en inglés y descriptivos, una responsabilidad por script.
- Sistema nuevo = script o escena propios; no lo añadas a `run.gd` ni a `main.gd`, que ya son demasiado grandes.
- Datos de balance en un `Resource` o en constantes nombradas de un solo archivo, nunca números sueltos.
- Lógica de partida separada del dibujado.
- Sin asignaciones por frame evitables en `_process` y `_draw`; limita efectos y entidades.

## Código existente
- Es compacto (indentación de 1 espacio, claves como `e.h`, `e.i`). Respeta el estilo del archivo que toques y no lo reformatees: genera conflictos. Dividirlo es una spec aparte.
- Los índices de mutaciones, especies y arte están acoplados: añade al final, no reordenes.

## Recursos
- Versiona los `.import` y `.uid`. Nunca edites `.godot/`. Si mueves o renombras un recurso, hazlo desde el editor.
