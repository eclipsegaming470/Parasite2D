---
name: manage-versions
description: Verifica, registra y actualiza versiones de lenguaje, framework y dependencias sin duplicarlas. Úsalo al añadir o actualizar una dependencia o al pedir "última versión".
---

# manage-versions

## Pasos
1. Busca la versión estable actual en la web o Context7; distingue estable de preview/RC y revisa el changelog y la compatibilidad entre piezas del stack.
2. Cámbiala **solo** en el archivo del build.
3. Actualiza `docs/stack.md` (versión, LTS o no, fuente, fecha).
4. Si el cambio es una decisión (salto mayor, cambio de librería), crea un ADR corto con `docs/prompts/new-adr.md`.
5. `grep` de la versión vieja en todo el repo; corrige copias o, mejor, elimínalas y enlaza a `docs/stack.md`.
6. Corre tests y lint; resume el cambio y los riesgos.

## Anti-patrones
Versiones de memoria, versiones escritas en `AGENTS.md` o docs fuera de `docs/stack.md`, actualizar sin leer el changelog.
