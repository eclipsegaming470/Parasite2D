---
status: decidido
depends_on: []
---

# Spec: Supervivencia frenética (oleadas, jefe y presión de horda)

> **Para la IA que implementa:** lee primero `AGENTS.md`, `apps/game/AGENTS.md` y `docs/architecture.md`. Esta spec modifica el modo **Supervivencia** que ya existe (`state.endless`). Trabaja con el skill `spec-driven-development`: crea las specs en `specs/core/survival-*/` según las **entregas** de la sección 4 (una spec y un commit por entrega, en orden), pide mi OK al plan corto antes de escribir código y no declares nada probado sin evidencia. Todas las cifras son **parámetros de prueba** y deben vivir en datos (un `Resource` en `apps/game/data/`), no en `match` ni en constantes sueltas de `run.gd`.

## 1. Cómo funciona hoy (verificado en el código)

| Tema | Hoy | Dónde |
|---|---|---|
| Oleada | `wave = 1 + int(elapsed/60)`; aviso «Oleada N»; el HUD muestra `OLEADA N` y una barra con el minuto | `core/world_system.gd` `update()`, `view/hud_view.gd` |
| Población | Empieza con 60. Objetivo `min(400, 50+10·oleada)`, un enemigo cada 0,44 s a 13 unidades en dirección aleatoria; con jefe vivo, la mitad | `world_system.gd` `populate()`/`update()` |
| Dificultad | Solo la vida común sube `+12 % × (oleada−1+penalización)`. El daño de contacto (`3+i·0,65`) y de proyectiles no escala | `world_system.gd` `spawn()`, `enemy_system.gd` |
| Velocidad | Base por especie `[2,15; 1,22; 1,72; 1,55]` (jefe 2,35) × `(1+min(0,95; t·0,0018))`. El parásito va a `5,35 × mods.speed`: **ningún enemigo lo alcanza nunca** (máx. ≈4,2) | `enemy_system.gd` `step()`, `run.gd` `tick()` |
| Jefe | Cada 5.ª oleada (a los 4:00, 9:00…) con 90 s (`clocks.escape`); al aparecer se eliminan la mitad de los enemigos. Mundo del jefe: `(oleada/5−1) % 3`, **sin tener en cuenta el mapa elegido** | `world_system.gd` |
| Jefe vencido | +500 puntos, +1 cambio de tarjetas (`rerolls`), 15 s sin apariciones (`clocks.rest`), una tarjeta (`xp += need()`) | `combat_system.gd` |
| Jefe que escapa | `penalty += 1` (más vida a la horda) | `world_system.gd` |
| Posesión | Enemigo común ≤75 % de vida; espera de 10 s entre posesiones en Supervivencia; el huésped usa la velocidad del parásito | `possession_system.gd`, `run.gd` `tick()` |
| Puntos | `10 × multiplicador de combo` por baja (ventana de 4 s); +500 por jefe; récord por planeta en la clave `best` | `combat_system.gd`, `run.gd` `finish()` |
| Progreso | XP → 3 mutaciones con beneficio y sacrificio; 5 órganos (Vida, Ataque, Agilidad, Coraza, Simbiosis) que se compran con biomasa (`30 + 15·nivel`, máx. 10) | `mutation_system.gd` |
| Orbes | Las bajas sueltan orbes que **no caducan** | `world_system.gd` `drop()` |

## 2. Objetivo y sensación buscada

Convertir Supervivencia en un modo **frenético y abrumador**: el jugador tiene que estar **matando sin parar** porque, si deja de hacerlo, el mapa se llena. La horda crece cada minuto, más tarde aparecen enemigos que **sí superan** al parásito, y cada 5 minutos llega un jefe con el reloj en contra. Sin final: la partida termina solo cuando muere el parásito. Se compite por **puntos**; el tiempo sobrevivido se muestra en grande.

Emociones por tramo (guía de diseño, se valida jugando):

