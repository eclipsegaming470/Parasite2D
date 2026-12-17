# Verificación

## Quien implementó (2026-12-16, Claude Code, Godot 4.8, Windows)
- Nuevo `apps/game/view/field_view.gd` (`RefCounted`): `field_view`, `mutation_view`, `draw_zones`, `landmark`, `indicator`, `spell_view`, `creature`, `shard`, `state_view` y `fall_view`, movidos desde `main.gd` (de 719 a ~337 líneas). Dibuja sobre el lienzo (`cv = main`); `main._draw` llama a `field_view.field_view()`. `main.gd` conserva el ciclo de vida, la entrada, los botones y las primitivas de dibujo.
- Importación sin errores. Pasan las 5 pruebas.
- **Capturas** (`screens.gd`, 18 pantallas, con los 4 planetas): base y después generadas seguidas con el mismo ratón, diferencia media 0,07 (ruido 0,07).
- **Rendimiento:**
  - Dibujado (`drawbench.gd`, ventana real, 120 fotogramas por planeta, 26 enemigos): antes 17,9 / 18,4 / 20,3 ms; después 18,0 / 18,6 / 18,5 ms (planetas 1 / 2 / 3). Sin cambio apreciable; el límite de la prueba en este PC ronda 18 ms.
  - Banco de reglas `--headless`: 392 ms (antes ~389). Misma firma de estado.
- Revisión de `android-performance-reviewer` (lectura estática): sin regresiones de coste por fotograma; aplicado lo que sugirió (`stars` en variable local y `BASE` como constante de la vista). Lo caro que ya existía (ordenar capas con lambda, espirales de `draw_zones`) no cambia.
- Fallo encontrado y corregido: el prefijado convirtió `func draw_zones` en `func cv.draw_zones`.
- El error de consola "Invalid polygon data, triangulation failed" ya existía antes de la migración: `shard` dibujaba un triángulo sin área cuando `k` llega a 0 al final de la caída. Corregido con una guarda en `shard` (no cambia lo que se ve).

## Qué debe probar otra persona
Jugar un planeta de cada tipo y una partida infinita: criaturas y animaciones de ataque (zarpazo, escupitajo, rayo, misil, fuego, hielo, ácido), hechizos, caídas, zonas, marcadores (semilla, órganos), indicadores de élite y ladrón, y posesión. **En teléfono: fotogramas con una oleada grande**; es lo único que no se puede medir aquí.

## Aceptación
_(pendiente: fecha, quién probó, dispositivo)_
