# Arquitectura por capas pragmática

Estado: aceptado

**Contexto:** `run.gd` (~970 líneas) mezcla reglas, combate, aparición, guardado y efectos; `main.gd` (~1020) hace interfaz, entrada y dibujado y **hereda** de `run.gd`. Las entidades son diccionarios sin tipo y los datos se enlazan por índices paralelos. El juego va a crecer (armas, enemigos, mutaciones) y lo mantienen 4 personas asistidas por IA que no dominan Godot.
**Opciones:**
- Dejarlo como está: simple hoy, cada arma nueva toca `run.gd` en varios sitios y los conflictos de git se concentran en dos archivos.
- Clean Architecture clásica (casos de uso, repositorios, inyección): descartada, sobreingeniería en GDScript móvil, más ceremonia que valor.
- Capas pragmáticas `core / data / view / services` con composición, recursos y señales: elegida.

**Decisión:** adoptar las capas descritas en el skill `game-architecture`. Lógica pura en `core/` (sin nodos), datos en `Resource`, vista que usa el estado por composición (no herencia), pocos servicios. Patrones: Strategy, State, Observer, object pool. KISS y YAGNI mandan.
**Consecuencias:**
- El código nuevo sigue las capas desde ya; el existente se migra por specs (datos → `core/` → composición → escenas), sin cambiar comportamiento y con las pruebas actuales en verde.
- Hasta terminar, conviven código antiguo y nuevo; el riesgo es una migración a medias. Cada paso debe dejar el juego jugable.
- Reordenar índices rompe los guardados: la migración conserva el orden actual.
- Conflictos de git durante la migración en `run.gd`/`main.gd`: avisar al equipo antes de cada paso.
