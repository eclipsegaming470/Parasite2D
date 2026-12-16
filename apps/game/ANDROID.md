# PARASITE para Android

Versión 0.3.2, código 6. Godot 4.5.1 con renderizador de compatibilidad, Java 17, Android SDK 36, Build Tools 36.0.0 y Gradle 8.11.1. La aplicación apunta a API 36 y acepta dispositivos con API 24 o superior y OpenGL ES 3.0. El límite configurado para Android es de 60 FPS. El rendimiento real depende del dispositivo.

## Compilar en Windows

Abre el proyecto con Godot 4.5.1 para importar los recursos. Instala las plantillas oficiales de esa versión y configura las rutas de Java 17 y Android SDK en los ajustes del editor. En el equipo de desarrollo ya están configuradas. El script prepara la plantilla Gradle y ajusta las versiones para Android 36. La primera compilación necesita acceso a Internet.

Desde la raíz del proyecto en PowerShell ejecuta el comando para el paquete que quieras generar.

```powershell
.\build-android.ps1 -Format APK
.\build-android.ps1 -Format AAB
```

El script admite también los parámetros -Godot, -Jdk y -Sdk si cambian las ubicaciones. Usa las mismas rutas que en el editor.

## Paquetes

- Android APK genera releases/PARASITE-test.apk con firma de depuración para ARM de 32 y 64 bits y x86_64. Su identificador es com.hunte.parasite.test.
- Android AAB genera releases/PARASITE-unsigned.aab de lanzamiento para ARM de 32 y 64 bits. El identificador propuesto es com.hunte.parasite. El paquete de pruebas y el de lanzamiento mantienen sus propios datos.
- Antes de la primera publicación confirma el identificador. Firma el AAB con la clave de subida de tu cuenta mediante jarsigner o configura la firma de lanzamiento en Godot y habilita package/signed en el perfil AAB. Mantén la clave y sus contraseñas fuera del proyecto y de la copia de código. Aumenta version/code en cada actualización de Google Play.

## Controles y comprobaciones

En horizontal, arrastra a la izquierda para moverte y toca ESQUIVAR o POSEER con el otro pulgar. Atrás pausa o regresa según la pantalla. Al pasar a segundo plano se guardan el archivo de especies, los récords registrados y la opción de sonido. La expedición en curso se pausa en memoria, sin restauración si Android cierra el proceso.

Prueba en un teléfono la rotación horizontal, la zona de cámara, el audio tras varias pausas y el rendimiento en oleadas grandes antes de distribuirlo.
