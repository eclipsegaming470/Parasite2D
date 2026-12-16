---
name: track-work
description: Responde "cómo va el proyecto", "qué hay en curso" o "en qué puedo ayudar" listando specs e ideas en curso, en revisión, bloqueadas y disponibles, y sirve para tomar, entregar a revisión o cerrar una tarea. Define el significado de cada estado. Úsalo al empezar una sesión o cuando el usuario pregunte por el estado.
---

# track-work

El estado de cada tarea vive en el encabezado de su archivo (`specs/<módulo>/<slug>/spec.md` o `docs/design/<área>.md`). No hay lista aparte: este skill la calcula. **Esta sección es la única definición de los estados**; los demás skills y docs enlazan aquí.

## Encabezado
```
status: idea | borrador | decidido | en-curso | en-revision | bloqueado | hecho
blocked_by: <motivo en una línea>   # solo si status es bloqueado
depends_on: [<slug>]  blocks: [<slug>]
```
No hay `owner`: varias personas pueden trabajar en una misma tarea y git dice quién tocó qué.

## Estados
| Estado | Significa | Pasa al siguiente cuando | Cuenta para el límite de tareas en curso |
|---|---|---|---|
| `idea` | Apuntada, sin diseño; nadie la trabaja. | Alguien empieza a definirla (`borrador`). | No |
| `borrador` | Se está escribiendo o discutiendo; el alcance sigue abierto. | Alcance, criterios y plan aprobados (`decidido`). | No |
| `decidido` | Aprobada y lista; puede empezar cuando sus `depends_on` estén en `hecho`. | Alguien empieza a implementarla (`en-curso`). | No |
| `en-curso` | Alguien la está construyendo ahora. | Cumple la definición de terminado salvo la prueba humana (`en-revision`), o, si no la necesita, cumple todo (`hecho`). | **Sí** |
| `en-revision` | Implementada y verificada por quien la hizo; falta que **otra persona** la pruebe. | La persona que prueba la acepta (`hecho`) o la devuelve con lo que falló (`en-curso`). | No |
| `bloqueado` | No puede avanzar; exige `blocked_by`. | Se resuelve el bloqueo y vuelve a su estado anterior. | No |
| `hecho` | Cumple la definición de terminado y fue aceptada. | Solo se reabre (`en-curso`) si hay una regresión. | No |

- **`en-revision` es opcional:** úsalo cuando la definición de terminado de `AGENTS.md` pida una prueba humana (juego, interfaz, experiencia de usuario). En una API o librería con tests, se pasa de `en-curso` a `hecho`.
- **Aceptar una spec:** quien la prueba deja una línea con fecha, qué probó y con qué dispositivo o entorno en el `verification.md` de la spec, y cambia el `status` a `hecho`. Sin esa evidencia no se marca como probada. Conviene que no sea quien la implementó.
- **Devolver una spec:** vuelve a `en-curso` y la misma línea anota qué falló.

## Consultar el estado
1. `git fetch` y lee los encabezados desde la rama principal (`git grep -n '^status:' origin/<principal> -- specs docs/design`). Lo que está solo en la rama local de otra persona no aparece hasta que la suba.
2. Para cada `en-curso` y `en-revision`, obtén autor y fecha del último cambio de contenido (`git log -1 --follow --diff-filter=M --format='%an, %ar' origin/<principal> -- <ruta>`). No lo guardes en ningún archivo.
3. Responde con cuatro grupos y una sugerencia de por dónde seguir:
   - **En curso:** tarea, último autor y hace cuánto. Marca las que llevan más de 30 días sin commits.
   - **Esperan revisión:** tarea, último autor, hace cuánto y dónde está la guía de qué probar (`verification.md` o sección de pruebas del spec). Sugiere que la revise alguien distinto al autor. Marca las que llevan más de 14 días esperando.
   - **Bloqueadas:** tarea y `blocked_by`.
   - **Disponibles:** `decidido` cuyos `depends_on` están en `hecho`, más ideas y borradores por desarrollar.
4. Si el total `en-curso` supera el límite de `AGENTS.md`, avísalo (solo aviso, no bloquea). `en-revision` no cuenta.

## Tomar una tarea
Si ya está `en-curso`, muestra el último autor y las ramas remotas que la mencionan (`git branch -r`), y continúa si el usuario quiere sumarse. Si no, cambia `status` a `en-curso` y, si el equipo integra por PR, crea la rama `feat/<módulo>-<slug>`. Propón subir ese cambio pronto con `sync-and-push` para que los demás lo vean; no subas sin que el usuario lo confirme.

## Entregar, cerrar o bloquear
- Terminada y verificada por quien la hizo, pero con prueba humana pendiente: `status: en-revision`.
- Terminada, verificada y aceptada (definición de terminado de `AGENTS.md`): `status: hecho`.
- No puede avanzar: `status: bloqueado` y `blocked_by` con el motivo.
- Decisión abierta que no pertenece a una tarea: una línea en `docs/status.md`.

## Anti-patrones
Mantener a mano una lista o índice de tareas, guardar dueños o fechas en archivos, dejar `en-curso` sin tocar, marcar `hecho` sin verificar, aceptar tu propia spec sin dejar evidencia, repetir esta tabla en otros archivos.
