# Plan

1. Clasificar las `var` de `run.gd` (líneas ~21–110) en **estado de juego** (entra en `RunState`) y **vista/servicio** (se queda). Anotar la lista en esta carpeta antes de mover nada.
2. Crear `core/run_state.gd` con las variables tipadas y los mismos valores iniciales.
3. En `run.gd`, `var state := RunState.new()` y, para cada variable movida, un accesor con el mismo nombre que lee y escribe en `state` (fachada).
4. Comprobar que `reset`/`start` reinician el estado como hoy (hoy `start()` reasigna las variables una a una).
5. Importar, correr las 5 pruebas y comparar a mano una partida corta por planeta.
6. Medir el coste de los accesores en el teléfono (otra persona).

## Riesgos
- **Coste de los accesores:** cada lectura/escritura de `hp`, `mobs`... pasa por un getter/setter; en `_process` y `combat` son miles de accesos por fotograma. Mitigación: medir; si pesa, las funciones de `run.gd` usan `state.x` directamente y la fachada queda solo para `main.gd` y las pruebas.
- **Referencias compartidas:** los arrays (`mobs`, `perks`) deben ser el mismo objeto que antes; reasignarlos en `state` y no en la fachada.
- **Conflictos de git en `run.gd`:** avisar al equipo y bajar `develop` antes de empezar.
- **Migración a medias:** la fachada se quita al final de la serie; dejar anotado en `docs/architecture.md`.

## Cómo se comprueba
Importación sin errores, las 5 pruebas, `RunState` instanciable en `--headless`, y una partida corta por planeta comparada con la rama anterior. La prueba en teléfono la hace otra persona.
