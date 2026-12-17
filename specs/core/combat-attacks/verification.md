# Verificación

## Quien implementó (2026-12-16, Claude Code, Godot 4.8, Windows)
- `core/attack_system.gd` (`AttackSystem`): disparos, barrido, explosión, rayo, perforación, ataques del huésped y de la memoria, ataques especiales y efectos pasivos de las mutaciones (`process_mutations`: aliados, misiles, zonas).
- `core/enemy_system.gd` (`EnemySystem`): movimiento y comportamiento de los enemigos, elección del rival a poseer, hechizos, cargas, avisos de zona (`danger`) y rotura de marcas (`smash`).
- Ambos reciben `RunState` y usan `CombatSystem` para el daño y para emitir efectos y sonido; sin nodos, dibujado ni audio.
- `run.gd` conserva las mismas funciones como fachada y su `combat(dt)` queda en cinco líneas (enemigos → ataques); `show_volley` se queda en `run.gd` por ser solo visual y se invoca por señal. `main.gd` y las pruebas no se tocaron.
- `SPELL` pasa a `core/palette.gd` y `run.gd` lo reexporta. `tick` (que lee `Input`) se queda en `run.gd` hasta la spec `run-composition`.
- La distancia sobre el toro sigue duplicada (`run.gd`, `CombatSystem`, `PossessionSystem`); se unifica en la spec `spawning`.
- Importación sin errores. Pasan: `gait_check`, `mutations_test`, `reactions_test`, `attacks_test`, `android_test`.
- **Comparación antes/después:** con la misma semilla y 1200 pasos, la firma de enemigos (posiciones y vida), efectos, hechizos, avisos y piezas es idéntica a la de la versión anterior.
- Los módulos corren en `--headless` sin escena.

## Rendimiento (PC, `--headless`, 1200 pasos, mejor de 5)
Antes ~395 ms; después ~380 ms (sin empeoramiento).

## Qué debe probar otra persona
- Cada planeta: enemigos que se acercan, lanzan hechizos, cargan y avisan con zonas; esquivar hechizos con la esquiva.
- Jefes de los cuatro mundos: ataques, avisos, rotura de pilares en el glaciar.
- Ráfagas y mutaciones activas: Espinas, Ácido, Tentáculos, Bioelectricidad, Láser ocular, Misiles orgánicos, Enjambre, Agujero biológico, Duplicación celular, Infección múltiple.
- Ataques del huésped y eco de Memoria genética.
- APK en teléfono: fotogramas con muchos enemigos y efectos.

## Aceptación
_(pendiente: fecha, quién probó, dispositivo)_
