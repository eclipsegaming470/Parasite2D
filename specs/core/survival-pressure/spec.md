---
status: en-revision
depends_on: [survival-pacing]
blocks: [survival-orbs]
---

# Supervivencia: aparición, persecución y sorpresa

Entrega E2 de [Supervivencia frenética](../../../docs/design/survival.md) (la sección 4 de ese documento es el contrato; esta spec no lo repite entero). Solo cambia el modo Supervivencia (`state.endless`): **Campaña no cambia**.

## Objetivo
Que quedarse quieto o correr recto no sea refugio: apariciones por delante, interceptores, anti-aparcamiento, ráfagas y cerco anunciado.

## Alcance
- Aparición adelantada (±70° del rumbo tras 3 s en línea recta), interceptores con posición futura (`rel()` del toro), anti-aparcamiento (radio 2,5 u, 4 s).
- Ráfagas (cada 25 s desde la oleada 2) y cerco (una vez por oleada desde la 3, con hueco de ~70°), con aviso 1–1,5 s antes: flecha o marcadores en el borde y sonido.
- Nuevo `state.heading` si no existe; avisos en `view/hud_view.gd`/`field_view.gd`.

## Reglas de diseño
- Reglas puras en `core/survival_system.gd` (sin nodos) y cifras en `data/survival.tres` (`Resource` `SurvivalBalance`); `world_system.gd`, `enemy_system.gd` y `combat_system.gd` solo la consultan. Nada de reglas nuevas en `run.gd` ni `main.gd`.
- Todas las cifras son de prueba y viven en datos.
- No reordenes índices de especies, mutaciones ni claves de guardado.

## Criterios de aceptación
- [ ] Correr recto más de 3 s hace que parte de la horda salga por delante o los flancos.
- [ ] Un cazador se mueve hacia donde irá el parásito.
- [ ] Quedarse quieto 4 s activa la aparición cercana.
- [ ] Ráfagas y cerco avisan antes de salir y el cerco deja un hueco transitable.
- [ ] Ninguna aparición cae dentro de la pantalla visible.

## Fuera de alcance
Armas (`docs/design/weapons.md`), élites, ranking online, monetización.
