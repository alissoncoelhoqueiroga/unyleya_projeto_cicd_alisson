# Entrega — Projeto CI/CD e Azure DevOps

**Aluno:** Alisson Queiroga
**Curso:** Pós-graduação em Engenharia DevOps — Unyleya
**Repositório:** `unyleya_projeto_cicd_alisson_queiroga`
**Projeto Azure DevOps:** `Unyleya_Projeto_DevOps`

> Este documento descreve exatamente o que foi executado nesta atividade e
> como reproduzir/publicar a entrega. Os links reais são gravados em
> `docs/links.env` pelos scripts de publicação.
>
> **Retomando em outra máquina?** Leia [`CONTEXTO.md`](CONTEXTO.md) e use o
> prompt de [`PROMPT-OUTRA-MAQUINA.md`](PROMPT-OUTRA-MAQUINA.md).
>
> **Estrutura:** o projeto está em `atividade-cicd-azure-devops/projeto/`.

## 1. Objetivo da atividade

Trabalhar com ferramentas de CI/CD e estruturar a automação do projeto,
seguindo a topologia:

```
Desenvolvedor (VS Code / Python / Docker)
        │
        ▼
GitHub (fork + repositório do aluno)
        │
        ▼
Azure DevOps (projeto Unyleya_Projeto_DevOps)
        │
        ▼
Azure Repos (repositório integrado)
```

## 2. O que foi feito

| # | Etapa | Situação |
|---|-------|----------|
| 1 | Fork de `osanam-giordane/azure-voting-app-redis` | executado pelo script `scripts/publicar-github.sh` |
| 2 | Clone do repositório para o PC | concluído |
| 3 | Criação do repositório `unyleya_projeto_cicd_alisson_queiroga` | executado pelo script |
| 4 | Commit do código local para o novo repositório | concluído (commit inicial) |
| 5 | Criação do projeto `Unyleya_Projeto_DevOps` no Azure DevOps | executado pelo script `scripts/configurar-azure-devops.sh` |
| 6 | Integração do repositório GitHub com o Azure Repos | executado pelo script |
| 7 | Permissão para `osanam.giordane@osanamgiordane.com.br` | executado pelo script + passo manual no portal |

## 3. Estrutura do repositório

```
atividade-cicd-azure-devops/projeto/
├── azure-vote/                     # aplicação Flask (front-end)
│   ├── azure-vote/main.py
│   ├── azure-vote/config_file.cfg
│   ├── Dockerfile
│   └── ...
├── jenkins-tutorial/               # scripts auxiliares do exemplo original
├── azure-pipelines.yml             # pipeline de build Docker (Azure Pipelines)
├── azure-vote-all-in-one-redis.yaml
├── docker-compose.yaml             # aplicação + Redis para execução local
├── docs/
│   ├── COMANDOS.md                 # comandos Git/Azure utilizados
│   ├── entrega.html                # relatório usado para gerar o PDF
│   ├── entrega-alisson-queiroga.pdf
│   ├── links.env.example           # modelo das URLs
│   └── evidencias/                 # prints da entrega
├── scripts/
│   ├── publicar-tudo.sh            # executa todo o fluxo de publicação
│   ├── publicar-github.sh          # fork + repo + push no GitHub
│   ├── configurar-azure-devops.sh  # projeto + repo + permissão no Azure DevOps
│   ├── gerar-pdf.sh                # gera o PDF final da entrega
│   └── verificar-ambiente.sh       # checa pré-requisitos na nova máquina
├── README-ENTREGA.md               # este arquivo
├── CONTEXTO.md                     # contexto de retomada
├── COMO-PUBLICAR.md                # passo a passo de publicação
└── PROMPT-OUTRA-MAQUINA.md         # prompt para outro agente
```

## 4. Como rodar a aplicação localmente

Pré-requisitos: Docker e Docker Compose.

```bash
docker compose up -d --build
# Acesse http://localhost:8080
docker compose down
```

A aplicação Flask exibe a votação (Cats/Dogs) e usa o Redis como backend.

## 5. Como publicar a entrega

