# Plan

1. Inventariar todas las claves que lee y escribe `profile` en `run.gd` y `main.gd` (`main.gd` lo usa en la pantalla de archivo).
2. Crear el servicio con esas operaciones y las mismas claves.
3. `run.gd` y `main.gd` lo usan; mantener `profile` en la fachada si `main.gd` lo lee directo.
4. Probar con un `parasite.cfg` copiado de la versión anterior.

## Riesgos
- Perder progreso de jugadores: copia del `.cfg` antes de probar.
- Decidir si es autoload o se pasa por parámetro: `game-architecture` prefiere pocos autoloads; pasar por parámetro salvo que haga falta.

## Cómo se comprueba
Importación, 5 pruebas, `.cfg` anterior cargado en el juego, partida que lo modifica y reabre. Teléfono: otra persona.
