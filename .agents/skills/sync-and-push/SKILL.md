---
name: sync-and-push
description: Sube los cambios locales al remoto de forma segura, pensada para quien no domina git. Úsalo cuando el usuario diga "sube los cambios", "sincroniza" o "haz push". No subas nada sin que lo pida.
---

# sync-and-push

Objetivo: que subir cambios nunca pierda trabajo ni dañe lo de otros. Ejecuta tú los comandos y explica al usuario en lenguaje simple.

## Pasos
1. `git status`. Si hay cambios sin commitear, propón y haz un commit convencional con el módulo como scope (`feat(enemies): wave spawner`).
2. `git fetch`. Si el remoto no tiene commits nuevos, salta al paso 6. Anota el commit local (`git rev-parse HEAD`).
3. **Respaldo solo si hay riesgo:** no crees ramas de respaldo por rutina. Si el cambio es grande y puede haber conflicto (los mismos archivos cambiaron en local y en remoto, sobre todo binarios, escenas o recursos de Godot), explícalo y **pregunta** antes de integrar si quiere un respaldo (`git branch backup/<usuario>-<AAAAMMDD-HHMM>`). En los demás casos sigue sin crearlo.
4. Integra con **merge**, no rebase (no reescribe commits): `git merge -X theirs origin/<rama>`. En los conflictos gana la versión del remoto y se conservan los cambios locales que no chocan.
5. Lo que `-X theirs` no resuelva (binarios, escenas o recursos de Godot, archivo borrado en un lado): `git checkout --theirs <archivo>` y deja la versión del remoto. Luego **informa al usuario** qué archivos tuvieron conflicto y qué cambios suyos quedaron fuera (`git diff <commit local anotado> HEAD -- <archivos>`), y que puede recuperarlos de ese commit.
6. Comprueba según `AGENTS.md` (definición de terminado). Si el merge tocó `apps/game`, corre las pruebas de Godot de `apps/game/AGENTS.md`; los cambios solo de documentación no lo necesitan. Si algo falla por la integración, **no subas**: muestra el error. Si el merge tocó `.tscn`, `.tres`, `.res` o `project.godot`, avisa que conviene abrir el proyecto y revisar las escenas afectadas.
7. `git push` (a la rama compartida; si el equipo usa PR, sube `feat/<módulo>-<slug>` y abre el PR). Si el remoto rechaza porque cambió otra vez, repite desde el paso 2.
8. Resume: commits subidos, archivos con conflicto, qué se descartó y el commit local anterior; si se creó un respaldo, su nombre. No lo borres sin avisar.

## Reglas
- Nunca `push --force` ni `--force-with-lease`. Nunca subas sin que el usuario lo pida.
- Nunca descartes lo del remoto sin preguntar antes.
- Si algo no está claro (rama equivocada, remoto sin acceso, historial raro), detente y pregunta.
- Proteger la rama principal es un ajuste del host del repo que el usuario debe activar.
