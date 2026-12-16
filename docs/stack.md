# Stack

Verificado el 2026-12-16.

| Pieza | En el proyecto hoy | Objetivo | Fuente |
|---|---|---|---|
| Godot (GDScript, Compatibility) | 4.5.1 (`project.godot` declara la característica 4.3) | 4.8 estable (10-12-2026) | [release](https://github.com/godotengine/godot/releases/tag/4.8-stable) |
| JDK | 17 | 17 | [config.gradle 4.8](https://github.com/godotengine/godot/blob/4.8-stable/platform/android/java/app/config.gradle) |
| Android target / min SDK | 36 / 24 | 36 / 24 | ídem · [Google Play](https://support.google.com/googleplay/android-developer/answer/11926878) |
| Build Tools | 36.0.0 | 36.1.0 | config.gradle 4.8 |
| Node + `@resvg/resvg-js` (solo regenerar arte) | 2.6.2 | sin cambios | `apps/game/README.md` |

Los 4 usan exactamente la misma versión de Godot.
