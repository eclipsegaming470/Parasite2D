# PARASITE

Juego de acción 2.5D en Godot para Android. Controla al parásito, esquiva ataques y salta sobre los enemigos para tomar el control de sus cuerpos.

## Ejecutar el proyecto

1. Clona el repositorio con `git clone https://github.com/eclipsegaming470/Parasite2D.git`.
2. Abre [project.godot](project.godot) en Godot 4.5.1 y espera a que termine la importación.
3. Pulsa F5. Para ver los controles móviles desde la raíz del proyecto, ejecuta `godot -- --touch-ui` con Godot en el PATH.

## Desarrollo

- [Escena principal](main.tscn) e [interfaz y controles](main.gd)
- [Lógica de la partida](run.gd), [audio](sound.gd) y [fondo](space.gdshader)
- [Recursos del juego](art/) y [herramientas de animación](sprite_source/). Los recursos ya están generados.
- [Guía de compilación para Android](ANDROID.md) y [perfiles de exportación](export_presets.cfg)

Después de importar los recursos, ejecuta las pruebas desde la raíz con Godot 4.5.1. La prueba de controles necesita una ventana gráfica.

```sh
godot --headless --script .ohmygame/gait_check.gd
godot --script .ohmygame/android_test.gd
```

Las compilaciones se guardan en la carpeta local de entregas. Mantén las claves de firma y sus contraseñas fuera del repositorio.
