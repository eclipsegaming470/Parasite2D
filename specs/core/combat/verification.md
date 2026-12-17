# Verificación

## Quien implementó (2026-12-16, Claude Code, Godot 4.8, Windows)
- `core/combat_system.gd` (`CombatSystem`, `RefCounted`) recibe `RunState` y contiene daño a enemigos y al jugador, estados alterados, reacciones, combo y puntuación, `closest`, `zone` y las tablas `ELEMENT`, `REACTIONS` y `COMBO_WINDOW`. `core/palette.gd` guarda los cinco colores base que comparten `run.gd` y los módulos.
- Efectos, sonido, mensajes, objetos soltados, conteo de bajas del guardado y fin de partida salen por señales; `run.gd` las conecta a `effect`, `sound.play`, `say`, `drop`, `profile` y `finish`.
- `run.gd` conserva las mismas funciones como fachada de una línea y reexporta `ELEMENT`, `REACTIONS` y `COMBO_WINDOW`; `main.gd` y las pruebas no se tocaron.
- **Partida en dos:** esta spec cubre el bloque de daño. Ataques, proyectiles, movimiento de enemigos, `process_mutations` y el bucle `combat` pasan a la spec nueva `combat-attacks`.
- La distancia sobre el toro está duplicada en el módulo y en `run.gd` (caminos calientes); se unificará en `combat-attacks` o `spawning`.
- Importación sin errores. Pasan: `gait_check`, `mutations_test`, `reactions_test`, `attacks_test`, `android_test`.
- El módulo corre en `--headless` sin escena (combo, multiplicador y daño al jugador).

## Rendimiento (PC, `--headless`, 1200 pasos, mejor de 5)
Antes ~391 ms; después ~395 ms (sin cambio apreciable).

## Qué debe probar otra persona
- Golpear enemigos: números de daño, críticos cada 8 disparos, muerte con efecto y objetos que caen.
- Estados y reacciones (veneno + fuego, hielo + electricidad, ácido + electricidad, sepsis, Quebrantamiento): efecto, daño y mensajes.
- Combo: multiplicador ×1,2 a ×5 y bonus de biomasa en 5/10/20/35/50.
- Recibir daño: escudo (Barrera celular), Muda de piel, daño al huésped antes que a la vida, fin de partida.
- Jefes: «¡Jefe abatido!», Núcleo destruido, piezas de ladrones.
- APK en teléfono: fotogramas con muchos enemigos.

## Aceptación
_(pendiente: fecha, quién probó, dispositivo)_
