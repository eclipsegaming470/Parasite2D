---
status: en-revision
depends_on: []
---
# Posesión (como está implementada en 0.3.2)

Extraído del código; pendiente de prueba humana.

- Poseíble: enemigo común con salud ≤75 % (90 % con Dominación, +12 puntos si está infectado); élites ≤40 % y solo con Usurpador.
- Alcance base 5; se elige el objetivo por distancia y dirección de avance.
- Con huésped, solo se cambia si su caparazón está ≤40 %.
- El caparazón se desgasta con el tiempo; al agotarse se expulsa al parásito con 1,4 s de protección.
- Espera entre posesiones: 0,45 s en campaña, 10 s en supervivencia.
- El daño recae en el huésped; la partida acaba cuando muere el parásito.
