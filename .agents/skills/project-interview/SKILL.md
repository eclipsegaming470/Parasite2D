---
name: project-interview
description: Entrevista corta y asesoría de arquitectura antes de crear un módulo nuevo o hacer un cambio grande. Úsalo cuando el alcance, el modelo de datos o la seguridad de una feature no estén claros.
---

# project-interview

## Cuándo
Nuevo módulo, cambio de modelo de datos, nueva integración o decisión de seguridad. No para bugs o cambios menores.

## Pasos
1. Lee `AGENTS.md` y `docs/architecture.md`; **infiere** lo que ya esté decidido, no lo preguntes.
2. Si quedan dudas, **investiga** antes de preguntar (web, skills y fuentes del dominio). Luego haz las preguntas que sigan sin resolverse en una sola lista, con la razón de cada una (alcance/MVP, reglas de negocio, volumen, seguridad, integraciones). Tope: 0–3 en prueba técnica, 3–5 por defecto o por ronda en idea parcial, 5–10 en proyecto profesional con dudas reales.
3. Con las respuestas, asesora: arquitectura, datos y API, con **justificación y alternativas descartadas**. Si lo pedido es riesgoso o innecesariamente complejo, dilo.
4. Resume decisiones en 5–10 líneas y pide confirmación.
5. Si la decisión es relevante, crea un ADR con `docs/prompts/new-adr.md`.

## Anti-patrones
Preguntas genéricas o inferibles, superar el tope del modo, preguntar sin investigar antes, microservicios sin justificación, decidir sin confirmar.
