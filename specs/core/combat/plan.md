# Plan

1. Separar lo que dibuja (`show_volley`, parte de `death_view`) de lo que calcula; lo visual se queda para la spec de `view/`.
2. Mover por bloques: daño y estados → reacciones y combo → ataques y proyectiles → bucle `combat`. Un commit intermedio por bloque dentro de la spec si ayuda a revisar.
3. Fachada; importar y correr las 5 pruebas tras cada bloque.
4. Comparar daños con semilla fija en una situación fija (host, estados, reacción).

## Riesgos
- Es el código más caliente por fotograma (`combat`, `tick`): medir antes/después; evitar asignaciones nuevas por fotograma.
- Mezcla de lógica y efectos visuales en las mismas funciones: puede obligar a emitir señales para la vista.
- `attacks_test` es intermitente (línea 81): no confundirlo con una regresión.
- Conflictos en `run.gd`: avisar y bajar `develop`.

## Cómo se comprueba
Importación, 5 pruebas, módulos en `--headless`, partida con varias reacciones. Fotogramas en el teléfono: otra persona.
