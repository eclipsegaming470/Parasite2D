---
status: en-revision
depends_on: [spawning]
blocks: [run-composition]
---

# Guardado a services/

Paso 2f de la migración de [arquitectura por capas](../../../docs/adr/2026-12-16-arquitectura-por-capas.md). Refactor: **el juego se comporta igual** y el archivo de guardado **no cambia de formato**.

## Objetivo
Sacar de `run.gd` el acceso a `user://parasite.cfg` a un servicio propio en `services/`, para aislarlo detrás de una interfaz pequeña.

## Alcance
- Desde `run.gd`: `record`, `save`, y el uso de `profile` (`ConfigFile`).
- Un servicio con operaciones de lectura y escritura por planeta e índice; mismas claves (`data`, `<k>best`, `<k>won`...).
- Fachada en `run.gd`.

## Criterios de aceptación
- **Given** el juego tras el cambio, **When** se juega un planeta completo, **Then** el comportamiento es idéntico al actual.
- **Given** las 5 pruebas de `apps/game/AGENTS.md`, **When** se ejecutan, **Then** pasan igual que antes (salvo la intermitencia conocida de `attacks_test`).
- **Given** una partida guardada anterior, **When** se carga, **Then** funciona sin migrar nada (se conserva el orden de los índices).
- **Given** un `parasite.cfg` creado con la versión anterior, **When** se abre el juego, **Then** conserva récords, completados y desbloqueos.
- **Given** el servicio, **When** se prueba con un archivo temporal, **Then** lee y escribe las mismas claves que antes.

## Fuera de alcance
Cambiar el formato, la ruta o las claves del guardado, añadir red, nube o cuentas (exige decisión y revisión de Google Play).