| Tramo | Emoción | Cómo se logra |
|---|---|---|
| Min 0–2 | Poder y calentamiento | Pocos enemigos lentos; combos fáciles; primeras mutaciones |
| Min 2–4 | Tensión creciente | La horda se duplica y triplica; llegan ráfagas y el primer cerco |
| Min 4–5 | Primer susto | Jefe + los rápidos empiezan a amenazar |
| Tras el jefe | Alivio con botín | 15 s sin apariciones; recoger orbes antes de que caduquen |
| Min 6+ | Angustia y frenesí | Los rápidos alcanzan al parásito; el mapa solo se contiene matando |

## 3. Decisiones ya tomadas

| Tema | Decisión |
|---|---|
| Aviso de la siguiente oleada | **No hay aviso de 10 s.** Solo se muestra el número de oleada (`OLEADA N`, como hoy) |
| Respiro | **Solo tras vencer un jefe** (15 s sin apariciones, ya existente). No hay respiros dentro de cada minuto |
| Velocidad y ataque del huésped | **Siempre son los del parásito.** No hay factor por especie ni «frescura»; el jugador mejora esas estadísticas con órganos y mutaciones. Se mantienen las 10 s entre posesiones |
| Jefe: orden | El 1.º es el del mapa elegido; los siguientes, los demás mapas **en orden ascendente**, y luego se repite con refuerzo. Ejemplo con 3 mapas: elige el 1 → 1, 2, 3; elige el 2 → 2, 1, 3; elige el 3 → 3, 1, 2 |
| Jefe: tiempo | Más de 90 s y proporcional a la dificultad (sección 4, E4) |
| Enemigos rápidos | Deben **superar** la velocidad del parásito en algún momento (sección 4, E1) |
| Cantidad de enemigos | Sube de forma incremental y agresiva; **el rendimiento no limita el diseño** (solo un techo de seguridad para que no se cierre la app) |
| Aparición | No hay protección especial al aparecer: el enemigo daña por contacto como siempre. La distancia de aparición evita el contacto inmediato |
| Órbes de XP | Caducan a los 20 s |
| Récords | Por mapa y por versión de reglas |
| Biomasa y armas | La biomasa seguirá comprando órganos (ya existe). Las **armas** son otra spec (ver sección 6) |

## 4. Entregas (una spec y un commit cada una, en este orden)

Código nuevo en `core/survival_system.gd` (reglas puras, sin nodos) y datos en `data/survival_balance.gd` + `data/survival.tres` (un `Resource`). `world_system.gd`, `enemy_system.gd` y `combat_system.gd` solo consultan ese sistema; **no añadas reglas a `run.gd` ni a `main.gd`**. Campaña no cambia: toda regla nueva se activa con `state.endless`.

### E1. Horda, dificultad y velocidad (`specs/core/survival-pacing`)

**Qué cambia**
1. **Calendario por turnos.** `wave = 1 + int(elapsed/60)`. Ciclo de 5 oleadas; cada turno mejora **una** estadística y la mejora se mantiene hasta el final:

| Oleada del ciclo | Mejora | Valor |
|---|---|---|
| 1 | Ninguna (llegada) | — |
| 2 | Resistencia | +20 % de vida (suma) |
| 3 | Cantidad | +25 % al objetivo de enemigos |
| 4 | Velocidad | +6 % a los no rápidos (acumulable) |
| 5 | Daño y jefe | +12 % de daño (suma) |

   Vida total = `base × (1 + 0,20·turnos_resistencia + 0,03·minutos)`. Daño = `base × (1 + 0,12·turnos_daño)` y aplica al contacto, a los proyectiles y al jefe. Desde el minuto 20 cada turno vale ×1,5. Cada enemigo **conserva** los valores con que nació (un herido no se reajusta al cambiar de oleada). Estos valores sustituyen a la fórmula actual `+12 % por oleada + penalización`.
