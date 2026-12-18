# apps/game — proyecto Godot

Ejecuta todo desde esta carpeta. `godot` es el ejecutable de la versión de `docs/stack.md`.

## Comandos
```
godot --path .                      # jugar
godot --path . -- --touch-ui        # con controles táctiles
godot --headless --import           # reimportar recursos
godot --headless --script .ohmygame/gait_check.gd
godot --script .ohmygame/android_test.gd      # necesita ventana
godot --script .ohmygame/mutations_test.gd
godot --script .ohmygame/reactions_test.gd
godot --script .ohmygame/attacks_test.gd
```
APK: `.\build-android.ps1 -Format APK` ([ANDROID.md](ANDROID.md)).

## Dónde está cada cosa
- `run.gd`: monta la partida (`RefCounted`) y ordena el fotograma; `main.gd` (Node2D) la tiene en `game`, lee `state` y se encarga de interfaz, entrada y dibujado.
- `core/run_state.gd`: estado de la partida (`RunState`) · `core/mutation_system.gd`, `core/possession_system.gd` y `core/combat_system.gd`, `core/attack_system.gd`, `core/enemy_system.gd` , `core/world_system.gd` y `core/survival_system.gd` (modo Supervivencia, cifras en `data/survival.tres`): reglas de mutaciones, posesión, daño, ataques, enemigos, mundo y oleadas (`core/torus.gd`: geometría) · `services/save_service.gd`: guardado (señales hacia la vista); `run.gd` los expone con una fachada temporal.
- `view/menu_view.gd` (menús), `view/hud_view.gd` (HUD), `view/modal_view.gd` (modales y tarjetas) y `view/field_view.gd` (campo y criaturas): dibujado; `main.gd` conserva ciclo de vida, entrada, botones y primitivas.
- `data/`: recursos de contenido (planetas, especies, mutaciones, rarezas); `data/catalog.gd` los carga en orden.
- `mutations.gd` modificadores y sorteo · `attack_art.gd` efectos · `sound.gd` audio sintetizado.
- `sprite_source/`: generadores de arte (Node); el juego usa los PNG ya generados.
- `ohmygame.json`: configuración de OhMyGame; las pruebas viven en `.ohmygame/`.

## Arquitectura (resumen; detalle en el skill `game-architecture`)
- Capas destino: `core/` (reglas puras, sin nodos) · `data/` (`Resource` de contenido y balance) · `view/` (escenas y dibujado) · `services/` (guardado, audio). `view → core → data`.
- Código nuevo: un script por responsabilidad, tipado, sin reglas en `_draw`/`_process`; el contenido nuevo es un recurso, no un `match` en `run.gd`.
- No añadas sistemas a `run.gd` ni a `main.gd`. Composición sobre herencia; KISS y YAGNI.
- Plan de migración: [docs/architecture.md](../../docs/architecture.md).

## Trampas
- Las capturas de las pruebas se escriben en `.ohmygame/` (ignoradas).
- El guardado es `user://parasite.cfg` con claves por planeta e índice. El récord de Supervivencia es `<planeta>best_v<versión>` (`rules_version` en `data/survival.tres`); la clave antigua `best` ya no se lee.
- Las pruebas que terminan una partida (`finish`) escriben en `user://parasite.cfg`: haz copia antes de ejecutarlas.
