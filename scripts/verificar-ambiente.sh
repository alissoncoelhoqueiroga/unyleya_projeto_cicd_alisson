#!/usr/bin/env bash
# Verifica o ambiente e o estado da entrega em outra máquina.
# Não mostra o conteúdo dos tokens.

set -uo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CRED="${UNYLEYA_CREDENTIALS:-$HOME/.config/unyleya/credentials.env}"

ok()    { echo "  [OK]    $*"; }
falta() { echo "  [FALTA] $*"; }
aviso() { echo "  [AVISO] $*"; }

echo "== Pré-requisitos =="
for cmd in git curl python3; do
  if command -v "$cmd" >/dev/null 2>&1; then
    ok "$cmd: $(command -v "$cmd")"
  else
    falta "$cmd"
  fi
done

if command -v soffice >/dev/null 2>&1 || command -v libreoffice >/dev/null 2>&1; then
  ok "LibreOffice encontrado"
else
  aviso "LibreOffice ausente; o PDF atual continua válido, mas não será regenerado"
fi

if command -v docker >/dev/null 2>&1; then
  ok "Docker encontrado (opcional)"
else
  aviso "Docker ausente (opcional; só para validar a aplicação)"
fi

echo
echo "== Repositório =="
if git -C "$ROOT" rev-parse --git-dir >/dev/null 2>&1; then
  ok "repositório Git válido"
  echo "  branch:        $(git -C "$ROOT" branch --show-current)"
  echo "  último commit: $(git -C "$ROOT" log -1 --oneline)"
  if [[ -z "$(git -C "$ROOT" status --porcelain)" ]]; then
    ok "working tree limpo"
  else
    aviso "há alterações não commitadas:"
    git -C "$ROOT" status --short
  fi
else
  falta "a pasta não é um repositório Git"
fi

echo
echo "== Credenciais =="
if [[ -f "$CRED" ]]; then
  ok "arquivo existe: $CRED"
  PERMS="$(stat -c '%a' "$CRED" 2>/dev/null || stat -f '%Lp' "$CRED" 2>/dev/null || echo '?')"
  if [[ "$PERMS" == "600" ]]; then
    ok "permissão 600"
  else
    aviso "permissão atual: $PERMS (recomendado: chmod 600)"
  fi
  for var in GH_USER GH_TOKEN AZURE_DEVOPS_ORG AZURE_DEVOPS_PAT; do
    if grep -qE "^${var}=.+" "$CRED"; then
      ok "variável $var definida"
    else
      falta "variável $var"
    fi
  done
else
  aviso "arquivo de credenciais não encontrado: $CRED"
  echo "         crie conforme COMO-PUBLICAR.md antes de publicar"
fi

echo
echo "== Links e PDF =="
if [[ -f "$ROOT/docs/links.env" ]]; then
  ok "docs/links.env existe"
  grep -E '^(GITHUB_REPO_URL|AZURE_PROJECT_URL|AZURE_REPO_URL)=' "$ROOT/docs/links.env" || true
else
  aviso "docs/links.env ainda não gerado (publicação pendente)"
fi

if [[ -f "$ROOT/docs/entrega-alisson-queiroga.pdf" ]]; then
  ok "PDF: $ROOT/docs/entrega-alisson-queiroga.pdf"
else
  aviso "PDF não encontrado; rode ./scripts/gerar-pdf.sh"
fi

echo
echo "== Próximo passo =="
if [[ -f "$CRED" ]] && grep -qE '^GH_TOKEN=.+' "$CRED" && grep -qE '^AZURE_DEVOPS_PAT=.+' "$CRED"; then
  echo "  Rode: ./scripts/publicar-tudo.sh"
else
  echo "  Crie $CRED e rode: ./scripts/publicar-tudo.sh"
fi