2. **Población incremental y por flujo.** Objetivo vivo `T(n) = 20·n` (20, 40, 60, 80, 100… oleada 1, 2, 3…), con ×1,25 por cada turno de cantidad. El enemigo inicial es `T(1)=20` (hoy 60). Con jefe vivo el objetivo se divide a la mitad.
   La aparición **no se frena al llegar al objetivo**; funciona por flujo:
   - Tasa base `r(n) = 1,6 + 0,5·(n−1)` enemigos por segundo.
   - Por debajo del objetivo: tasa ×2 (el vacío se rellena rápido tras matar).
   - Por encima del objetivo: tasa ×0,35 (sigue entrando gente; si no matas, el mapa se llena).
   - **Techo de seguridad** `S = 500` (configurable). Al alcanzarlo se pausa la aparición. No se reduce el objetivo por rendimiento: si el teléfono baja de 30 FPS sostenidos, se baja `S` en los datos y se informa.
   Por qué: el flujo premia matar sin parar (cada baja se repone pronto, lo que mantiene la acción) y castiga quedarse sin matar (el mapa se satura). El combo de 4 s ya existente refuerza este bucle.
3. **Rápidos («cazadores»).** Se añade `hunter: bool` a `SpeciesDef` (por defecto, la especie 0 de cada planeta, la de velocidad 2,15; **no reordenes índices**). Como máximo el 25 % de las apariciones. Su velocidad se define como **fracción de la velocidad base del parásito** (5,35, sin contar órganos ni mutaciones), interpolada entre puntos:

| Minuto | 0 | 2 | 4 | 5 | 6,5 | 10 | 15 | 20+ |
|---|---|---|---|---|---|---|---|---|
| Cazador | 45 % | 60 % | 75 % | 90 % | **100 %** | 110 % | 120 % | 125 % |

   El resto conserva la fórmula actual (`base × (1+min(0,95; t·0,0018))`) más el +6 % de cada turno de velocidad. **El cruce del 100 % está en el minuto 6,5**, pasado el primer jefe: el jugador ya tiene posesión, algunas mutaciones y dash. Como la fracción se mide contra la velocidad *base*, solo escapa quien invierte en Agilidad (hasta +30 %), mutaciones de velocidad y la esquiva.
   **Validar:** si en las pruebas el cruce en 6,5 min resulta injusto o tardío, se mueve en los datos (probar 5, 6,5 y 8).

**Criterios de aceptación**
- [ ] El minuto 1 empieza con ~20 enemigos; en las oleadas 2, 3, 4 y 5 el objetivo es 40, 60, 80 y 100 (50 con jefe).
- [ ] Si el jugador no mata, la cantidad supera el objetivo y sube hasta el techo; si mata, se mantiene cerca del objetivo.
- [ ] No hay aviso previo ni texto de «siguiente mejora»; el HUD sigue mostrando solo `OLEADA N`.
- [ ] Antes del minuto 6,5 un cazador nunca supera la velocidad base del parásito; después la supera y alcanza a un parásito que huye en línea recta sin Agilidad.
- [ ] El daño de contacto y de proyectiles sube con los turnos de daño; Campaña no cambia.

### E2. Aparición, persecución y sorpresa (`specs/core/survival-pressure`)

1. **Aparición adelantada.** Distancia actual (13). Una de cada dos apariciones sale por **delante o por los flancos** del rumbo (±70° de `state.heading`) si el parásito lleva más de 3 s moviéndose en línea recta; el resto, en cualquier dirección. Fuera de la vista siempre.
2. **Interceptores.** Los cazadores apuntan a la **posición futura** del parásito (`pos + heading × velocidad × t`, con `t = min(distancia/velocidad_cazador, 1,2 s)`), no a donde está. Usa `rel()` del toro.
3. **Anti-aparcamiento.** Si el parásito se queda dentro de un radio de 2,5 unidades durante más de 4 s, las siguientes apariciones salen en un anillo cercano (7–9 unidades, 360°) y los cazadores no esperan. Quedarse quieto deja de ser refugio.
4. **Ráfagas.** Desde la oleada 2, cada 25 s sale de golpe un grupo de `5 + n` enemigos desde una sola dirección, con una **flecha en el borde de la pantalla** y un sonido 1 s antes.
5. **Cerco anunciado.** Desde la oleada 3, una vez por oleada (hacia los 40 s) y nunca durante el jefe: un anillo de `12 + n` enemigos a 9,5 unidades con **un hueco de ~70°**, avisado 1,5 s antes con marcadores en el borde. Justifica cambiar de cuerpo.
6. **Justicia:** siempre hay señal antes de una ráfaga o un cerco. Fuera de eso no hay reglas especiales de aparición.

