# Verificación

## Quien implementó (2026-12-16, Claude Code, Godot 4.8, Windows)
- `core/possession_system.gd` (`PossessionSystem`, `RefCounted`) recibe `RunState` y los nombres de especies, y contiene `possess`, `dash` y `abandon`. Sin nodos, dibujado ni audio.
- Lo visual, el sonido y lo que dispara una posesión sin ser posesión (reacción de infección, hielo de Distorsión temporal, explosión y réplica de Cuerpo explosivo) salen por señales; `run.gd` las conecta a `effect`, `sound.play`, `say`, `save`, `react`, `apply_state`, `blast` y `zone`.
- `run.gd` conserva `possess`, `dash` y `abandon` como fachada de una línea; `main.gd` y las pruebas no se tocaron.
- **Se quedan en `run.gd`** (spec original los listaba): `host_attack`, `closest`, `maxhp`, `need`, `target`, `finish`. `host_attack` y `closest` son de combate; `finish` escribe el guardado; `maxhp`, `need` y `target` no son de posesión. La spec se corrige para reflejarlo.
- La distancia sobre el toro (`_offset`) está duplicada en el módulo (una línea) hasta la spec `spawning`, que unificará la geometría; `rel` y `offset_between` de `run.gd` se dejan intactas por ser caminos calientes.
- Importación sin errores. Pasan: `gait_check`, `mutations_test`, `reactions_test`, `attacks_test`, `android_test`.
- El módulo corre en `--headless` sin escena (esquiva y mensaje de umbral de posesión).

## Rendimiento (PC, `--headless`, 1200 pasos, mejor de 5)
Antes ~394 ms; después ~391 ms (sin empeoramiento).

## Qué debe probar otra persona
- Poseer un rival al 75 % de vida; ver el mensaje cuando no se puede.
- Cambiar de cuerpo al 40 % de vida del huésped.
- Con mutaciones: Dominación (90 %), Camuflaje al esquivar, Distorsión temporal al poseer, Cuerpo explosivo y Simbiosis al abandonar, Infección múltiple (aliado).
- Esquiva (Shift) y su recarga.
- APK en teléfono.

## Aceptación
_(pendiente: fecha, quién probó, dispositivo)_
