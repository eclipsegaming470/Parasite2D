# AGENTS.md — PARASITE (2,5D)

Roguelite de supervivencia y terror biológico para Android en Godot (GDScript): un parásito posee enemigos debilitados. Es la reinvención en 2,5D del PARASITE de Unity. Instrucciones para cualquier agente de IA (Claude Code, Codex u otro).

- **Estado y decisiones abiertas:** [docs/status.md](docs/status.md). Estado de cada tarea: skill `track-work`.
- **Diseño:** [docs/design/](docs/design/) · visión: [docs/vision.md](docs/vision.md).
- **Stack:** Godot + renderizador Compatibility, Android. Versiones: [docs/stack.md](docs/stack.md). Cambiarlas exige aprobación y un ADR.
- **Mapa de carpetas:** [docs/structure.md](docs/structure.md). El juego está en `apps/game/`; lee [su AGENTS.md](apps/game/AGENTS.md) antes de tocarlo.

## El equipo
- 4 personas, un repo, **nadie domina Godot ni todos dominan git**: explica en lenguaje simple y ejecuta tú los comandos.
- Pregunta antes de decidir por la persona (rutas, instalaciones, descargas, borrados, alcance).

## Cómo trabajar
- Al empezar una sesión o cuando pregunten por el estado, usa `track-work`. Límite de tareas en curso: **12**.
- Nada nuevo se programa sin spec en `specs/<módulo>/<slug>/` (skill `spec-driven-development`).
- Plan corto (≤10 líneas) y espera el OK antes de escribir código.
- Consulta Context7 o docs.godotengine.org antes de usar una API.
- Cambio mínimo dentro del alcance; no mezcles refactor con funcionalidad.
- Ideas sin aprobar van a `docs/design/` con `status: idea`; no se implementan.
- Una decisión cerrada se registra en `docs/adr/AAAA-MM-DD-slug.md` (`docs/prompts/new-adr.md`).
- Informa qué cambiaste, qué verificaste y qué falta. No declares una prueba o build sin evidencia.
- OhMyGame es **opcional**. El repo manda: nada puede depender de tenerlo para compilar o jugar. No hagas "publish" desde OhMyGame sin autorización del equipo.

## Git
- Rama compartida: `develop`. `main` queda intacta hasta que el equipo decida integrar.
- Para subir usa `sync-and-push`, solo cuando lo pidan. Nunca `push --force` ni `--force-with-lease`.
- No sobrescribas binarios (`art/`, `.res`) de otra persona sin avisar. Antes de tocar `run.gd`, `main.gd` o `project.godot`, baja lo último: son los puntos de conflicto.

## Seguridad
- Sin claves, keystores, contraseñas ni API keys en el repo. El juego no recoge datos personales; añadir red, anuncios o compras exige decisión y revisión de las políticas de Google Play.

## Definición de terminado
- [ ] Criterios de la spec cumplidos y `tasks.md` marcado.
- [ ] Godot abre el proyecto sin errores nuevos y pasan las pruebas pertinentes de `apps/game/AGENTS.md`.
- [ ] `status` actualizado: `en-revision` al terminar; `hecho` solo cuando otra persona lo pruebe y quede en `verification.md`.
- [ ] Controles táctiles y legibilidad considerados si el cambio los afecta.
- [ ] ADR y diseño al día si hubo decisión; sin secretos en el diff.

## Trampas conocidas
- `build-android.ps1` está fijado a una versión concreta de Godot; al actualizar hay que ajustarlo.
- `apps/game/android/build/` y `releases/` se generan; no se versionan.
- Los índices de especies, mutaciones y arte están acoplados: reordenar rompe el juego y las partidas guardadas.
- En Windows, los symlinks de `.claude/skills/` requieren Modo desarrollador: `scripts/sync-agent-links.ps1`.

## Skills (`.agents/skills/`)
| Skill | Úsalo cuando |
|---|---|
| `track-work` | Ver o cambiar el estado de las tareas |
| `sync-and-push` | Subir cambios |
| `spec-driven-development` | Construir o cambiar funcionalidad |
| `implement-feature` | Implementar una spec aprobada |
| `project-interview` | Alcance o decisión poco claros |
| `design-session` | Madurar una idea de diseño |
| `godot-conventions` | Escribir o revisar GDScript y escenas |
| `game-architecture` | Diseñar un sistema, añadir contenido o refactorizar `run.gd`/`main.gd` |
| `possession-mechanic` | Posesión, huéspedes, objetivo |
| `weapons-and-enemies` | Armas, enemigos, ataques, mutaciones |
| `android-build` | APK/AAB, teléfono, rendimiento |
| `playtest-log` | Pruebas con jugadores |
| `manage-versions` | Actualizar Godot o dependencias |
| `find-or-create-skill` | Buscar o crear skills y roles |
| `recommend-mcps` | Evaluar herramientas externas |
| `agents-md-auditor` | Tras cambiar skills, stack o estructura |

## Subagentes (solo lectura)
`code-auditor`, `scope-guard`, `android-performance-reviewer`, `art-ux-reviewer`. Para Codex están en `.codex/agents/`.

## Docs y MCPs
- [vision](docs/vision.md) · [design/](docs/design/) · [status](docs/status.md) · [stack](docs/stack.md) · [structure](docs/structure.md) · [architecture](docs/architecture.md) · [security](docs/security.md) · [adr/](docs/adr/) · [playtest-log](docs/playtest-log.md) · [prompts/](docs/prompts/)
- MCP: Context7 (`.mcp.json` para Claude Code, `.codex/config.toml` para Codex).
