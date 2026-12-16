# Estado

**Etapa activa:** migración a la estructura asistida por IA, en `develop`.

## Pendiente de la migración
- Probar el APK de Godot 4.8 en un teléfono Android.
- Que cada miembro instale Godot, JDK 17 y el SDK de `docs/stack.md`.
- `.ohmygame/attacks_test.gd` falla a veces (línea 81, efectos que no han expirado), en 4.5.1 y en 4.8.

## Decisiones abiertas
- Diseño de las armas ([design/weapons.md](design/weapons.md)).
- Qué se hereda del PARASITE de Unity ([design/heritage.md](design/heritage.md)): revisión del equipo.
- Cuenta de Google Play: personal u organización, y fecha.
- Identificador definitivo de la app (propuesto `com.hunte.parasite`); no se puede cambiar tras publicar.
- Dividir `run.gd` y `main.gd` (spec propia).
