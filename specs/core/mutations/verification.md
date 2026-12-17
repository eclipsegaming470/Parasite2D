# Verificación

## Quien implementó (2026-12-16, Claude Code, Godot 4.8, Windows)
- `core/mutation_system.gd` (`MutationSystem`, `RefCounted`) recibe `RunState` y contiene: `upgrade`, `update_previews`, `decline`, `refresh_stats`, `grant`, `choose`, `buy`, `swarm_size`, `brood_point`, `clone_point`. Sin nodos, dibujado ni audio.
- Lo que la vista debe mostrar u oír sale por señales: `sound_requested`, `message_requested`, `fusion_unlocked`; `run.gd` las conecta a `sound.play`, `say` y `effect`.
- `run.gd` conserva las mismas funciones como fachada de una línea; `main.gd` y las pruebas no se tocaron.
- `process_mutations` **se quedó en `run.gd`**: depende de `damage`, `blast`, `closest`, `apply_state` y `status_tick` (combate). Pasa en la spec `combat`.
- `mutations.gd` (datos estáticos, `modifiers`, `draw`) no cambió de sitio ni de firma.
- Importación sin errores. Pasan: `gait_check`, `mutations_test`, `reactions_test`, `attacks_test`, `android_test`.
- El módulo corre en `--headless` sin escena: oferta, elección, mejora y rechazo se ejecutan.

## Rendimiento (PC, `--headless`, 1200 pasos, mejor de 5)
Antes ~410–420 ms; después ~394 ms (sin empeoramiento).

## Qué debe probar otra persona
- Partida corta: aparecen 3 mutaciones, se elige una, se rechaza otra (+15 de biomasa), se compran órganos con biomasa.
- Obtener una fusión: aparece el estallido dorado, el mensaje y el sonido.
- Clon y enjambre (Duplicación celular, Enjambre) se dibujan en su sitio.
- APK en teléfono.

## Aceptación
_(pendiente: fecha, quién probó, dispositivo)_
