# Prompt para retomar em outra máquina

Copie o bloco abaixo e cole no agente de outra máquina (OpenCode, Claude Code,
Codex etc.). Antes, copie a pasta `unyleya_projeto_cicd_alisson_queiroga/` ou o
ZIP para essa máquina.

---

```text
Estou retomando a entrega da atividade de CI/CD e Azure DevOps da Unyleya.
O aluno é Alisson Queiroga.

A pasta do projeto é `unyleya_projeto_cicd_alisson_queiroga/`. Leia primeiro:
- CONTEXTO.md
- COMO-PUBLICAR.md
- README-ENTREGA.md
- docs/COMANDOS.md

Estado atual:
- Código já clonado do repositório osanam-giordane/azure-voting-app-redis;
- Commit local na branch main, autoria Alisson Queiroga;
- Scripts de publicação prontos em scripts/;
- PDF em docs/entrega-alisson-queiroga.pdf (ainda com placeholders);
- Fork no GitHub, repositório no GitHub, projeto no Azure DevOps, Azure Repos
  e permissão do professor AINDA NÃO foram publicados;
- A aplicação foi validada localmente com HTTP 200.

Sua tarefa:
1. Rode `./scripts/verificar-ambiente.sh` e confira git, curl, python3 e
   LibreOffice.
2. Verifique `git status`, `git log --oneline` e a branch main.
3. Se existir `~/.config/unyleya/credentials.env`, rode:
   `./scripts/publicar-tudo.sh`
   Isso deve criar o fork, o repositório, o projeto Azure DevOps, o Azure Repos,
   tentar dar permissão ao professor e gerar o PDF com links reais.
4. Se o arquivo de credenciais NÃO existir, NÃO invente links e NÃO peça tokens
   no chat. Explique que o usuário precisa criar o arquivo com:
   GH_USER, GH_TOKEN, AZURE_DEVOPS_ORG, AZURE_DEVOPS_PAT
   (formato em COMO-PUBLICAR.md) e rode novamente.
5. Depois de publicar, confirme:
   - URL do fork;
   - URL do repositório no GitHub;
   - URL do projeto Unyleya_Projeto_DevOps;
   - URL do Azure Repos;
   - se o professor osanam.giordane@osanamgiordane.com.br foi adicionado
     (se a API falhar, oriente o passo manual no portal);
   - se docs/entrega-alisson-queiroga.pdf foi regenerado com os links reais.
6. Não commite tokens, senhas, ~/.config ou docs/links.env.
7. Ao final, entregue um resumo curto com os links e o caminho do PDF.
```
