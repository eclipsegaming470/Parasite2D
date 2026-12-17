# Plan

1. Marcar qué funciones son de posesión y cuáles de combate (`closest`, `dash`, `host_attack` pueden compartirse).
2. Mover a `core/` con `RunState`; las que se comparten quedan en `run.gd` hasta la spec de combate.
3. Fachada; importar y correr las 5 pruebas.
4. Comparar a mano una posesión y una expulsión (vida, duración, mutaciones activas).

## Riesgos
- Fronteras difusas con combate y mutaciones (Dominación, Usurpador, Muda de piel): anotar lo que no se mueva.
- Conflictos en `run.gd`: avisar y bajar `develop`.

## Cómo se comprueba
Importación, 5 pruebas, módulo en `--headless`, partida corta con varias posesiones. Teléfono: otra persona.
