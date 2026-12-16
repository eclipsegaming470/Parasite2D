---
name: spec-driven-development
description: Flujo por specs del proyecto - spec, plan, tasks, implementación, verificación y un commit por spec. Úsalo siempre que se pida construir o cambiar funcionalidad del juego.
---

# spec-driven-development

La spec es el contrato. Vive en `specs/<módulo>/<slug>/`; el encabezado `status` usa los estados de `track-work`.

| Archivo | Contenido |
|---|---|
| `spec.md` | Objetivo, reglas de `docs/design/` que aplica, criterios Given/When/Then, parámetros de balance, fuera de alcance |
| `plan.md` | Scripts y escenas afectados, datos, riesgos, cómo se comprueba |
| `tasks.md` | Checklist ordenado y verificable |
| `prompt.md` | Prompt listo para pegar |
| `verification.md` | Qué se probó, dónde y con qué resultado |

## Flujo
1. Lee `AGENTS.md`, `docs/status.md`, el diseño del área y la spec.
2. Si el diseño no define algo, pregunta (`project-interview`); no inventes sistemas.
3. Plan corto (≤10 líneas) y espera el OK.
4. Implementa siguiendo `tasks.md` (skill `implement-feature`, `godot-conventions`).
5. Verifica lo proporcional al cambio y anótalo en `verification.md`.
6. Revisa con `code-auditor` y `scope-guard` o con `docs/prompts/code-review.md`.
7. Actualiza `status`, ADR y diseño si cambió una decisión. Commit `feat(<módulo>): <resumen>`.

## Anti-patrones
Código sin spec, commits que mezclan specs, criterios no verificables, ampliar el alcance sin avisar.
