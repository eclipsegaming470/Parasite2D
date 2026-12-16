---
name: android-build
description: Compilar el APK o AAB de PARASITE, probar controles táctiles y medir rendimiento en Android. Úsalo al exportar, instalar en un teléfono o preparar una publicación.
---

# android-build

- Procedimiento y requisitos: [apps/game/ANDROID.md](../../../apps/game/ANDROID.md); versiones: [docs/stack.md](../../../docs/stack.md).
- Compila desde `apps/game` con `.\build-android.ps1 -Format APK`.
- Instala como actualización (`adb install -r <apk>`) para conservar datos; solo si hay un teléfono autorizado. Si no, dilo.
- Comprueba en el teléfono: horizontal, safe area, joystick y botones, audio tras pausar, FPS en oleadas grandes. Lo no probado se declara no probado.
- Claves de firma y contraseñas fuera del repo. No cambies `package/unique_name` ni publiques sin autorización; aumenta `version/code` en cada entrega a Play.
