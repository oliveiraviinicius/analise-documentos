# Revisor de código com IA (Etapa 3)

Roda antes de cada commit (`.githooks/pre-commit`), revisa o que está no stage com o Ollama e **bloqueia o commit se o veredito for PROBLEMA**.

## Ativar (uma vez por clone)

```bash
brew install jq                                                  # usado pelo script para montar e ler JSON
chmod +x .githooks/pre-commit scripts/revisor/revisar-commit.sh  # permissão de execução
git config core.hooksPath .githooks                              # liga os hooks do projeto
```

Pré-requisito: `ollama serve` rodando em outra aba.

## Usar

```bash
git commit -m "..."                                   # revisão automática; PROBLEMA bloqueia
git commit --no-verify -m "..."                       # passa por cima do bloqueio (pula os hooks)
REVISOR_DESLIGADO=1 git commit -m "..."               # desliga só o revisor neste commit
REVISOR_BLOQUEIA="PROBLEMA ATENCAO" git commit -m ""  # bloqueia também quando o veredito for ATENCAO
REVISOR_TIMEOUT=300 git commit -m "..."               # espera até 300 s pela IA (padrão: 180)
REVISOR_MODELO=outro-modelo git commit -m "..."       # usa outro modelo do Ollama
./scripts/revisor/revisar-commit.sh                   # revisa o último commit, sem bloquear nada
code .revisoes/ultima.md                              # abre o relatório mais recente
```

O custo: o commit espera a IA (uns 20 a 60 s neste Mac).
Se o Ollama estiver desligado, a IA demorar demais ou responder errado, o commit segue sem revisão (fail-open).

## Arquivos

| Arquivo | Papel |
|---|---|
| `.githooks/pre-commit` | Chama o revisor antes do commit |
| `scripts/revisor/revisar-commit.sh` | Monta o diff, chama o Ollama, grava o relatório e decide se bloqueia |
| `scripts/revisor/prompt.md` | Instruções do revisor (o que procurar e regras) |
| `scripts/revisor/schema.json` | Formato JSON obrigatório da resposta (structured output) |
| `.revisoes/` | Relatórios gerados (fora do Git) |
