# Contexto da entrega — Projeto CI/CD e Azure DevOps

**Aluno:** Alisson Queiroga
**Curso:** Pós-graduação em Engenharia DevOps — Unyleya
**Atualizado em:** 27/11/2026

Este arquivo é o ponto de retomada. Leia primeiro, depois siga o
[`COMO-PUBLICAR.md`](COMO-PUBLICAR.md).

## 1. O que a atividade pede

1. Fork de `https://github.com/osanam-giordane/azure-voting-app-redis`;
2. Clone do repositório para o PC;
3. Criação do repositório `unyleya_projeto_cicd_alisson_queiroga`;
4. Commit do código local para o novo repositório;
5. Criação do projeto `Unyleya_Projeto_DevOps` no Azure DevOps;
6. Integração do repositório criado com o Azure Repos;
7. Permissão para a conta `osanam.giordane@osanamgiordane.com.br`;
8. Envio de um PDF com as evidências no AVA.

## 2. Estado atual

| Item | Situação |
|---|---|
| Código local | **pronto** em `unyleya_projeto_cicd_alisson_queiroga/` |
| Commit local | **pronto** (3 commits, autoria Alisson Queiroga) |
| Branch | `main` |
| Aplicação local | **validada** — `docker compose up` + `HTTP 200` em `localhost:8080` |
| Relatório | **pronto** — `docs/entrega-alisson-queiroga.pdf` (4 páginas) |
| Scripts de publicação | **prontos** — `scripts/publicar-tudo.sh` |
| Fork no GitHub | **pendente** (exige token) |
| Repositório no GitHub | **pendente** (exige token) |
| Projeto no Azure DevOps | **pendente** (exige PAT) |
| Azure Repos | **pendente** (exige PAT) |
| Permissão do professor | **pendente** (script tenta; fallback manual) |
| PDF com links reais | **pendente** (gerado após publicar) |

> O PDF atual é o relatório da atividade, mas ainda usa placeholders
> (`SEU_USUARIO`, `SUA_ORG`). Depois da publicação, o script
> `scripts/publicar-tudo.sh` regenera o PDF com as URLs reais.

## 3. Onde está cada coisa

```
/home/felipe/Documentos/unyleya/unyleya_projeto_cicd_alisson_queiroga/
├── README-ENTREGA.md          # visão geral da entrega
├── COMO-PUBLICAR.md           # passo a passo de publicação
├── CONTEXTO.md                # este arquivo
├── PROMPT-OUTRA-MAQUINA.md    # prompt pronto para retomar em outro agente
├── docs/
│   ├── entrega-alisson-queiroga.pdf   # PDF da entrega
│   ├── entrega.html                   # fonte do PDF
│   ├── COMANDOS.md                    # comandos Git/Azure
│   ├── links.env.example              # modelo das URLs
│   └── evidencias/                    # prints opcionais
└── scripts/
    ├── publicar-tudo.sh               # executa tudo (recomendado)
    ├── publicar-github.sh             # fork + repo + push
    ├── configurar-azure-devops.sh     # projeto + Azure Repos + permissão
    ├── gerar-pdf.sh                   # gera o PDF
    └── verificar-ambiente.sh          # checa pré-requisitos
```

## 4. Continuar em outra máquina

### 4.1 Copiar o projeto

Use o ZIP `unyleya_projeto_cicd_alisson_queiroga.zip` (na pasta
`/home/felipe/Documentos/unyleya/`) ou clone/copie a pasta inteira,
incluindo o `.git`.

### 4.2 Instalar os pré-requisitos

Obrigatórios:

- `git`
- `curl`
- `python3`

Para gerar o PDF:

- LibreOffice (`soffice` ou `libreoffice`)

Opcional (para validar a aplicação):

- Docker + Docker Compose

No Ubuntu/Debian:

```bash
sudo apt update
sudo apt install -y git curl python3 libreoffice
```

No Fedora:

```bash
sudo dnf install -y git curl python3 libreoffice
```

No Arch/CachyOS:

```bash
sudo pacman -S --needed git curl python libreoffice-fresh
```

### 4.3 Verificar o ambiente

```bash
cd unyleya_projeto_cicd_alisson_queiroga
./scripts/verificar-ambiente.sh
```

### 4.4 Criar o arquivo de credenciais

Fora do repositório:

```bash
mkdir -p ~/.config/unyleya
cat > ~/.config/unyleya/credentials.env <<'EOF'
GH_USER=seu-usuario
GH_TOKEN=ghp_xxxxxxxxxxxxxxxxxxxx
AZURE_DEVOPS_ORG=https://dev.azure.com/sua-organizacao
AZURE_DEVOPS_PAT=xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx
EOF
chmod 600 ~/.config/unyleya/credentials.env
```

### 4.5 Publicar

```bash
./scripts/publicar-tudo.sh
```

O script faz fork, repositório, push, projeto Azure DevOps, Azure Repos,
tentativa de permissão do professor e geração do PDF final.

### 4.6 Conferir e enviar

```bash
cat docs/links.env
ls -lh docs/entrega-alisson-queiroga.pdf
```

Envie no AVA o PDF `docs/entrega-alisson-queiroga.pdf` e os links.

## 5. Cuidados

- **Nunca** coloque tokens no chat, no repositório ou no PDF.
- O arquivo `~/.config/unyleya/credentials.env` deve ter permissão `600`.
- `docs/links.env` contém apenas URLs e é ignorado pelo Git.
- Se a API não localizar o professor, adicione manualmente:
  **Project Settings → Permissions → Users → Add user**.
- Não invente links: se a publicação não rodou, gere o PDF só depois.

## 6. Verificações úteis

```bash
git log --oneline --decorate
git status
git remote -v
./scripts/verificar-ambiente.sh
```

## 7. Checklist final

- [x] Código clonado e commitado localmente;
- [x] Aplicação validada localmente (HTTP 200);
- [x] Scripts de publicação prontos;
- [x] PDF do relatório gerado;
- [ ] Fork no GitHub;
- [ ] Repositório `unyleya_projeto_cicd_alisson_queiroga` publicado;
- [ ] Projeto `Unyleya_Projeto_DevOps` criado;
- [ ] Repositório integrado ao Azure Repos;
- [ ] Permissão para `osanam.giordane@osanamgiordane.com.br`;
- [ ] PDF final com links reais;
- [ ] Envio no AVA.
