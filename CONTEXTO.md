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
| Código local | **pronto** em `projeto/` (dentro de `atividade-cicd-azure-devops/`) |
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
/home/felipe/Documentos/unyleya/atividade-cicd-azure-devops/
├── LEIA-ME.md                 # visão geral da pasta
├── projeto/                   # repositório completo (com .git)
│   ├── README-ENTREGA.md      # visão geral da entrega
│   ├── COMO-PUBLICAR.md       # passo a passo de publicação
│   ├── CONTEXTO.md            # este arquivo
│   ├── PROMPT-OUTRA-MAQUINA.md
│   ├── docs/
│   │   ├── entrega-alisson-queiroga.pdf
│   │   ├── entrega.html
│   │   ├── COMANDOS.md
│   │   ├── links.env.example
│   │   └── evidencias/
│   └── scripts/
│       ├── publicar-tudo.sh
│       ├── publicar-github.sh
│       ├── configurar-azure-devops.sh
│       ├── gerar-pdf.sh
│       └── verificar-ambiente.sh
└── pacote/
    ├── atividade-cicd-azure-devops.zip
    └── atividade-cicd-azure-devops.zip.sha256
```

## 4. Continuar em outra máquina

### 4.1 Copiar o projeto

Use o ZIP `pacote/atividade-cicd-azure-devops.zip` (dentro de
`atividade-cicd-azure-devops/`) ou clone/copie a pasta `projeto/` inteira,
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
cd atividade-cicd-azure-devops/projeto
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
