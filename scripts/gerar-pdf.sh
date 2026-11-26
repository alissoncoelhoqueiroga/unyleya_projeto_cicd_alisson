#!/usr/bin/env bash
# Gera o PDF final da entrega a partir de docs/entrega.html.
# Usa docs/links.env (gerado pelos scripts de publicação) e inclui as imagens
# que existirem em docs/evidencias/.
#
# Uso:
#   ./scripts/gerar-pdf.sh

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DOCS="$ROOT/docs"
TEMPLATE="$DOCS/entrega.html"
FINAL_HTML="$DOCS/entrega-final.html"
PDF="$DOCS/entrega-alisson-queiroga.pdf"

erro() { echo "ERRO: $*" >&2; exit 1; }

command -v python3 >/dev/null 2>&1 || erro "python3 não encontrado."
SOFFICE="$(command -v soffice 2>/dev/null || command -v libreoffice 2>/dev/null || true)"
[[ -n "$SOFFICE" ]] || erro "LibreOffice (soffice) não encontrado. Instale libreoffice ou gere o PDF em outra máquina."
[[ -f "$TEMPLATE" ]] || erro "Template não encontrado: $TEMPLATE"

# Carrega os links reais, se existirem.
if [[ -f "$DOCS/links.env" ]]; then
  set -a
  # shellcheck disable=SC1091
  source "$DOCS/links.env"
  set +a
else
  echo "AVISO: docs/links.env não encontrado; usando placeholders."
fi

export GITHUB_FORK_URL="${GITHUB_FORK_URL:-https://github.com/SEU_USUARIO/azure-voting-app-redis}"
export GITHUB_REPO_URL="${GITHUB_REPO_URL:-https://github.com/SEU_USUARIO/unyleya_projeto_cicd_alisson_queiroga}"
export AZURE_PROJECT_URL="${AZURE_PROJECT_URL:-https://dev.azure.com/SUA_ORG/Unyleya_Projeto_DevOps}"
export AZURE_REPO_URL="${AZURE_REPO_URL:-https://dev.azure.com/SUA_ORG/Unyleya_Projeto_DevOps/_git/unyleya_projeto_cicd_alisson_queiroga}"
export DATA="${DATA:-$(date +%d/%m/%Y)}"

python3 - "$TEMPLATE" "$FINAL_HTML" <<'PY'
import os
import re
import sys

template, final = sys.argv[1], sys.argv[2]
base = os.path.dirname(os.path.abspath(template))

with open(template, encoding="utf-8") as fh:
    html = fh.read()

for key in ("GITHUB_FORK_URL", "GITHUB_REPO_URL", "AZURE_PROJECT_URL",
            "AZURE_REPO_URL", "DATA"):
    html = html.replace("{{%s}}" % key, os.environ.get(key, ""))

# Remove figuras cuja imagem não existe.
def remover_figura(match):
    caminho = os.path.join(base, match.group(1))
    return match.group(0) if os.path.isfile(caminho) else ""

html = re.sub(
    r'<figure class="evidencia" data-img="([^"]+)">.*?</figure>\s*',
    remover_figura,
    html,
    flags=re.S,
)

# Garante que o LibreOffice carregue as imagens com caminho absoluto.
def absoluto(match):
    rel = match.group(1)
    caminho = os.path.join(base, rel)
    if os.path.isfile(caminho):
        return 'src="file://%s"' % caminho
    return match.group(0)

html = re.sub(r'src="((?:evidencias|img)/[^"]+)"', absoluto, html)

with open(final, "w", encoding="utf-8") as fh:
    fh.write(html)

print("HTML final gerado:", final)
PY

echo "==> Convertendo para PDF..."
cd "$DOCS"
"$SOFFICE" --headless --convert-to pdf --outdir "$DOCS" "$FINAL_HTML" >/dev/null 2>&1
[[ -f "${FINAL_HTML%.html}.pdf" ]] || erro "LibreOffice não gerou o PDF."
mv -f "${FINAL_HTML%.html}.pdf" "$PDF"

echo "==> PDF gerado: $PDF"
ls -lh "$PDF"
