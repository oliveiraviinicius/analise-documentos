# Git e GitHub

## Configuração (uma vez por máquina)

```bash
git config --global user.name "Seu Nome"           # nome que aparece nos commits
git config --global user.email "email@exemplo.com" # e-mail dos commits
git config --global init.defaultBranch main        # branch padrão "main" em repositórios novos
git config --global --list                         # mostra toda a configuração global
git config user.email "outro@exemplo.com"          # sem --global: vale só para o repositório atual
```

## Dia a dia

```bash
git status                     # o que mudou, o que está no stage e o que não está versionado
git add .                      # coloca todas as mudanças no stage
git add caminho/Arquivo.java   # coloca só um arquivo no stage
git commit -m "Mensagem"       # cria o commit com o que está no stage
git commit -am "Mensagem"      # add + commit dos arquivos JÁ versionados (não pega arquivos novos)
git log --oneline              # histórico resumido, um commit por linha
git log --oneline -5           # só os 5 últimos
git diff                       # mudanças ainda fora do stage
git diff --cached              # mudanças no stage (o que vai entrar no próximo commit)
git show HEAD                  # o que o último commit mudou
git push                       # envia os commits para o GitHub
git rm caminho/arquivo         # apaga o arquivo e já registra a remoção no stage
```

## Desfazer

```bash
git restore Arquivo.java          # descarta mudanças não commitadas do arquivo
git restore --staged Arquivo.java # tira o arquivo do stage (mantém a mudança)
git reset --soft HEAD~1           # desfaz o último commit, mantendo as mudanças no stage
git reset --hard HEAD~1           # desfaz o último commit E APAGA as mudanças (cuidado: sem volta)
git commit --amend -m "Nova msg"  # corrige a mensagem do último commit (só se ainda não fez push)
```

Regra: depois de `git push`, não reescreva o histórico (`reset`, `--amend`). Faça um commit novo corrigindo.

## Hooks

```bash
git config core.hooksPath .githooks       # usa os hooks versionados em .githooks/ (uma vez por clone)
git config core.hooksPath                 # mostra qual pasta de hooks está ativa
git commit --no-verify -m "..."           # pula os hooks de pré-commit (padrão do Git)
REVISOR_DESLIGADO=1 git commit -m "..."   # desliga só o revisor com IA neste commit
```

Hooks em `.git/hooks/` não vão para o repositório; por isso usamos `.githooks/` + `core.hooksPath`.

## GitHub CLI (gh)

```bash
brew install gh                                                  # instala o GitHub CLI
gh auth login                                                    # login (GitHub.com > HTTPS > navegador)
gh repo create analise-documentos --private --source=. --push    # cria repo privado e envia o código
gh repo view --web                                               # abre o repositório no navegador
```