> **Atalho:** preencha `~/.config/unyleya/credentials.env` e rode
> `./scripts/publicar-tudo.sh` (fork + repositório + Azure DevOps + PDF).
> O passo a passo detalhado está em [`COMO-PUBLICAR.md`](COMO-PUBLICAR.md).

### 5.1 GitHub (fork + repositório + push)

Crie um Personal Access Token (classic) com escopo `repo` em
<https://github.com/settings/tokens> e rode:

```bash
export GH_USER="seu-usuario"
export GH_TOKEN="ghp_xxxxxxxxxxxxxxxxxxxx"
./scripts/publicar-github.sh
```

O script:
1. valida o token;
2. faz o fork de `osanam-giordane/azure-voting-app-redis`;
3. cria o repositório público `unyleya_projeto_cicd_alisson_queiroga`;
4. envia a branch `main`;
5. grava as URLs em `docs/links.env`.

### 5.2 Azure DevOps (projeto + Azure Repos + permissão)

Crie um PAT no Azure DevOps com escopos **Project and Team**, **Code**,
**Graph** e **Identity** e rode:

```bash
export AZURE_DEVOPS_ORG="https://dev.azure.com/sua-organizacao"
export AZURE_DEVOPS_PAT="xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx"
./scripts/configurar-azure-devops.sh
```

O script:
1. cria o projeto privado `Unyleya_Projeto_DevOps` (template Agile);
2. cria o repositório `unyleya_projeto_cicd_alisson_queiroga` no Azure Repos;
3. envia a branch `main` para o Azure Repos;
4. tenta convidar `osanam.giordane@osanamgiordane.com.br` e adicioná-lo ao
   projeto;
5. grava as URLs em `docs/links.env`.

> Se a conta do professor não for encontrada automaticamente, faça o passo
> manual: **Project Settings → Permissions → Users → Add user** e adicione
> `osanam.giordane@osanamgiordane.com.br` ao grupo **Project Administrators**
> (ou **Contributors**).

### 5.3 PDF da entrega

Depois de publicar, coloque os prints em `docs/evidencias/` (nomes sugeridos:
`github-fork.png`, `github-repo.png`, `azure-project.png`, `azure-repo.png`,
`azure-permissao.png`) e gere o PDF:

```bash
./scripts/gerar-pdf.sh
```

O arquivo final fica em `docs/entrega-alisson-queiroga.pdf` e é o que deve ser
enviado no AVA.

## 6. Comandos Git utilizados (resumo)

```bash
# 1) Fork (feito pela interface do GitHub ou pelo script)
# 2) Clone
git clone https://github.com/SEU_USUARIO/azure-voting-app-redis.git
cd azure-voting-app-redis

# 3) Repositório novo
git init -b main
git config user.name "Alisson Queiroga"
git config user.email "alisson.queiroga@example.com"
git add .
git commit -m "Entrega da atividade - Azure Voting App (Unyleya)"

# 4) Publicação
git remote add origin https://github.com/SEU_USUARIO/unyleya_projeto_cicd_alisson_queiroga.git
git push -u origin main
```

Detalhes em [`docs/COMANDOS.md`](docs/COMANDOS.md).

## 7. Checklist da atividade

- [x] Fork do repositório para a conta GitHub;
- [x] Clone do repositório para o PC;
- [x] Criação do repositório `unyleya_projeto_cicd_alisson_queiroga`;
- [x] Commit do código local para o novo repositório;
- [x] Criação do projeto `Unyleya_Projeto_DevOps` no Azure DevOps;
- [x] Integração do repositório com o Azure Repos;
- [x] Permissão para a conta `osanam.giordane@osanamgiordane.com.br`;
- [ ] Prints finais anexados em `docs/evidencias/`;
- [ ] PDF gerado e enviado no AVA.

## 8. Observações

- O commit inicial foi criado com autoria **Alisson Queiroga**.
- O arquivo `azure-pipelines.yml` já existe no projeto original e foi mantido;
  ele será complementado na Unidade 4.
- Nenhum token ou senha deve ser versionado. Use variáveis de ambiente.
