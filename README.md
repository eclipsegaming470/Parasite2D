# PARASITE

Juego de acción 2.5D en Godot para Android. Controla al parásito, esquiva ataques y salta sobre los enemigos para tomar el control de sus cuerpos.

## Ejecutar el proyecto

1. Clona el repositorio con `git clone https://github.com/eclipsegaming470/Parasite2D.git`.
2. Abre [project.godot](project.godot) en Godot 4.5.1 y espera a que termine la importación.
3. Pulsa F5. Para ver los controles móviles desde la raíz del proyecto, ejecuta `godot -- --touch-ui` con Godot en el PATH.

## Mutaciones

Al subir de nivel, toca la tarjeta o pulsa 1, 2 o 3. Cada oferta evita duplicados y excluye las mejoras al máximo. Festín es consumible y se puede volver a elegir. El primer sorteo, con todas las rarezas disponibles, asigna un 45 % a común, 30 % a inusual, 15 % a rara, 8 % a épica y 2 % a legendaria. Los pesos se redistribuyen al agotarse categorías.

Hay 32 mutaciones y seis fusiones automáticas por partida. Consulta las parejas y los efectos en **Pausa → Fusiones**. Los enemigos de élite se distinguen por el aro dorado y se pueden poseer durante 8 segundos con Usurpador cuando les queda un 40 % de vida o menos.

Cada tarjeta tiene un beneficio y un sacrificio. La flecha muestra el valor actual y el que tendrás al elegirla. La tecla 0 o el botón Rechazar permiten recibir 15 de biomasa. Festín consume hasta 4 PV y conserva al menos 1 PV. Las fusiones reducen a la mitad las penalizaciones de ambas cartas en todos sus niveles. La vida máxima nunca baja de 12 PV, la velocidad conserva un 60 % del valor base y la reducción de daño se limita al 70 %.

Desde Pausa se pueden consultar Estadísticas y Reacciones. El ajuste de impacto regula la pausa breve y el movimiento de cámara. Las bajas consecutivas en un plazo de cuatro segundos aumentan los puntos y otorgan biomasa al alcanzar 5, 10, 20, 35 y 50 bajas. Cada octavo impacto de los disparos del parásito es crítico.

| Estado | Cómo aplicarlo | Efecto |
|---|---|---|
| Veneno | Esporas tóxicas | Daño periódico |
| Hemorragia | Golpes con Hemorragia | Sangrado durante 4 s |
| Electricidad | Bioelectricidad | Interrumpe a enemigos menores |
| Fuego | Láser ocular, Misiles o Cuerpo explosivo | Quemaduras |
| Hielo | Esquivar con Camuflaje o poseer con Distorsión | Reduce la velocidad |
| Infección | Simbiosis o Enjambre | Facilita la posesión y permite que nazcan larvas aliadas |
| Corrosión | Ácido | El objetivo recibe un 20 % más de daño |
| Debilidad | Agujero biológico | Reduce el daño de contacto y proyectiles |
| Mutación | Evolución inestable | Movimiento errático |

Las ilustraciones siguen el estilo **low poly** de los sprites del juego. Usa siluetas claras, facetas triangulares amplias y sombras planas. Para el parásito, toma como referencia el [sprite principal](art/hero.png) con su caparazón marfil, ojos ámbar y tentáculos morados.

El [catálogo](mutations.gd) sigue el orden de las láminas [1–16](art/mutations0.png) y [17–32](art/mutations1.png). Cada una tiene cuatro filas y cuatro columnas, de izquierda a derecha y de arriba abajo. Conserva los índices y comprueba la legibilidad a 206 px en las tarjetas y a 65 px en las fusiones.

## Animaciones de ataque

Las tarjetas de Espinas, Tentáculos, Ácido, Cadencia y Misiles orgánicos alternan la ilustración con una demostración automática. La partida permanece en pausa durante la elección. Los efectos de [combate y demostración](attack_art.gd) comparten cuatro láminas PNG transparentes. La trayectoria es visual y el daño directo se resuelve al disparar.

El juego utiliza los PNG ya generados. Para regenerarlos se necesita Node.js con `@resvg/resvg-js@2.6.2` accesible desde el [generador](sprite_source/attacks.cjs). Ejecuta `node sprite_source/attacks.cjs` desde la raíz e importa de nuevo en Godot.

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
godot --script .ohmygame/reactions_test.gd
godot --script .ohmygame/attacks_test.gd
```

Las compilaciones se guardan en la carpeta local de entregas. Mantén las claves de firma y sus contraseñas fuera del repositorio.
