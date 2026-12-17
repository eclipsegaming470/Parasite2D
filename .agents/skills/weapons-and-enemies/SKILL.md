---
name: weapons-and-enemies
description: Diseñar y añadir armas, enemigos, ataques y mutaciones en PARASITE sin romper los índices existentes. Úsalo al crear contenido jugable nuevo.
---

# weapons-and-enemies

1. Las armas aún no existen: su diseño se define en `docs/design/weapons.md` (skill `design-session`) antes de programarlas.
2. Todo ataque enemigo se anticipa (aviso visual antes del daño) y se lee sobre fondos coloridos sin depender solo del color.
3. Especies, vidas, ataques y atlas de arte se indexan por planeta y posición en los recursos de `apps/game/data/` (`planets/`, `species/`, `mutations/`), cargados por `data/catalog.gd`. Añade al final.
4. Arte nuevo en `apps/game/art/`, coherente con el estilo low poly 2.5D; registra el origen (herramienta y modelo) y confirma que se puede usar comercialmente.
