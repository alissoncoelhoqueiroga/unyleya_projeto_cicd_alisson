#!/usr/bin/env bash
# Configura a entrega no Azure DevOps:
#   1. cria o projeto Unyleya_Projeto_DevOps;
#   2. cria o repositório unyleya_projeto_cicd_alisson_queiroga no Azure Repos;
#   3. envia a branch main;
#   4. tenta convidar/adicionar o professor ao projeto;
#   5. grava as URLs em docs/links.env.
#
# Uso:
#   export AZURE_DEVOPS_ORG="https://dev.azure.com/sua-organizacao"
#   export AZURE_DEVOPS_PAT="..."   # PAT com Project and Team, Code, Graph,
#                                   # Identity e User Entitlements (read/write)
#   ./scripts/configurar-azure-devops.sh

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PROJECT_NAME="${PROJECT_NAME:-Unyleya_Projeto_DevOps}"
REPO_NAME="${REPO_NAME:-unyleya_projeto_cicd_alisson_queiroga}"
PROFESSOR_EMAIL="${PROFESSOR_EMAIL:-osanam.giordane@osanamgiordane.com.br}"
LINKS_FILE="$ROOT/docs/links.env"

erro() { echo "ERRO: $*" >&2; exit 1; }
aviso() { echo "AVISO: $*" >&2; }

command -v curl >/dev/null 2>&1 || erro "curl não encontrado."
command -v python3 >/dev/null 2>&1 || erro "python3 não encontrado."

[[ -n "${AZURE_DEVOPS_ORG:-}" ]] || erro "Defina AZURE_DEVOPS_ORG (ex.: https://dev.azure.com/suaorg)."
[[ -n "${AZURE_DEVOPS_PAT:-}" ]] || erro "Defina AZURE_DEVOPS_PAT."

ORG="${AZURE_DEVOPS_ORG%/}"
ORG_NAME="${ORG##*/}"
B64="$(printf ':%s' "$AZURE_DEVOPS_PAT" | base64 | tr -d '\n')"
AUTH=(-H "Authorization: Basic $B64")

json_get() {
  # json_get <arquivo> <expressão python>
  python3 - "$1" "$2" <<'PY'
import json, sys
with open(sys.argv[1], encoding="utf-8") as fh:
    data = json.load(fh)
print(eval(sys.argv[2], {"data": data}))
PY
}

echo "==> Verificando acesso à organização $ORG..."
HTTP="$(curl -sS -o /tmp/azure-org.json -w '%{http_code}' "${AUTH[@]}" \
  "$ORG/_apis/projects?api-version=7.1-preview.4")"
[[ "$HTTP" == "200" ]] || erro "Não foi possível acessar a organização (HTTP $HTTP). Verifique AZURE_DEVOPS_ORG e o PAT."
echo "    Acesso OK."

echo "==> Verificando projeto $PROJECT_NAME..."
HTTP="$(curl -sS -o /tmp/azure-project.json -w '%{http_code}' "${AUTH[@]}" \
  "$ORG/_apis/projects/$PROJECT_NAME?api-version=7.1-preview.4")"

if [[ "$HTTP" == "404" ]]; then
  echo "==> Criando projeto $PROJECT_NAME..."
  HTTP="$(curl -sS -o /tmp/azure-project.json -w '%{http_code}' \
    "${AUTH[@]}" -H "Content-Type: application/json" \
    -X POST "$ORG/_apis/projects?api-version=7.1-preview.4" \
    -d "{
      \"name\": \"$PROJECT_NAME\",
      \"description\": \"Entrega Unyleya - Pipeline CI/CD - Alisson Queiroga\",
      \"visibility\": \"private\",
      \"capabilities\": {
        \"versioncontrol\": { \"sourceControlType\": \"Git\" },
        \"processTemplate\": {
          \"templateTypeId\": \"6b724908-ef14-45cf-84f8-768b5384da45\"
        }
      }
    }")"
  case "$HTTP" in
    200|201|202) echo "    Projeto criado/solicitado." ;;
    409) echo "    Projeto já existe." ;;
    *) erro "Falha ao criar o projeto (HTTP $HTTP): $(cat /tmp/azure-project.json)" ;;
  esac
elif [[ "$HTTP" == "200" ]]; then
  echo "    Projeto já existe."
else
  erro "Falha ao verificar o projeto (HTTP $HTTP): $(cat /tmp/azure-project.json)"
fi

echo "==> Aguardando o projeto ficar pronto..."
for _ in $(seq 1 60); do
  HTTP="$(curl -sS -o /tmp/azure-project.json -w '%{http_code}' "${AUTH[@]}" \
    "$ORG/_apis/projects/$PROJECT_NAME?api-version=7.1-preview.4")"
  STATE="$(json_get /tmp/azure-project.json 'data.get("state","")')"
  [[ "$STATE" == "wellFormed" ]] && break
  sleep 3
done
echo "    Estado: ${STATE:-desconhecido}"

PROJECT_ID="$(json_get /tmp/azure-project.json 'data.get("id","")')"
[[ -n "$PROJECT_ID" ]] || erro "Não foi possível obter o ID do projeto."

echo "==> Verificando repositório $REPO_NAME no Azure Repos..."
HTTP="$(curl -sS -o /tmp/azure-repo.json -w '%{http_code}' "${AUTH[@]}" \
  "$ORG/$PROJECT_NAME/_apis/git/repositories/$REPO_NAME?api-version=7.1-preview.1")"

