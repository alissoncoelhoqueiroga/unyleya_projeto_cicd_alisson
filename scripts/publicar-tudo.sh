#!/usr/bin/env bash
# Executa a publicação completa:
#   1. fork + repositório + push no GitHub;
#   2. projeto + Azure Repos + permissão no Azure DevOps;
#   3. geração do PDF final com os links reais.
#
# As credenciais são lidas de um arquivo local fora do repositório:
#   ~/.config/unyleya/credentials.env
#
# Formato do arquivo:
#   GH_USER=seu-usuario
#   GH_TOKEN=ghp_...
#   AZURE_DEVOPS_ORG=https://dev.azure.com/sua-organizacao
#   AZURE_DEVOPS_PAT=...
#
# Uso:
#   ./scripts/publicar-tudo.sh
#   # ou
#   UNYLEYA_CREDENTIALS=/caminho/seguro/credentials.env ./scripts/publicar-tudo.sh

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CRED="${UNYLEYA_CREDENTIALS:-$HOME/.config/unyleya/credentials.env}"

if [[ ! -f "$CRED" ]]; then
  cat >&2 <<EOF
Arquivo de credenciais não encontrado: $CRED

Crie o arquivo com permissão restrita:

  mkdir -p ~/.config/unyleya
  cat > ~/.config/unyleya/credentials.env <<'CREDENCIAIS'
GH_USER=seu-usuario
GH_TOKEN=ghp_xxxxxxxxxxxxxxxxxxxx
AZURE_DEVOPS_ORG=https://dev.azure.com/sua-organizacao
AZURE_DEVOPS_PAT=xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx
CREDENCIAIS
  chmod 600 ~/.config/unyleya/credentials.env

Depois rode novamente: ./scripts/publicar-tudo.sh
EOF
  exit 1
fi

echo "==> Carregando credenciais de $CRED"
set -a
# shellcheck disable=SC1090
source "$CRED"
set +a

[[ -n "${GH_USER:-}" ]] || { echo "ERRO: GH_USER não definido em $CRED" >&2; exit 1; }
[[ -n "${GH_TOKEN:-}" ]] || { echo "ERRO: GH_TOKEN não definido em $CRED" >&2; exit 1; }
[[ -n "${AZURE_DEVOPS_ORG:-}" ]] || { echo "ERRO: AZURE_DEVOPS_ORG não definido em $CRED" >&2; exit 1; }
[[ -n "${AZURE_DEVOPS_PAT:-}" ]] || { echo "ERRO: AZURE_DEVOPS_PAT não definido em $CRED" >&2; exit 1; }

echo
echo "========== GitHub =========="
"$ROOT/scripts/publicar-github.sh"

echo
echo "========== Azure DevOps =========="
"$ROOT/scripts/configurar-azure-devops.sh"

echo
echo "========== PDF final =========="
"$ROOT/scripts/gerar-pdf.sh"

echo
echo "==> Publicação concluída. Links em: $ROOT/docs/links.env"
echo "    PDF final: $ROOT/docs/entrega-alisson-queiroga.pdf"
