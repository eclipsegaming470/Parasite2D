# Arquitectura actual

```mermaid
flowchart LR
  T[main.tscn] --> M[main.gd: interfaz, entrada, dibujado]
  M -- extends --> R[run.gd: reglas de partida]
  R --> Mu[mutations.gd]
  R --> D[data/catalog.gd + .tres]
  Mu --> D
  R --> A[attack_art.gd]
  R --> S[sound.gd]
  R --> P[(user://parasite.cfg)]
```

Los datos de contenido (planetas, especies, mutaciones, rarezas) viven como recursos en `apps/game/data/`; `data/catalog.gd` los carga en orden de índice. Una sola escena; todo se dibuja por código. El mundo es un toro de 52 unidades proyectado en 2.5D (`project()`). Límite conocido: `run.gd` y `main.gd` (~1000 líneas cada uno) concentran casi todo, y `main.gd` hereda de `run.gd`.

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
8. [core/run-composition](../specs/core/run-composition/spec.md): `main.gd` usa la partida por composición y se quita la fachada.
9. [view/scenes](../specs/view/scenes/spec.md): dibujado repartido en escenas.
