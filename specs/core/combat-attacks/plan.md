# Plan

1. Revisar `tick` y `combat` contra el código actual: lo que lee `Input` (movimiento) se queda en `run.gd` hasta la spec de composición; las reglas pasan.
2. Mover por bloques: ataques y proyectiles → movimiento de enemigos → `process_mutations` → bucle `combat`/`tick`. Un commit intermedio por bloque dentro de la spec si ayuda a revisar.
3. Fachada; importar y correr las 5 pruebas tras cada bloque; medir con el banco de 1200 pasos.
4. `closest`, `zone` y la geometría del toro ya están en `CombatSystem`; unificar `rel`/`offset_between` con la de `run.gd` aquí o en `spawning`.

## Riesgos
- Es el código más caliente por fotograma: medir antes y después; evitar asignaciones nuevas por fotograma.
- Mezcla de lógica y efectos visuales en las mismas funciones: más señales hacia la vista.
- `attacks_test` es intermitente (línea 81): no confundirlo con una regresión.
- Conflictos en `run.gd`: avisar y bajar `develop`.

## Cómo se comprueba
Importación, 5 pruebas, módulos en `--headless`, partida con varias reacciones. Fotogramas en el teléfono: otra persona.
