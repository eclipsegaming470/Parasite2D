---
name: implement-feature
description: Implementa una funcionalidad o módulo siguiendo AGENTS.md, el spec y los skills del proyecto. Úsalo para cualquier cambio de código con alcance definido; para bugs usa docs/prompts/fix-bug.md.
---

# implement-feature

## Pasos
0. Si el usuario no indicó tarea, usa `track-work` para elegirla; al tomarla, márcala `en-curso` en su encabezado.
1. Lee `AGENTS.md`, el spec en `specs/<módulo>/<slug>/` (si existe) y los skills relevantes. Si el alcance o los datos no están claros, usa `project-interview`.
2. Verifica en Context7 o en la documentación oficial las APIs que vayas a usar; no uses memoria.
3. Plan corto (5 líneas máximo) y confirma si toca más de lo pedido.
4. Implementa respetando los límites de módulo y las convenciones del `AGENTS.md`.
5. Escribe tests, corre test y lint con los comandos de `AGENTS.md`; no des por terminado sin que pasen.
6. Actualiza el `status` del spec (`en-revision` si falta la prueba humana, `hecho` si cumple la definición de terminado, `bloqueado` con `blocked_by` si no puede avanzar; significados en `track-work`) y el ADR si hubo decisión. Resume: qué cambió, cómo se verificó, qué queda.

## Anti-patrones
Ampliar el alcance sin avisar, copiar versiones o decisiones a otros archivos, saltarse tests o lint.