**Criterios de aceptación**
- [ ] Correr en línea recta más de 3 s hace que parte de la horda aparezca por delante o los flancos.
- [ ] Un cazador corta el paso: se mueve hacia donde irá el parásito.
- [ ] Quedarse quieto 4 s activa la aparición cercana.
- [ ] Ráfagas y cerco muestran aviso antes de salir y el cerco deja un hueco transitable.
- [ ] Ninguna aparición cae dentro de la pantalla visible.

### E3. Orbes que caducan y botín del respiro (`specs/core/survival-orbs`)

1. Los orbes de **XP y de vida** que sueltan las bajas llevan `left = 20 s`; parpadean los últimos 5 s y desaparecen. Los orbes iniciales del mapa (biomasa/combustible) no caducan.
2. El **respiro** tras vencer al jefe (15 s sin apariciones, ya implementado) es el momento para recoger: el jefe suelta un puñado extra de orbes (cantidad en datos, por ejemplo 12).
3. Como solo las bajas dan XP y puntos, huir sin matar no sirve para puntuar.

**Criterios:** el orbe desaparece a los 20 s y parpadea al final; tras el jefe hay botín y no aparecen enemigos durante 15 s.

### E4. Jefe periódico escalado (`specs/core/survival-boss`)

1. **Cuándo:** al empezar cada 5.ª oleada (minutos 4:00, 9:00, 14:00…). Cada jefe es un «ciclo» (1, 2, 3…).
2. **Cuál:** el 1.º es el del mapa elegido; los siguientes siguen el orden de la sección 3 (el elegido y luego los demás en orden ascendente); tras recorrer todos se repite con ciclo mayor. Hoy `boss_world` ignora el mapa elegido: corregirlo. **Decisión pendiente:** cuántos mapas con jefe entran en el orden (hoy la rotación usa 3 de los 4; ver sección 6).
3. **Tiempo para vencerlo** (sustituye a los 90 s fijos):
   `tiempo = base_del_jefe + 20 s × (ciclo − 1)`, con tope 180 s. `base_del_jefe` va en datos por jefe: 120 s por defecto, 150 s para los de mucha vida. El reloj no corre mientras el juego está en pausa o en la elección de tarjetas (ya ocurre).
4. **Fuerza por ciclo:** vida +40 %, daño +15 % y frecuencia de ataque +10 % por ciclo, con sus ataques actuales. Como el jugador también mejora (daño, cadencia, armas futuras), el ajuste fino se hace con esta **regla de validación**: el tiempo mediano de victoria del primer jefe debe rondar el 55–65 % del reloj, y como máximo 20–30 % de los jugadores pueden verlo escapar. Si se supera, suma 15 s al `base_del_jefe` en los datos.
5. **Mientras dura:** el objetivo de enemigos se reduce a la mitad (no se borra la horda existente de golpe: simplemente deja de reponerse hasta bajar).
6. **Si lo vence:** +500 puntos (lo actual), una tarjeta gratis, un cambio de tarjetas y 15 s de respiro.
7. **Si escapa:** se retira sin premio y la **siguiente mejora de turno se aplica dos veces** (sustituye a la penalización actual). Un jefe que escapa no se suma al siguiente.

**Criterios:** el 1.er jefe es el del mapa elegido y el 2.º/3.º siguen el orden; el reloj depende del jefe y del ciclo; vencerlo da premio y respiro; escapar duplica la siguiente mejora; Campaña conserva sus 90 s.

### E5. Puntos, récord y pantalla de muerte (`specs/core/survival-records`)

