# Plan

1. Definir los esquemas en `apps/game/data/` (`SpeciesDef`, `PlanetDef`, `MutationDef`), con tipos explícitos. Skill `game-architecture`.
2. Generar los `.tres` con un script puntual a partir de los literales actuales, para no transcribir a mano; revisar una muestra contra el original.
3. Cargar los recursos desde un solo punto (`data/catalog.gd`) que devuelva las listas en el **mismo orden** que hoy.
4. Sustituir en `run.gd` y `mutations.gd` los literales por ese catálogo; mantener las firmas que usa `main.gd`.
5. Verificar con Godot abierto en el proyecto y las 5 pruebas; comparar a mano nombres y valores de un planeta.

## Riesgos
- Orden de índices: guardados y arte dependen de él. Mitigación: el catálogo conserva el orden y se compara antes/después.
- Conflictos de git en `run.gd`: avisar al equipo y bajar `develop` antes de empezar.
- Rutas `res://` y `.uid` de los recursos: crearlos desde el editor o con Godot, versionar los `.uid`.
- Coste en el arranque al cargar muchos `.tres`: medir el tiempo de carga; son pocas decenas, se espera irrelevante.

## Cómo se comprueba
Compilación (importación sin errores), pruebas existentes, y una partida corta por planeta comparando contra la rama anterior. La prueba en teléfono la hace otra persona.
