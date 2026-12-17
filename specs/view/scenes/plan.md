# Plan

1. Al empezar, partir esta spec en 2–3 y decidir el orden con `project-interview`.
2. Sacar primero lo más aislado (menús y modales), luego el HUD, por último el campo, que es lo más caliente.
3. Tomar capturas de cada pantalla antes de tocar (las pruebas ya generan algunas en `.ohmygame/`) y compararlas después.
4. Revisión con `art-ux-reviewer` y `android-performance-reviewer`.

## Riesgos
- Mover dibujado a nodos puede costar más en móvil que `_draw`: medir y mantener `_draw` donde convenga.
- Los botones se identifican por `id` y se resuelven en `act`: conservar ese contrato.
- Cambios visuales sutiles (fuentes, orden de capas): comparar capturas.

## Cómo se comprueba
Importación, 5 pruebas, capturas antes/después, controles táctiles y fotogramas en el teléfono (otra persona).
