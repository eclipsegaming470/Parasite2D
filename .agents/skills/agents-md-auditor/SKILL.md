---
name: agents-md-auditor
description: Audita el contexto para IA de este proyecto (AGENTS.md, CLAUDE.md, skills, symlinks, .mcp.json, estado de specs) y propone correcciones mínimas. Úsalo después de añadir o cambiar skills, roles, MCPs, stack o estructura, y cuando pidan revisar, auditar o mejorar AGENTS.md o CLAUDE.md.
---

# agents-md-auditor

**Nunca edites sin mostrar el informe y recibir aprobación.**

## Pasos
1. Desde la raíz del proyecto ejecuta `bash .agents/skills/agents-md-auditor/scripts/audit.sh .` (chequeos A). En Windows usa Git Bash (`"C:\Program Files\Git\bin\bash.exe"`); si no hay ningún bash, hazlos a mano.
2. Haz los chequeos de criterio (B).
3. Entrega el informe y espera aprobación.
4. Aplica solo lo aprobado, en el archivo que corresponda. No dupliques contenido en `CLAUDE.md`.
5. Reejecuta el script y confirma que lo corregido desapareció.

## A. Mecánicos (los verifica el script)
- `AGENTS.md` existe y no pasa de 150 líneas; `CLAUDE.md` empieza con `@AGENTS.md` y no pasa de ~15.
- Cada skill de `.agents/skills/` tiene `SKILL.md` (`name` igual a la carpeta y `description`), symlink relativo en `.claude/skills/` y aparece en `AGENTS.md`.
- Existen `scripts/sync-agent-links.sh` y `.ps1`.
- Sin secretos literales en `.mcp.json`, `.env.example` ni el repo; `.env` ignorado.
- `status` válido en specs y `docs/design/` (significados en `track-work`), `blocked_by` si está bloqueado, sin `owner`.
- Specs y ADR sin numeración global; ADR como `AAAA-MM-DD-slug.md`; sin `MEMORY.md` ni `decisiones.md`.
- Docs base (`vision`, `status`, `stack`, `structure`, `adr/`) y carpetas de primer nivel en `structure.md`.
- `AGENTS.md` sin versiones repetidas (el detalle va en `docs/stack.md`).
- Cada `apps/<nombre>/` tiene `AGENTS.md` y `CLAUDE.md`.

## B. De criterio (los juzgas tú)
- `AGENTS.md` tiene: qué es el proyecto, stack en una línea con enlace, enlace a `docs/structure.md`, comandos reales, convenciones no obvias, límites, definición de terminado verificable, seguridad crítica, trampas conocidas, regla de consultar la documentación oficial antes de usar una API e índice de skills y docs con cuándo usar cada uno. Con equipo: flujo git, reglas duras y límite de tareas en curso.
- **Accionable:** comandos copiables; sin frases vagas.
- **Vigente:** coincide con el código y la estructura reales.
- **Una fuente por dato:** sin decisiones, estado ni versiones repetidos.
- **Conciso y portable:** nada exclusivo de una herramienta en `AGENTS.md` (lo de Claude va en `CLAUDE.md`).
- **Reglas propias:** respeta las del proyecto (idioma, política de tests, etc.); no impongas otras.

## Informe
```
## Auditoría: <proyecto>
Puntaje: NN/100 (A≥90, B≥70, C≥50, D<50)
### Críticos (rompen el patrón o filtran secretos)
### Importantes (secciones faltantes, índice desfasado)
### Mejoras (concisión, claridad)
### Propuesta (cambio por archivo, con el porqué)
```
Puntaje: parte de 100; resta 15 por crítico, 7 por importante y 2 por mejora (mínimo 0).

## Anti-patrones
Reescribir archivos enteros, añadir texto genérico, editar sin aprobación, inventar versiones o comandos que no verificaste.
