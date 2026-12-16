---
name: recommend-mcps
description: Evalúa y propone MCPs o herramientas externas para este proyecto, con valor, costo, riesgo y comando verificado. Úsalo cuando pidan conectar, buscar o instalar un MCP, o cuando una tarea necesite una capacidad que la IA no tiene (generar imágenes, controlar un programa, consultar un servicio).
---

# recommend-mcps

No instales ni configures nada sin aprobación explícita.

1. Lee `AGENTS.md` y la configuración de MCPs existente. Si ya hay una herramienta que lo cubre, dilo.
2. Busca opciones y verifica en la documentación oficial el comando, la licencia, el precio y los datos que envía.
3. Presenta solo las que aporten valor: para qué sirve, costo, riesgo, datos que salen del equipo, comando y alternativa sin MCP. Cada MCP es código de terceros y ocupa contexto.
4. Tras la aprobación, configura en el proyecto, en el archivo de cada herramienta que use el equipo (`.mcp.json` en Claude Code, `.codex/config.toml` en Codex; para otras, verifica en su documentación).
5. Secretos solo por variables de entorno, con placeholder en `.env.example`. Permisos mínimos. Bases de datos solo en desarrollo y, si se puede, solo lectura; nunca producción.
6. Comprueba la conexión real antes de decir que funciona. Documéntalo en `AGENTS.md` e indica qué debe hacer cada persona del equipo. Súbelo solo si te lo piden.
