# Plan

1. Fijar las capturas de antes con `screens.gd` (menús, planetas, modales, tarjetas, táctil) y medir el ruido entre dos ejecuciones del mismo código.
2. Crear el script de `view/` con el constructor que recibe el lienzo y expone `state` y `game`; mover las funciones tal cual.
3. En las funciones movidas, prefijar con el lienzo (`c.`) las primitivas, variables de `main.gd` y llamadas `draw_*`; `self` pasa a `c`.
4. `main._draw` y las demás funciones llaman al script nuevo; borrar las funciones de `main.gd`.
5. Importar, correr las 5 pruebas, regenerar capturas y compararlas, medir el banco.

## Riesgos
- Errores solo en tiempo de ejecución en pantallas que las pruebas no recorren: por eso `screens.gd` recorre todas.
- Un nombre local que coincida con uno de `main.gd` y se prefije por error: revisar con `grep` antes de transformar.
- Conflictos de git en `main.gd`: avisar y bajar `develop` antes de empezar.

## Cómo se comprueba
Importación, 5 pruebas, capturas antes/después (diferencia media ≈ ruido), banco de rendimiento. Teléfono: otra persona.
