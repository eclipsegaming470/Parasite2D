#!/usr/bin/env bash
# Chequeos mecánicos del patrón AGENTS.md / skills. Solo lectura. Uso: audit.sh [ruta]
P="${1:-.}"; cd "$P" || { echo "ruta inválida: $P"; exit 2; }
c=0; i=0
crit(){ echo "CRÍTICO: $1"; c=$((c+1)); }
imp(){ echo "IMPORTANTE: $1"; i=$((i+1)); }

[ -f AGENTS.md ] || crit "falta AGENTS.md"
if [ -f CLAUDE.md ]; then
  head -1 CLAUDE.md | grep -q '^@AGENTS.md' || crit "CLAUDE.md no empieza con @AGENTS.md"
  [ "$(wc -l < CLAUDE.md)" -le 15 ] || imp "CLAUDE.md largo (>15 líneas): ¿contenido duplicado?"
else crit "falta CLAUDE.md"; fi

for d in .agents/skills/*/; do
  [ -d "$d" ] || continue; n=$(basename "$d"); f="$d/SKILL.md"
  [ -f "$f" ] || { crit "skill $n sin SKILL.md"; continue; }
  grep -q "^name: $n\$" "$f" || crit "skill $n: frontmatter name != carpeta"
  grep -q '^description: .\+' "$f" || crit "skill $n: sin description"
  l=".claude/skills/$n"
  if [ -L "$l" ]; then [ -e "$l" ] || crit "symlink roto: $l"
  elif [ -e "$l" ]; then crit "$l es copia, debe ser symlink relativo"
  else crit "falta symlink $l"; fi
  if [ -f AGENTS.md ] && ! grep -q "$n" AGENTS.md; then imp "skill $n no aparece en AGENTS.md"; fi
done
for l in .claude/skills/*; do [ -L "$l" ] && [ ! -e "$l" ] && crit "symlink roto: $l"; done

for s in scripts/sync-agent-links.sh scripts/sync-agent-links.ps1; do
  [ -f "$s" ] || imp "falta $s"
done

if [ -f .mcp.json ]; then
  grep -nE '"(env|headers)"' .mcp.json >/dev/null && \
  grep -E '":\s*"[^$"][^"]{15,}"' .mcp.json | grep -viE 'command|args|url|http|npx|name' | grep -q . && imp ".mcp.json: posible secreto literal, usa \${VAR}"
fi
if [ -f .env.example ]; then
  grep -E '=.{20,}' .env.example | grep -vE '=(<|\{\{|your|changeme|replace|placeholder|http|jdbc|\$)' | grep -q . && imp ".env.example: valores que no parecen placeholders"
fi
if [ -f .gitignore ]; then grep -qE '^\.env$|^\.env\b' .gitignore || imp ".env no está en .gitignore"
elif [ -f .env.example ]; then imp "falta .gitignore"; fi

hits=$(grep -rIlE 'AKIA[0-9A-Z]{16}|sk-[A-Za-z0-9]{20,}|ghp_[A-Za-z0-9]{30,}|BEGIN (RSA |EC )?PRIVATE KEY' \
  --exclude-dir=.git --exclude-dir=node_modules --exclude-dir=Library --exclude-dir=audit.sh . 2>/dev/null | grep -v 'agents-md-auditor')
[ -z "$hits" ] || crit "posibles secretos en: $(echo $hits | tr '\n' ' ')"


# --- Estructura y duplicación (estándar del proyecto) ---
if [ -f AGENTS.md ]; then
  n=$(wc -l < AGENTS.md); [ "$n" -le 150 ] || imp "AGENTS.md tiene $n líneas (objetivo ≤150): mover detalle a docs/"
fi
[ ! -f MEMORY.md ] || imp "existe MEMORY.md: usar docs/status.md (estado) y docs/adr/ (decisiones)"
for f in specs/*/*/spec.md docs/design/*.md; do
  [ -f "$f" ] || continue; case "$f" in */README.md) continue;; esac
  st=$(grep -m1 '^status:' "$f" | sed 's/^status:[[:space:]]*//')
  case "$st" in
    idea|borrador|decidido|en-curso|en-revision|bloqueado|hecho) ;;
    *) imp "$f: status ausente o inválido ('$st'): idea|borrador|decidido|en-curso|en-revision|bloqueado|hecho";;
  esac
  if [ "$st" = "bloqueado" ] && ! grep -q '^blocked_by:[[:space:]]*.\+' "$f"; then imp "$f: bloqueado sin blocked_by"; fi
  if grep -q '^owner:' "$f"; then imp "$f: campo owner (quitar: git dice quién trabajó)"; fi
done
if [ -d specs ]; then
  ls -d specs/[0-9][0-9][0-9]-* >/dev/null 2>&1 && imp "specs con numeración global (specs/NNN-): usar specs/<módulo>/<slug>/"
fi
if [ -d docs/adr ]; then
  ls docs/adr/ 2>/dev/null | grep -qE "^[0-9]{4}-[a-z]" && imp "ADR con numeración global (NNNN-): usar AAAA-MM-DD-slug.md"
fi
[ ! -f docs/decisiones.md ] && [ ! -f docs/decisions.md ] || imp "decisiones fuera de docs/adr/ (decisiones.md): una decisión por ADR"
if [ -d docs ]; then
  for f in docs/vision.md docs/status.md docs/stack.md docs/structure.md; do [ -f "$f" ] || imp "falta $f"; done
  [ -d docs/adr ] || imp "falta docs/adr/"
  if [ -f docs/structure.md ]; then
    for d in */ ; do d=${d%/}; case "$d" in .*|node_modules|docs) continue;; esac
      grep -q "$d" docs/structure.md || imp "carpeta $d no aparece en docs/structure.md"
    done
  fi
fi
if [ -d docs/adr ]; then
  for f in docs/adr/*.md; do [ -f "$f" ] || continue; b=$(basename "$f")
    case "$b" in README.md) ;; *) echo "$b" | grep -qE '^[0-9]{4}-[0-9]{2}-[0-9]{2}-[a-z0-9-]+\.md$' || imp "ADR $b: nombre debe ser AAAA-MM-DD-slug.md";; esac
  done
fi
if [ -f AGENTS.md ]; then
  v=$(grep -cE '[0-9]+\.[0-9]+(\.[0-9]+)?' AGENTS.md)
  [ "$v" -le 2 ] || imp "AGENTS.md tiene $v líneas con números de versión: dejar solo el stack en una línea y enlazar a docs/stack.md"
fi

if [ -d apps ]; then
  for a in apps/*/; do [ -d "$a" ] || continue; n=$(basename "$a")
    if [ -f "$a/AGENTS.md" ]; then
      [ -f "$a/CLAUDE.md" ] && head -1 "$a/CLAUDE.md" | grep -q '^@AGENTS.md' || imp "apps/$n: falta CLAUDE.md con @AGENTS.md en la primera línea"
    else imp "apps/$n: falta AGENTS.md (si es un grupo de apps, anídalo solo por dominio)"; fi
  done
  for g in front back packages infra; do
    [ -d "apps/$g" ] && imp "apps/$g: usar apps/<nombre> plano; packages/ e infra/ van en la raíz"
  done
fi

echo "--- resumen: $c críticos, $i importantes (los chequeos de criterio son manuales)"
[ "$c" -eq 0 ]