if [[ "$HTTP" == "404" ]]; then
  echo "==> Criando repositório $REPO_NAME..."
  HTTP="$(curl -sS -o /tmp/azure-repo.json -w '%{http_code}' \
    "${AUTH[@]}" -H "Content-Type: application/json" \
    -X POST "$ORG/$PROJECT_NAME/_apis/git/repositories?api-version=7.1-preview.1" \
    -d "{\"name\": \"$REPO_NAME\"}")"
  case "$HTTP" in
    200|201) echo "    Repositório criado." ;;
    409) echo "    Repositório já existe." ;;
    *) erro "Falha ao criar o repositório (HTTP $HTTP): $(cat /tmp/azure-repo.json)" ;;
  esac
elif [[ "$HTTP" == "200" ]]; then
  echo "    Repositório já existe."
else
  erro "Falha ao verificar o repositório (HTTP $HTTP): $(cat /tmp/azure-repo.json)"
fi

cd "$ROOT"
git remote remove azure 2>/dev/null || true
git remote add azure "$ORG/$PROJECT_NAME/_git/$REPO_NAME"
git branch -M main

echo "==> Enviando a branch main para o Azure Repos..."
if ! git -c http.extraheader="AUTHORIZATION: Basic $B64" \
      push -u azure main; then
  echo "    Push normal recusado. Tentando com --force-with-lease..."
  git -c http.extraheader="AUTHORIZATION: Basic $B64" \
      push --force-with-lease -u azure main
fi

echo "==> Convidando o professor ($PROFESSOR_EMAIL)..."
HTTP="$(curl -sS -o /tmp/azure-user.json -w '%{http_code}' \
  -H "Authorization: Basic $B64" -H "Content-Type: application/json" \
  -X POST "https://vsaex.dev.azure.com/$ORG_NAME/_apis/userentitlements?api-version=7.1-preview.3" \
  -d "{
    \"accessLevel\": { \"accountLicenseType\": \"express\" },
    \"user\": { \"principalName\": \"$PROFESSOR_EMAIL\" }
  }")"
case "$HTTP" in
  200|201) echo "    Convite/entitlement criado." ;;
  409) echo "    Usuário já possui acesso à organização." ;;
  *) aviso "Não foi possível convidar automaticamente (HTTP $HTTP). Faça pelo portal: Project Settings > Permissions > Users > Add user." ;;
esac

echo "==> Tentando adicionar o professor ao grupo Project Administrators..."
if PROJECT_DESCRIPTOR="$(curl -fsS -H "Authorization: Basic $B64" \
      "https://vssps.dev.azure.com/$ORG_NAME/_apis/graph/descriptors/$PROJECT_ID?api-version=7.1-preview.1" \
      | python3 -c 'import json,sys; print(json.load(sys.stdin)["value"])' 2>/dev/null)"; then

  GROUP_DESCRIPTOR="$(curl -fsS -H "Authorization: Basic $B64" \
      "https://vssps.dev.azure.com/$ORG_NAME/_apis/graph/groups?scopeDescriptor=$PROJECT_DESCRIPTOR&api-version=7.1-preview.1" \
      | python3 -c 'import json,sys; d=json.load(sys.stdin); print(next((g["descriptor"] for g in d["value"] if g["displayName"]=="Project Administrators"),""))' 2>/dev/null || true)"

  USER_DESCRIPTOR="$(curl -fsS -H "Authorization: Basic $B64" \
      "https://vssps.dev.azure.com/$ORG_NAME/_apis/identities?searchFilter=General&filterValue=$PROFESSOR_EMAIL&api-version=7.1-preview.1" \
      | python3 -c 'import json,sys; d=json.load(sys.stdin); print(d["value"][0]["descriptor"] if d.get("value") else "")' 2>/dev/null || true)"

  if [[ -n "$GROUP_DESCRIPTOR" && -n "$USER_DESCRIPTOR" ]]; then
    HTTP="$(curl -sS -o /tmp/azure-membership.json -w '%{http_code}' \
      -H "Authorization: Basic $B64" -X POST \
      "https://vssps.dev.azure.com/$ORG_NAME/_apis/graph/memberships/$GROUP_DESCRIPTOR/$USER_DESCRIPTOR?api-version=7.1-preview.1")"
    case "$HTTP" in
      200|201) echo "    Professor adicionado ao grupo Project Administrators." ;;
      409) echo "    Professor já é membro do grupo." ;;
      *) aviso "Não foi possível adicionar ao grupo (HTTP $HTTP). Adicione manualmente pelo portal." ;;
    esac
  else
    aviso "Não foi possível localizar o professor/grupo via API. Adicione manualmente pelo portal."
  fi
else
  aviso "Não foi possível obter o descriptor do projeto. Adicione o professor manualmente pelo portal."
fi

mkdir -p "$ROOT/docs"
touch "$LINKS_FILE"
grep -v '^AZURE_' "$LINKS_FILE" > "$LINKS_FILE.tmp" 2>/dev/null || true
mv "$LINKS_FILE.tmp" "$LINKS_FILE"
cat >> "$LINKS_FILE" <<EOF
AZURE_ORG_NAME=$ORG_NAME
AZURE_PROJECT_NAME=$PROJECT_NAME
AZURE_PROJECT_URL=$ORG/$PROJECT_NAME
AZURE_REPO_URL=$ORG/$PROJECT_NAME/_git/$REPO_NAME
EOF

echo
echo "==> Azure DevOps configurado."
echo "    Projeto:     $ORG/$PROJECT_NAME"
echo "    Azure Repos: $ORG/$PROJECT_NAME/_git/$REPO_NAME"
echo "    Links salvos em: $LINKS_FILE"
