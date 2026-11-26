#!/usr/bin/env bash
# Publica a entrega no GitHub:
#   1. valida o token;
#   2. faz o fork do repositório original;
#   3. cria o repositório unyleya_projeto_cicd_alisson_queiroga;
#   4. envia a branch main;
#   5. grava as URLs em docs/links.env.
#
# Uso:
#   export GH_USER="seu-usuario"
#   export GH_TOKEN="ghp_..."   # PAT classic com escopo "repo"
#   ./scripts/publicar-github.sh

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
API="https://api.github.com"
UPSTREAM_OWNER="${UPSTREAM_OWNER:-osanam-giordane}"
UPSTREAM_REPO="${UPSTREAM_REPO:-azure-voting-app-redis}"
REPO_NAME="${REPO_NAME:-unyleya_projeto_cicd_alisson_queiroga}"
LINKS_FILE="$ROOT/docs/links.env"

erro() { echo "ERRO: $*" >&2; exit 1; }

command -v curl >/dev/null 2>&1 || erro "curl não encontrado."
command -v python3 >/dev/null 2>&1 || erro "python3 não encontrado."

[[ -n "${GH_TOKEN:-}" ]] || erro "Defina GH_TOKEN (PAT com escopo 'repo')."
[[ -n "${GH_USER:-}" ]] || erro "Defina GH_USER (seu usuário do GitHub)."

auth=(
  -H "Authorization: Bearer $GH_TOKEN"
  -H "Accept: application/vnd.github+json"
  -H "X-GitHub-Api-Version: 2022-11-28"
)

echo "==> Validando token do GitHub..."
LOGIN="$(curl -fsS "${auth[@]}" "$API/user" \
  | python3 -c 'import json,sys; print(json.load(sys.stdin)["login"])')"
echo "    Autenticado como: $LOGIN"

echo "==> Solicitando fork de $UPSTREAM_OWNER/$UPSTREAM_REPO..."
FORK_CODE="$(curl -sS -o /tmp/unyleya-fork.json -w '%{http_code}' \
  -X POST "${auth[@]}" \
  "$API/repos/$UPSTREAM_OWNER/$UPSTREAM_REPO/forks" \
  -d '{"default_branch_only":true}')"
case "$FORK_CODE" in
  200|201|202)
    echo "    Fork criado/solicitado: https://github.com/$LOGIN/$UPSTREAM_REPO"
    ;;
  403|422)
    echo "    Fork já existente ou já solicitado (HTTP $FORK_CODE). Seguindo."
    ;;
  *)
    echo "    Aviso: fork retornou HTTP $FORK_CODE. Seguindo com o repositório novo."
    ;;
esac

echo "==> Verificando repositório $LOGIN/$REPO_NAME..."
REPO_CODE="$(curl -sS -o /dev/null -w '%{http_code}' \
  "${auth[@]}" "$API/repos/$LOGIN/$REPO_NAME")"

if [[ "$REPO_CODE" == "404" ]]; then
  echo "==> Criando repositório público $REPO_NAME..."
  curl -fsS -X POST "${auth[@]}" "$API/user/repos" \
    -H "Content-Type: application/json" \
    -d "{
      \"name\": \"$REPO_NAME\",
      \"description\": \"Entrega Unyleya - Pipeline CI/CD - Alisson Queiroga\",
      \"private\": false,
      \"has_issues\": true,
      \"has_projects\": true,
      \"has_wiki\": false
    }" >/dev/null
elif [[ "$REPO_CODE" == "200" ]]; then
  echo "    Repositório já existe."
else
  erro "Não foi possível verificar o repositório (HTTP $REPO_CODE)."
fi

cd "$ROOT"
git remote remove origin 2>/dev/null || true
git remote add origin "https://github.com/$LOGIN/$REPO_NAME.git"
git branch -M main

echo "==> Enviando a branch main para o GitHub..."
if ! git -c http.extraheader="AUTHORIZATION: bearer $GH_TOKEN" \
      push -u origin main; then
  echo "    Push normal recusado (o repositório remoto pode já ter conteúdo)."
  echo "    Tentando com --force-with-lease..."
  git -c http.extraheader="AUTHORIZATION: bearer $GH_TOKEN" \
      push --force-with-lease -u origin main
fi

mkdir -p "$ROOT/docs"
cat > "$LINKS_FILE" <<EOF
GITHUB_USER=$LOGIN
GITHUB_FORK_URL=https://github.com/$LOGIN/$UPSTREAM_REPO
GITHUB_REPO_URL=https://github.com/$LOGIN/$REPO_NAME
EOF

echo
echo "==> Publicação no GitHub concluída."
echo "    Fork:        https://github.com/$LOGIN/$UPSTREAM_REPO"
echo "    Repositório: https://github.com/$LOGIN/$REPO_NAME"
echo "    Links salvos em: $LINKS_FILE"
