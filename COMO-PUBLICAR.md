# Como publicar a entrega (passo a passo)

Aluno: **Alisson Queiroga**

O código já está pronto e commitado localmente. Faltam apenas as etapas que
exigem a sua conta no GitHub e no Azure DevOps.

## 1. Criar os tokens

### GitHub

1. Acesse <https://github.com/settings/tokens>;
2. **Generate new token (classic)**;
3. Marque o escopo **repo**;
4. Gere e copie o token (`ghp_...`).

### Azure DevOps

1. Acesse <https://dev.azure.com>;
2. Clique no ícone de usuário → **Personal access tokens** → **New Token**;
3. Marque os escopos:
   - **Project and Team** (read, write, manage);
   - **Code** (read, write, manage);
   - **Graph** (read, write, manage);
   - **Identity** (read, write, manage);
   - **User Entitlements** (read, write, manage);
4. Gere e copie o token.

## 2. Criar o arquivo local de credenciais

O arquivo fica **fora do repositório** e não é versionado:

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

> `AZURE_DEVOPS_ORG` é a URL da sua organização, por exemplo
> `https://dev.azure.com/alissonqueiroga`.

## 3. Executar a publicação

```bash
cd ~/Documentos/unyleya/unyleya_projeto_cicd_alisson_queiroga
./scripts/publicar-tudo.sh
```

O script executa, nesta ordem:

1. fork de `osanam-giordane/azure-voting-app-redis`;
2. criação do repositório `unyleya_projeto_cicd_alisson_queiroga`;
3. push da branch `main` para o GitHub;
4. criação do projeto `Unyleya_Projeto_DevOps`;
5. criação do repositório no Azure Repos e push da `main`;
6. convite/permissão para `osanam.giordane@osanamgiordane.com.br`;
7. geração do PDF final com os links reais.

## 4. Verificar e enviar

```bash
cat docs/links.env
ls -lh docs/entrega-alisson-queiroga.pdf
```

Confira no navegador:

- <https://github.com/SEU_USUARIO/unyleya_projeto_cicd_alisson_queiroga>
- <https://dev.azure.com/SUA_ORG/Unyleya_Projeto_DevOps>

Envie no AVA o PDF `docs/entrega-alisson-queiroga.pdf` e os links.

## 5. Se a permissão do professor falhar

A API pode não localizar contas externas. Faça manualmente:

1. Abra o projeto `Unyleya_Projeto_DevOps`;
2. **Project Settings** → **Permissions** → **Users**;
3. **Add user** → `osanam.giordane@osanamgiordane.com.br`;
4. Marque **Project Administrators** (ou **Contributors**);
5. **Add**.

Depois, tire um print dessa tela e salve em
`docs/evidencias/azure-permissao.png`; rode `./scripts/gerar-pdf.sh` novamente.

## 6. Prints opcionais

Salve em `docs/evidencias/` com estes nomes para aparecerem no PDF:

| Arquivo | Conteúdo |
|---|---|
| `github-fork.png` | fork na sua conta |
| `github-repo.png` | repositório criado |
| `azure-project.png` | projeto no Azure DevOps |
| `azure-repo.png` | repositório no Azure Repos |
| `azure-permissao.png` | permissão do professor |
| `app-local.png` | aplicação em `localhost:8080` |

Depois rode:

```bash
./scripts/gerar-pdf.sh
```

As imagens ausentes são removidas automaticamente do PDF.
