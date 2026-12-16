# PARASITE

Juego de acción 2.5D en Godot para Android. Controla al parásito, esquiva ataques y salta sobre los enemigos para tomar el control de sus cuerpos.

## Ejecutar el proyecto

1. Clona el repositorio con `git clone https://github.com/eclipsegaming470/Parasite2D.git`.
2. Abre [project.godot](project.godot) en Godot 4.5.1 y espera a que termine la importación.
3. Pulsa F5. Para ver los controles móviles desde la raíz del proyecto, ejecuta `godot -- --touch-ui` con Godot en el PATH.

## Mutaciones

Al subir de nivel, toca la tarjeta o pulsa 1, 2 o 3. Cada oferta evita duplicados y excluye las mejoras al máximo. Festín es consumible y se puede volver a elegir. El primer sorteo, con todas las rarezas disponibles, asigna un 45 % a común, 30 % a inusual, 15 % a rara, 8 % a épica y 2 % a legendaria. Los pesos se redistribuyen al agotarse categorías.

Hay 32 mutaciones y seis fusiones automáticas por partida. Consulta las parejas y los efectos en **Pausa → Fusiones**. Los enemigos de élite se distinguen por el aro dorado y se pueden poseer durante 8 segundos con Usurpador cuando les queda un 40 % de vida o menos.

Las ilustraciones siguen el estilo **low poly** de los sprites del juego. Usa siluetas claras, facetas triangulares amplias y sombras planas. Para el parásito, toma como referencia el [sprite principal](art/hero.png) con su caparazón marfil, ojos ámbar y tentáculos morados.

El [catálogo](mutations.gd) sigue el orden de las láminas [1–16](art/mutations0.png) y [17–32](art/mutations1.png). Cada una tiene cuatro filas y cuatro columnas, de izquierda a derecha y de arriba abajo. Conserva los índices y comprueba la legibilidad a 206 px en las tarjetas y a 65 px en las fusiones.

## Desarrollo

- [Escena principal](main.tscn) e [interfaz y controles](main.gd)
- [Lógica de la partida](run.gd), [audio](sound.gd) y [fondo](space.gdshader)
- [Recursos del juego](art/) y [herramientas de animación](sprite_source/). Los recursos ya están generados.
- [Guía de compilación para Android](ANDROID.md) y [perfiles de exportación](export_presets.cfg)

Después de importar los recursos, ejecuta las pruebas desde la raíz con Godot 4.5.1. La prueba de controles necesita una ventana gráfica.

```sh
godot --headless --script .ohmygame/gait_check.gd
godot --script .ohmygame/android_test.gd
godot --script .ohmygame/mutations_test.gd
```

Las compilaciones se guardan en la carpeta local de entregas. Mantén las claves de firma y sus contraseñas fuera del repositorio.
