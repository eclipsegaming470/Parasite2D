# Verificación

## Quien implementó (2026-12-18, Claude Code, Godot 4.8, Windows)
- Los orbes de XP y vida que sueltan las bajas en Supervivencia llevan `left = 20 s` (`world_system.drop`); desaparecen al acabarse y parpadean los últimos 5 s (`view/field_view.gd`). Los orbes de combustible/biomasa del mapa no caducan.
- Al vencer al jefe en Supervivencia, `combat_system` suelta 12 orbes extra (`boss_loot`, 3 de cada 4 de XP y el resto de vida) además de lo que ya daba (500 puntos, tarjeta, cambio y 15 s sin apariciones).
- Cifras en `data/survival.tres` (`orb_life`, `orb_blink`, `boss_loot`).
- Prueba nueva `.ohmygame/survival_orbs_test.gd`: pasa (caducidad a los 20 s, orbes del mapa intactos, botín, respiro de 15 s sin apariciones, Campaña sin caducidad ni botín). Pasan las 5 pruebas anteriores y las de pacing y pressure.
- **Campaña intacta:** misma firma de estado que el commit anterior.

## Qué debe probar otra persona
Matar enemigos y comprobar que sus orbes parpadean y desaparecen a los ~20 s; vencer a un jefe y recoger el botín durante el respiro sin que salgan enemigos; que los orbes del mapa siguen ahí.

## Aceptación
_(pendiente: fecha, quién probó, dispositivo)_
