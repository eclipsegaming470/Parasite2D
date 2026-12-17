# Arquitectura actual

```mermaid
flowchart LR
  T[main.tscn] --> M[main.gd: interfaz, entrada, dibujado]
  M -- usa --> R[run.gd: monta la partida y ordena el fotograma]
  R --> St[core/run_state.gd: estado]
  R --> C[core/: mutaciones, posesión, daño, ataques, enemigos, mundo]
  C --> St
  C --> D[data/: catálogo y recursos .tres]
  R --> Sv[services/save_service.gd] --> P[(user://parasite.cfg)]
  M --> A[attack_art.gd]
  R --> S[sound.gd]
```

Una sola escena; todo se dibuja por código. Los datos de contenido viven como recursos en `apps/game/data/` y `data/catalog.gd` los carga en orden de índice. El mundo es un toro de 52 unidades (`core/torus.gd`) proyectado en 2.5D (`project()` en `main.gd`). `main.gd` (~1000 líneas) tiene una partida (`game = Run.new()`, estado en `state`), lee su estado para dibujar y le pasa la entrada; `run.gd` (~275 líneas) solo conecta los módulos de `core/` por señales y fija el orden del fotograma. Límite conocido: el dibujado sigue en un solo script (`main.gd`) y `run.gd` aún guarda una fachada de funciones y `profile`.

# Arquitectura destino

Decisión: [ADR](adr/2026-12-16-arquitectura-por-capas.md). Reglas y patrones: skill `game-architecture`. Estas carpetas se crean con cada paso de la migración; no existen todas aún.

```mermaid
flowchart LR
  V[view/: escenas, HUD, entrada] --> C[core/: reglas puras]
  C --> D[data/: Resource de contenido y balance]
  V --> S[services/: guardado, audio, ajustes]
  C -. señales .-> V
```

Orden de las specs (cada una depende de la anterior; un commit por spec, el juego jugable en cada paso):
1. [data/game-data-resources](../specs/data/game-data-resources/spec.md) (`en-revision`).
2. [core/run-state](../specs/core/run-state/spec.md): estado de partida explícito (`en-revision`).
3. [core/mutations](../specs/core/mutations/spec.md) (`en-revision`).
4. [core/possession](../specs/core/possession/spec.md) (`en-revision`).
5. [core/combat](../specs/core/combat/spec.md) (`en-revision`): daño, estados y reacciones.
5b. [core/combat-attacks](../specs/core/combat-attacks/spec.md) (`en-revision`): ataques, enemigos y bucle de combate.
6. [core/spawning](../specs/core/spawning/spec.md) (`en-revision`).
7. [services/save](../specs/services/save/spec.md) (`en-revision`).
8. [core/run-composition](../specs/core/run-composition/spec.md) (`en-revision`): `main.gd` usa la partida por composición.
9. [view/scenes](../specs/view/scenes/spec.md) (paraguas, `en-curso`): dibujado repartido en `view/`, en cuatro specs: [menus](../specs/view/menus/spec.md) (`en-revision`), [hud](../specs/view/hud/spec.md) (`en-revision`), [modals](../specs/view/modals/spec.md) (`en-revision`) y [field](../specs/view/field/spec.md) (`en-revision`).
