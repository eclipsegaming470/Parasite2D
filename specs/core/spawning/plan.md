# Plan

1. Separar geometría del mundo (toro de 52 unidades) de la aparición; la proyección 2.5D es de vista y se queda para `view/`.
2. Mover `start`, `spawn`, `drop`, `danger`, `tick` a `core/` con `RunState` y `data/`.
3. Fachada; importar y correr las 5 pruebas.
4. Comparar con semilla fija los enemigos y decorado iniciales de cada planeta y la primera oleada infinita.

## Riesgos
- `start()` reasigna casi todo el estado: coordinar con `RunState` de la spec 1.
- Aleatoriedad: fijar la semilla en la comparación.
- Conflictos en `run.gd`: avisar y bajar `develop`.

## Cómo se comprueba
Importación, 5 pruebas, `--headless`, una partida por planeta y una infinita. Teléfono: otra persona.
