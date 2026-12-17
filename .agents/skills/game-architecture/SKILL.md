---
name: game-architecture
description: Arquitectura por capas, patrones y buenas prácticas (SRP, Open/Closed, KISS, YAGNI) para el código GDScript de PARASITE. Úsalo al diseñar un sistema nuevo, añadir armas, enemigos o mutaciones, o al refactorizar run.gd y main.gd.
---

# game-architecture

Decisión y razones: [ADR](../../../docs/adr/2026-12-16-arquitectura-por-capas.md). Estado actual y destino: [docs/architecture.md](../../../docs/architecture.md). Convenciones de estilo: `godot-conventions`.

## Capas (carpetas dentro de `apps/game/`)
| Capa | Contiene | Regla |
|---|---|---|
| `core/` | Lógica pura: estado de partida, combate, posesión, aparición, mutaciones | `extends RefCounted`; sin nodos, sin `_draw`, sin audio, sin `Input`. Se ejecuta en `--headless` |
| `data/` | `Resource` (`.tres`/`.gd`): especies, planetas, armas, ataques, mutaciones | Solo datos y, como mucho, un método de comportamiento (Strategy). Sin estado de partida |
| `view/` | Escenas y nodos: campo, HUD, menús, efectos | Lee el estado de `core/`; envía órdenes por señales o llamadas. Sin reglas de juego |
| `services/` | Autoloads: guardado, audio, ajustes | Pocos. Único lugar donde se aísla una dependencia detrás de una interfaz |

Dependencias: `view → core → data`. `core` nunca importa `view`. `services` lo usa quien lo necesite, no al revés.

## Patrones: cuándo sí
- **Strategy:** cada arma, ataque o mutación es un `Resource` con su comportamiento; `core` los recorre sin `match` por id.
- **State:** estados de partida (menú, jugando, mejora, fin) y de enemigo, como objetos o enum con una función por estado, no banderas sueltas.
- **Observer:** señales de Godot. Las señales suben (hijo → padre), las llamadas bajan.
- **Object pool:** enemigos, proyectiles y efectos frecuentes; en móvil evita picos de memoria.
- **Data-driven:** el balance vive en recursos; añadir contenido = crear un recurso, no editar `core/`.

## SOLID, adaptado a GDScript
- **SRP:** un script, una razón de cambio. Si su descripción lleva "y", divídelo.
- **Open/Closed:** contenido nuevo sin tocar código existente (recursos + Strategy).
- **Composición sobre herencia:** la vista *usa* el estado; no hereda de él.
- **Inversión de dependencias:** solo en los límites (guardado, audio). No crees interfaces para todo.
- **KISS y YAGNI:** sin capas, factorías ni frameworks que el juego aún no necesite. Prohibido portar Clean Architecture de Java (casos de uso, repositorios, inyección).

## Antipatrones (rechaza en revisión)
- Reglas dentro de `_draw` o `_process` de una vista.
- Datos de balance como números sueltos o índices paralelos (`species[p][i]`, `lives[p][i]`).
- Diccionarios sin esquema para entidades nuevas: usa una clase tipada (`class_name`) o un `Resource`.
- Autoload nuevo para compartir estado de partida: pásalo por parámetro o señal.
- Mezclar refactor y funcionalidad en la misma spec.

## Al añadir algo
1. ¿Es dato? → recurso en `data/`. ¿Es regla? → `core/`. ¿Se ve u oye? → `view/` o `services/`.
2. Un sistema nuevo = script propio de una responsabilidad; no engordes `run.gd` ni `main.gd`.
3. Tipos explícitos, `class_name` solo en lo que otros scripts referencian.
4. Comprueba que `core/` corre en `--headless` sin errores.

## Migración del código existente
Por pasos, una spec cada uno, con las pruebas actuales en verde y sin cambiar el comportamiento:
1. Datos a recursos (`specs/data/game-data-resources/`): hecho, en revisión.
2. Partir `run.gd` en módulos de `core/` y `services/` con un estado de partida explícito (`specs/core/`, `specs/services/`): hecho, en revisión.
3. `main.gd` deja de heredar de `run.gd` y lo usa por composición (`specs/core/run-composition/`): hecho, en revisión.
4. Dibujado repartido en escenas de `view/` (`specs/view/scenes/`): pendiente.
Mientras tanto, el código nuevo ya sigue estas reglas. Los índices de especies y mutaciones están acoplados a guardados: no reordenes (ver `AGENTS.md`).
