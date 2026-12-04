#!/usr/bin/env bash
# Revisor de commits com IA local (Ollama).
# Uso: chamado pelo hook .githooks/post-commit, ou manualmente para revisar o último commit:
#   ./scripts/revisor/revisar-commit.sh
#
# Configuração por variáveis de ambiente (opcionais):
#   REVISOR_MODELO     modelo do Ollama              (padrão: qwen3.5:4b)
#   OLLAMA_URL         endereço do Ollama            (padrão: http://localhost:11434)
#   REVISOR_MAX_CHARS  tamanho máximo do diff enviado (padrão: 12000)
set -euo pipefail

# Commits feitos pela interface do VS Code podem vir com um PATH reduzido
export PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"

MODELO="${REVISOR_MODELO:-qwen3.5:4b}"
OLLAMA_URL="${OLLAMA_URL:-http://localhost:11434}"
MAX_CHARS="${REVISOR_MAX_CHARS:-12000}"

DIR_SCRIPT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
RAIZ="$(git rev-parse --show-toplevel)"
DIR_SAIDA="$RAIZ/.revisoes"
mkdir -p "$DIR_SAIDA"

COMMIT="$(git rev-parse --short HEAD)"
MENSAGEM="$(git log -1 --pretty=%s)"
ARQUIVO="$DIR_SAIDA/$(date +%Y%m%d-%H%M%S)-$COMMIT.md"

# Notificação do macOS. Os textos vão como argumentos, então aspas na mensagem não quebram nada.
notificar() {
  osascript - "$1" "$2" >/dev/null 2>&1 <<'APPLESCRIPT' || true
on run argv
  display notification (item 2 of argv) with title "Revisor IA" subtitle (item 1 of argv)
end run
APPLESCRIPT
}

command -v jq >/dev/null || { notificar "Erro" "jq não encontrado. Rode: brew install jq"; exit 0; }

if ! curl -sf --max-time 3 "$OLLAMA_URL/api/tags" >/dev/null; then
  notificar "Commit $COMMIT não revisado" "Ollama não está rodando (ollama serve)"
  exit 0
fi

# 1. O que mudou no commit (sem arquivos binários ou gerados)
DIFF="$(git show --no-color --unified=3 --format= HEAD -- . \
  ':(exclude)*.pdf' ':(exclude)*.png' ':(exclude)*.jpg' \
  ':(exclude)mvnw' ':(exclude)mvnw.cmd' ':(exclude).mvn/**')"

if [ -z "$DIFF" ]; then
  notificar "Commit $COMMIT" "Nada para revisar (só arquivos ignorados)"
  exit 0
fi

TRUNCADO=0
if [ "${#DIFF}" -gt "$MAX_CHARS" ]; then
  DIFF="${DIFF:0:$MAX_CHARS}"$'\n[... diff truncado: o commit é maior que o limite ...]'
  TRUNCADO=1
fi

notificar "Revisando $COMMIT..." "$MENSAGEM"

# 2. Monta a chamada: instruções (prompt.md) + diff, pedindo a resposta no formato de schema.json
REQUISICAO="$(jq -n \
  --arg modelo "$MODELO" \
  --arg sistema "$(cat "$DIR_SCRIPT/prompt.md")" \
  --arg mensagem "$MENSAGEM" \
  --arg diff "$DIFF" \
  --slurpfile schema "$DIR_SCRIPT/schema.json" \
  '{
     model: $modelo,
     stream: false,
     think: false,
     format: $schema[0],
     options: { temperature: 0.2, num_ctx: 8192 },
     messages: [
       { role: "system", content: $sistema },
       { role: "user",   content: ("Mensagem do commit: " + $mensagem + "\n\nDiff:\n" + $diff) }
     ]
   }')"

INICIO=$(date +%s)
RESPOSTA="$(curl -sS --max-time 600 "$OLLAMA_URL/api/chat" -d "$REQUISICAO" || true)"
DURACAO=$(( $(date +%s) - INICIO ))

ERRO="$(printf '%s' "$RESPOSTA" | jq -r '.error // empty' 2>/dev/null || true)"
CONTEUDO="$(printf '%s' "$RESPOSTA" | jq -r '.message.content // empty' 2>/dev/null || true)"

if [ -n "$ERRO" ] || ! printf '%s' "$CONTEUDO" | jq -e . >/dev/null 2>&1; then
  {
    echo "# Revisão do commit $COMMIT: falhou"
    echo
    echo "Erro: ${ERRO:-a resposta não veio no formato JSON esperado}"
    echo
    echo '```'
    printf '%s\n' "$RESPOSTA"
    echo '```'
  } > "$ARQUIVO"
  cp "$ARQUIVO" "$DIR_SAIDA/ultima.md"
  notificar "Commit $COMMIT: revisão falhou" "${ERRO:-Resposta inválida. Veja .revisoes/ultima.md}"
  exit 0
fi

# 3. Transforma o JSON da IA num relatório em Markdown
{
  echo "# Revisão do commit $COMMIT"
  echo
  echo "- **Mensagem:** $MENSAGEM"
  echo "- **Modelo:** $MODELO ($DURACAO s)"
  echo "- **Data:** $(date '+%d/%m/%Y %H:%M')"
  [ "$TRUNCADO" = "1" ] && echo "- **Atenção:** diff truncado em $MAX_CHARS caracteres; parte do commit não foi revisada."
  echo
  printf '%s' "$CONTEUDO" | jq -r '
    "## Veredito: \(.veredito)\n\n\(.resumo)\n\n## Achados\n\n" +
    (if (.achados | length) == 0 then "Nenhum achado."
     else (.achados | map(
       "- **[\(.severidade)]** `\(.arquivo)`: \(.descricao)\n  - Sugestão: \(.sugestao)"
     ) | join("\n")) end)'
  echo
  echo "---"
  echo "_A IA sugere, uma pessoa decide: confira cada achado antes de agir._"
} > "$ARQUIVO"
cp "$ARQUIVO" "$DIR_SAIDA/ultima.md"

VEREDITO="$(printf '%s' "$CONTEUDO" | jq -r '.veredito')"
QTD="$(printf '%s' "$CONTEUDO" | jq -r '.achados | length')"
notificar "Commit $COMMIT: $VEREDITO" "$QTD achado(s). Abra .revisoes/ultima.md"
