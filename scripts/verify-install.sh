#!/usr/bin/env bash
# Verificación de instalación de todo el stack Bruce IT Support IA.
# Uso: ./scripts/verify-install.sh
set -uo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"
export PATH="$HOME/.local/bin:$PATH"

pass=0; fail=0; warn=0
ok()   { printf '  [OK]   %s\n' "$*"; pass=$((pass+1)); }
bad()  { printf '  [FAIL] %s\n' "$*"; fail=$((fail+1)); }
warn() { printf '  [WARN] %s\n' "$*"; warn=$((warn+1)); }
head_() { printf '\n== %s ==\n' "$*"; }

head_ "Repos clonados"
for r in markitdown agency-agents terraform-provider-openrouter strix cve-mcp-server security-audit-skill freellmapi SkillEvaluator; do
  if [ -d "repos/$r/.git" ]; then ok "$r ($(git -C "repos/$r" log -1 --format='%h'))"; else bad "$r no clonado"; fi
done

head_ "CLI instalados"
if command -v markitdown >/dev/null; then ok "markitdown $(markitdown --version 2>&1 | head -n1)"; else bad "markitdown"; fi
if command -v strix >/dev/null; then ok "strix $(strix --version 2>&1 | head -n1)"; else bad "strix"; fi
if command -v skillevaluator >/dev/null; then ok "skillevaluator $(skillevaluator --version 2>&1 | head -n1)"; else bad "skillevaluator"; fi
if command -v terraform >/dev/null; then ok "terraform $(terraform version 2>&1 | head -n1)"; else bad "terraform"; fi

head_ "Conversión Markdown (markitdown)"
tmp="$(mktemp --suffix=.html)"; printf '<h1>BruceIT</h1><p>ok</p>' > "$tmp"
if markitdown "$tmp" 2>/dev/null | grep -q '# BruceIT'; then ok "HTML -> Markdown"; else bad "markitdown no convirtió"; fi
rm -f "$tmp"

head_ "Agentes y skills"
n=$(find .opencode/agents -maxdepth 1 -name '*.md' 2>/dev/null | wc -l)
if [ "$n" -gt 0 ] && [ "$n" -le 119 ]; then ok "agency-agents: $n agentes en .opencode/agents"; else bad "agency-agents: $n agentes (esperado 1..119)"; fi
if [ -f .opencode/skills/security-audit/SKILL.md ]; then ok "skill security-audit presente"; else bad "skill security-audit ausente"; fi
if skillevaluator quality-check .opencode/skills/security-audit >/tmp/opencode/skilleval-check.log 2>&1; then
  ok "SkillEvaluator quality-check PASS"
else
  bad "SkillEvaluator quality-check (ver /tmp/opencode/skilleval-check.log)"
fi

head_ "MCP cve-mcp-server (JSON-RPC stdio)"
out="$(printf '%s\n' \
  '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-06-18","capabilities":{},"clientInfo":{"name":"verify","version":"1.0"}}}' \
  '{"jsonrpc":"2.0","method":"notifications/initialized"}' \
  '{"jsonrpc":"2.0","id":2,"method":"tools/list","params":{}}' \
  | timeout 40 repos/cve-mcp-server/.venv/bin/python -m cve_mcp.server 2>/dev/null)"
tools="$(printf '%s\n' "$out" | python3 -c 'import sys,json
for l in sys.stdin:
    l=l.strip()
    if l.startswith("{"):
        m=json.loads(l)
        if m.get("id")==2: print(len(m["result"]["tools"]))' 2>/dev/null)"
if [ "${tools:-0}" -gt 0 ]; then ok "cve-mcp responde: $tools herramientas"; else bad "cve-mcp no respondió"; fi

head_ "FreeLLMAPI (solo dev, puerto 3011 — opcional)"
code="$(curl -sS -m 5 -o /dev/null -w '%{http_code}' http://127.0.0.1:3011/api/ping 2>/dev/null || true)"
if [ "$code" = "200" ]; then ok "http://127.0.0.1:3011/api/ping -> 200"; else
  if [ -f repos/freellmapi/.env ] && command -v docker >/dev/null 2>&1; then
    (cd repos/freellmapi && docker compose up -d >/dev/null 2>&1 && sleep 3) || true
    code="$(curl -sS -m 5 -o /dev/null -w '%{http_code}' http://127.0.0.1:3011/api/ping 2>/dev/null || true)"
  fi
  if [ "$code" = "200" ]; then ok "FreeLLMAPI levantado en 3011 -> 200"; else
    warn "FreeLLMAPI (dev) no responde en 3011 (HTTP ${code:-none}) — opcional, levantar con ./scripts/start-freellmapi.sh"
  fi
fi

head_ "Vista previa web local (sin Terraform)"
if command -v python3 >/dev/null; then ok "python3 $(python3 --version 2>&1)"; else bad "python3"; fi
if command -v curl >/dev/null; then ok "curl $(curl --version 2>&1 | head -n1)"; else bad "curl"; fi
if [ -x scripts/servir-web.sh ]; then ok "scripts/servir-web.sh ejecutable"; else bad "scripts/servir-web.sh"; fi
if command -v python3 >/dev/null 2>&1 && python3 scripts/check-web.py --smoke >/tmp/opencode/check-web.log 2>&1; then
  ok "check-web.py --smoke OK"
else
  bad "check-web.py --smoke (ver /tmp/opencode/check-web.log)"
fi

head_ "Terraform provider OpenRouter"
if (cd infra/terraform && terraform validate -no-color >/tmp/opencode/tf-validate.log 2>&1); then ok "terraform validate OK (provider 0.3.392)"; else bad "terraform validate (ver /tmp/opencode/tf-validate.log)"; fi

printf '\nResultado: %d OK, %d WARN, %d FAIL\n' "$pass" "$warn" "$fail"
[ "$fail" -eq 0 ]
