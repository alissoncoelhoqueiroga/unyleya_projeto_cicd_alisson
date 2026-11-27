# Comandos utilizados — Projeto CI/CD e Azure DevOps

Aluno: **Alisson Queiroga**

> **Estrutura atual:** o projeto desta entrega está em
> `atividade-cicd-azure-devops/projeto/`. Os comandos de clone abaixo são o
> registro do passo original.

Este arquivo registra os comandos Git e Azure DevOps da atividade, na ordem em
que foram executados.

## 1. Fork e clone

Fork feito em <https://github.com/osanam-giordane/azure-voting-app-redis>.

```bash
cd ~/Documentos/unyleya
git clone https://github.com/SEU_USUARIO/azure-voting-app-redis.git
cd azure-voting-app-redis
```

## 2. Criação do novo repositório local

```bash
# Copia o conteúdo para a pasta com o nome da entrega
cd ~/Documentos/unyleya
git clone https://github.com/osanam-giordane/azure-voting-app-redis.git \
  unyleya_projeto_cicd_alisson_queiroga
cd unyleya_projeto_cicd_alisson_queiroga

# Histórico novo, com autoria do aluno
rm -rf .git
git init -b main
git config user.name "Alisson Queiroga"
git config user.email "alisson.queiroga@example.com"

git add .
git commit -m "Entrega da atividade - Azure Voting App (Unyleya)"
```

## 3. Publicação no GitHub

```bash
# Cria o repositório remoto (interface do GitHub ou script)
export GH_USER="SEU_USUARIO"
export GH_TOKEN="ghp_xxxxxxxxxxxxxxxxxxxx"
./scripts/publicar-github.sh
```

Equivalente manual:

```bash
git remote add origin \
  https://github.com/SEU_USUARIO/unyleya_projeto_cicd_alisson_queiroga.git
git push -u origin main
```

## 4. Azure DevOps — criação do projeto

Interface: <https://dev.azure.com> → **New project**

- Nome: `Unyleya_Projeto_DevOps`
- Visibilidade: Private
- Version control: Git
- Work item process: Agile

Equivalente via API (usado pelo script):

```bash
export AZURE_DEVOPS_ORG="https://dev.azure.com/SUA_ORG"
export AZURE_DEVOPS_PAT="SEU_PAT"

curl -u ":$AZURE_DEVOPS_PAT" \
  -H "Content-Type: application/json" \
  -X POST \
  "$AZURE_DEVOPS_ORG/_apis/projects?api-version=7.1-preview.4" \
  -d '{
    "name": "Unyleya_Projeto_DevOps",
    "description": "Entrega Unyleya - Pipeline CI/CD",
    "visibility": "private",
    "capabilities": {
      "versioncontrol": { "sourceControlType": "Git" },
      "processTemplate": {
        "templateTypeId": "6b724908-ef14-45cf-84f8-768b5384da45"
      }
    }
  }'
```

## 5. Integração do repositório com o Azure Repos

```bash
cd ~/Documentos/unyleya/atividade-cicd-azure-devops/projeto

git remote add azure \
  "https://dev.azure.com/SUA_ORG/Unyleya_Projeto_DevOps/_git/unyleya_projeto_cicd_alisson_queiroga"

git push -u azure main
```

O script `scripts/configurar-azure-devops.sh` cria o repositório no Azure Repos
e faz esse push automaticamente.

## 6. Permissão para o professor

No portal do Azure DevOps:

1. Abra o projeto `Unyleya_Projeto_DevOps`;
2. **Project Settings** → **Permissions** → **Users**;
3. **Add user** → `osanam.giordane@osanamgiordane.com.br`;
4. Selecione o grupo **Project Administrators** (ou **Contributors**);
5. **Add**.

Via API, o script tenta:

```bash
curl -u ":$AZURE_DEVOPS_PAT" \
  -H "Content-Type: application/json" \
  -X POST \
  "https://vsaex.dev.azure.com/SUA_ORG/_apis/userentitlements?api-version=7.1-preview.3" \
  -d '{
    "accessLevel": { "accountLicenseType": "express" },
    "user": { "principalName": "osanam.giordane@osanamgiordane.com.br" }
  }'
```

## 7. Verificação final

```bash
git log --oneline --decorate
git remote -v
git status
```

Links esperados:

- Fork: `https://github.com/SEU_USUARIO/azure-voting-app-redis`
- Repositório: `https://github.com/SEU_USUARIO/unyleya_projeto_cicd_alisson_queiroga`
- Projeto Azure DevOps: `https://dev.azure.com/SUA_ORG/Unyleya_Projeto_DevOps`
- Azure Repos: `https://dev.azure.com/SUA_ORG/Unyleya_Projeto_DevOps/_git/unyleya_projeto_cicd_alisson_queiroga`
