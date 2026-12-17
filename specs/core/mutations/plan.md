# Plan

1. Listar qué variables y funciones de mutaciones usa `main.gd` y las pruebas (la fachada debe cubrirlas).
2. Crear el módulo en `core/` con `RunState` por parámetro; mover funciones sin cambiar su cuerpo.
3. `run.gd` delega; mantener nombres y firmas.
4. Importar y correr las 5 pruebas; comparar un sorteo de tarjetas con semilla fija antes y después.

## Riesgos
- Sorteo aleatorio: fijar la semilla para comparar antes/después.
- `process_mutations` toca enemigos y efectos: puede depender de combate; dejar esa parte en `run.gd` si bloquea y anotarlo para la spec de combate.
- Conflictos de git en `run.gd`: avisar y bajar `develop`.

## Cómo se comprueba
Importación, 5 pruebas, módulo en `--headless`, partida corta con mutaciones y fusiones. Prueba en teléfono: otra persona.
