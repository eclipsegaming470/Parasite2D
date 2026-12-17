# Verificación

## Quien implementó (2026-12-16, Claude Code, Godot 4.8, Windows)
- Foto de `planets`, `species`, `lives`, `missions`, `goals`, `props`, `cards`, `CARDS`, `RARITY`, `TINT`, `WEIGHTS` antes y después del cambio: archivos **idénticos byte a byte** (5831 bytes).
- `godot --headless --import` sin errores.
- Pasan: `gait_check`, `mutations_test`, `reactions_test`, `attacks_test`, `android_test` (esta vez `attacks_test` no falló).
- `run.gd` y `mutations.gd` ya no contienen literales de contenido; leen `data/catalog.gd`.
- Índices y guardado (`user://parasite.cfg`) no se tocaron; el orden de los `.tres` es el de los literales.

## Qué debe probar otra persona
- Una partida corta en cada planeta: nombres, vidas, misiones, metas, decorado y tarjetas de mutación iguales que en `main`.
- Cargar una partida guardada anterior.
- APK de Godot 4.8 en un teléfono (el arranque carga ~60 recursos pequeños; comprobar que no se nota).

## Aceptación
_(pendiente: fecha, quién probó, dispositivo)_
