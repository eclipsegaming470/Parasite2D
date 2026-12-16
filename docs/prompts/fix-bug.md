# Corregir un bug

Bug: {{descripción}}. Pasos para reproducir: {{pasos}}. Esperado: {{esperado}}. Actual: {{actual}}.
1. Reprodúcelo con un test que falle; si no puedes, dilo.
2. Encuentra la causa raíz; no tapes el síntoma.
3. Corrige con el cambio mínimo y confirma que el test pasa.

**Verifica:** sin regresiones; tests y lint en verde.
**Entrega:** causa raíz en una línea, corrección, test de regresión. Si la causa es una decisión de diseño, abre un ADR con `docs/prompts/new-adr.md`.
