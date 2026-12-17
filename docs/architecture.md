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

Migración, una spec por paso y sin cambiar el comportamiento:
1. Datos a recursos: [specs/data/game-data-resources](../specs/data/game-data-resources/spec.md) (`en-revision`).
2. Partir `run.gd` en módulos de `core/` con estado de partida explícito.
3. `main.gd` usa el estado por composición en vez de heredar.
4. Dibujado repartido en escenas de `view/`.
