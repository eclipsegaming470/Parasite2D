---
name: design-session
description: Desarrolla ideas de diseño de un área (mecánica, módulo, pantalla) y las registra en su archivo. Úsalo cuando el usuario quiera pensar o madurar una idea antes de implementarla.
---

# design-session

## Pasos
1. Lee `docs/vision.md` y solo `docs/design/<área>.md` (si no existe, créalo con el encabezado de estado descrito en `docs/design/README.md`). No cargues otras áreas salvo que se referencien.
2. Propón 2–3 opciones con trade-offs y una recomendación; el usuario elige.
3. Registra el resultado **solo** en `docs/design/<área>.md` y actualiza su `status` en el encabezado (idea, borrador, decidido, en-curso, en-revision, bloqueado, hecho; significados en `track-work`).
4. Si surge una decisión técnica cerrada (stack, arquitectura, datos), crea un ADR con `docs/prompts/new-adr.md` y enlázalo; no la copies al diseño.
5. Decisiones abiertas que no pertenecen a esta área van a `docs/status.md` en una línea con enlace. El estado de la propia idea va solo en su encabezado (`status`, `blocked_by`), no en `status.md`.

## Anti-patrones
Duplicar texto entre áreas o con `vision.md`, decidir sin confirmar, implementar durante la sesión de diseño.
