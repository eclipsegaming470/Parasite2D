# Estado

**Etapa activa:** migración a la estructura asistida por IA, en `develop`.

## Pendiente de la migración
- Instalar herramientas y comprobar en Godot 4.5.1 que el juego abre y pasa las pruebas tras moverlo.
- Actualizar a Godot 4.8 en un commit aparte y ajustar `build-android.ps1`.
- Probar en un teléfono Android.

## Decisiones abiertas
- Diseño de las armas ([design/weapons.md](design/weapons.md)).
- Qué se hereda del PARASITE de Unity ([design/heritage.md](design/heritage.md)): revisión del equipo.
- Cuenta de Google Play: personal u organización, y fecha.
- Identificador definitivo de la app (propuesto `com.hunte.parasite`); no se puede cambiar tras publicar.
- Dividir `run.gd` y `main.gd` (spec propia).