1. **Fórmula de puntos:** se conserva la actual (`10 × multiplicador de combo` por baja, +500 por jefe). Sin puntos por esperar ni por repetir posesiones.
2. **Versión de reglas:** el récord de Supervivencia se guarda por **mapa y versión** (`best` pasa a `best_v<N>`). Esta spec abre la versión 1 de las reglas nuevas; los récords antiguos no se borran ni se mezclan.
3. **Durante la partida:** «te faltan N puntos» para el récord, discreto en el HUD.
4. **Pantalla de muerte:** tiempo sobrevivido (grande), puntos, cuánto faltó para el récord (o «nuevo récord») y botón **Reintentar** de un toque. El resultado se congela al morir y las pausas no suman tiempo.

**Criterios:** el récord no se mezcla entre mapas ni entre versiones; la pantalla de muerte muestra tiempo, puntos y diferencia con el récord; reintentar empieza una partida nueva en un toque.

### E6. Retos en las tarjetas (`specs/core/survival-challenges`, opcional y última)

Las mutaciones actuales ya tienen beneficio y sacrificio permanentes. Esta entrega añade, **como máximo una por oferta**, una tarjeta «reto»: un castigo **temporal** a cambio de una mejora que dura la partida. Solo un reto activo; mientras dura el castigo, los puntos valen +25 %; la velocidad nunca baja del 80 % de la base.

| Reto | Castigo temporal | Premio permanente |
|---|---|---|
| Coraza pesada | −15 % de velocidad, 60 s | +1 nivel de Coraza |
| Frenesí | −20 % de vida máxima, 90 s | +cadencia |
| Hambre voraz | Enemigos +15 % más rápidos, 60 s | +20 % de XP |

Las tarjetas muestran el castigo y su duración antes de elegir. Se implementa solo si E1–E5 están aceptadas.

## 5. Parámetros (todos en `data/survival.tres`)

Calendario del ciclo y valores por turno · bonus ×1,5 desde el minuto 20 · `T(n)=20·n` y bonus de cantidad · `r(n)`, factores ×2 / ×0,35 y techo `S` · curva de velocidad del cazador y el +6 % de los demás · % máximo de cazadores · ángulos y tiempos de aparición, interceptor y anti-aparcamiento · frecuencia y tamaño de ráfagas y cerco · duración de orbes (20 s, parpadeo 5 s) y botín del jefe · `base_del_jefe` por jefe, `+20 s` por ciclo y tope 180 s · escalado del jefe por ciclo · respiro (15 s) · versión de reglas.

## 6. Fuera de alcance y decisiones pendientes

- **Armas:** el equipo las quiere en Supervivencia y la biomasa servirá para comprarlas, pero su diseño sigue en `docs/design/weapons.md` (`status: idea`). Se trabaja en una sesión `design-session` y spec propia; esta spec no las define. Cuando existan, el tiempo del jefe y la curva de enemigos se vuelven a validar.
- **Mapas con jefe en el orden:** hoy la rotación recorre los mundos 0–2 y deja fuera el cuarto. Decidir si entran los cuatro o solo los tres (afecta al orden de la sección 3).
- **Élites, enemigos emergentes, ranking online, intentos diarios y monetización:** no se piden aquí.
- **Cifras:** todas son de prueba. Medir en el teléfono el techo `S`, el minuto en que los cazadores cruzan el 100 % y el tiempo real de victoria del jefe, y ajustar en los datos.

## 7. Cómo validar

Sin tests unitarios nuevos salvo petición. Comprueba con el juego abierto en Godot: (1) tabla de cantidades por oleada con un contador temporal, (2) velocidad del cazador frente a la del parásito antes y después del minuto 6,5, (3) orden de jefes eligiendo cada mapa, (4) caducidad de orbes, (5) pantalla de muerte y récord por mapa y versión, (6) Campaña sin cambios. Anota en `verification.md` qué se probó y qué no. Métricas de playtest sugeridas: minuto de muerte, tiempo de victoria del jefe, enemigos vivos máximos, FPS mínimo y cuántos reintentan.

## 8. Mensaje corto para pedir la implementación

> Lee `docs/design/survival.md` (esta spec) y empieza por la entrega E1: crea su spec en `specs/core/survival-pacing/`, dame el plan corto y espera mi OK antes de programar.
