# Plan

1. Contar las referencias heredadas en `main.gd` (~1000 líneas) y agruparlas.
2. Introducir la partida (`var game`) y migrar por bloques de pantallas (inicio, selección, juego, mejoras, modales), probando entre bloques.
3. Actualizar las pruebas al final de cada bloque.
4. Quitar la fachada y `run.gd` cuando nada lo use.

## Riesgos
- Es el cambio más ancho en `main.gd`; mayor riesgo de conflictos de git: coordinar con el equipo y bajar `develop` antes.
- `_draw` y `_process` acceden al estado miles de veces por fotograma: medir.
- Entrada táctil y botones por `id` (`act`, `_input`): probar en teléfono.

## Cómo se comprueba
Importación, 5 pruebas actualizadas, partida por planeta, controles táctiles y fotogramas en el teléfono (otra persona).
