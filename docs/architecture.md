# Arquitectura actual

```mermaid
flowchart LR
  T[main.tscn] --> M[main.gd: interfaz, entrada, dibujado]
  M -- extends --> R[run.gd: reglas de partida]
  R --> Mu[mutations.gd]
  R --> A[attack_art.gd]
  R --> S[sound.gd]
  R --> P[(user://parasite.cfg)]
```

Una sola escena; todo se dibuja por código. El mundo es un toro de 52 unidades proyectado en 2.5D (`project()`). Límite conocido: `run.gd` y `main.gd` (~1000 líneas cada uno) concentran casi todo.
