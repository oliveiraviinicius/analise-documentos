#!/usr/bin/env bash
# Revisor de código com IA local (Ollama).
#
# Modos:
#   ./scripts/revisor/revisar-commit.sh           revisa o último commit (HEAD), só informa
#   ./scripts/revisor/revisar-commit.sh --staged  revisa o que está no stage; usado pelo hook pre-commit
#                                                 sai com código 1 (bloqueia o commit) se o veredito for PROBLEMA
#
# Para passar por cima do bloqueio num commit específico:
#   git commit --no-verify -m "..."        (pula todos os hooks de pré-commit)
#   REVISOR_DESLIGADO=1 git commit -m "..." (desliga só o revisor)
#
# Configuração por variáveis de ambiente (opcionais):
#   REVISOR_MODELO     modelo do Ollama               (padrão: qwen3.5:4b)
#   OLLAMA_URL         endereço do Ollama             (padrão: http://localhost:11434)
#   REVISOR_MAX_CHARS  tamanho máximo do diff enviado (padrão: 12000)
#   REVISOR_TIMEOUT    segundos de espera pela IA     (padrão: 180)
#   REVISOR_BLOQUEIA   vereditos que bloqueiam o commit, separados por espaço (padrão: PROBLEMA)
set -uo pipefail

# Commits feitos pela interface do VS Code podem vir com um PATH reduzido
export PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"

MODO="commit"
[ "${1:-}" = "--staged" ] && MODO="staged"

MODELO="${REVISOR_MODELO:-qwen3.5:4b}"
OLLAMA_URL="${OLLAMA_URL:-http://localhost:11434}"
MAX_CHARS="${REVISOR_MAX_CHARS:-12000}"
TIMEOUT="${REVISOR_TIMEOUT:-180}"
BLOQUEIA="${REVISOR_BLOQUEIA:-PROBLEMA}"

DIR_SCRIPT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
RAIZ="$(git rev-parse --show-toplevel)"
DIR_SAIDA="$RAIZ/.revisoes"
mkdir -p "$DIR_SAIDA"

# Notificação do macOS. Os textos vão como argumentos, então aspas na mensagem não quebram nada.
notificar() {
  osascript - "$1" "$2" >/dev/null 2>&1 <<'APPLESCRIPT' || true
on run argv
  display notification (item 2 of argv) with title "Revisor IA" subtitle (item 1 of argv)
end run
APPLESCRIPT
}

# Mensagem no terminal (no hook, aparece na saída do git commit)
avisar() { echo "[revisor] $*" >&2; }

# Em qualquer falha técnica o commit segue (fail-open): o revisor ajuda, mas não pode travar o trabalho.
liberar() { avisar "$1 Commit liberado sem revisão."; notificar "Sem revisão" "$1"; exit 0; }

command -v jq >/dev/null || liberar "jq não encontrado (brew install jq)."
curl -sf --max-time 3 "$OLLAMA_URL/api/tags" >/dev/null || liberar "Ollama não está rodando (ollama serve)."

# 1. O que mudou (sem arquivos binários ou gerados)
EXCLUIR=(':(exclude)*.pdf' ':(exclude)*.png' ':(exclude)*.jpg' ':(exclude)mvnw' ':(exclude)mvnw.cmd' ':(exclude).mvn/**')
if [ "$MODO" = "staged" ]; then
  ROTULO="pré-commit"
  MENSAGEM="(ainda não escrita: revisão antes do commit)"
  DIFF="$(git diff --cached --no-color --unified=3 -- . "${EXCLUIR[@]}")"
else
  ROTULO="$(git rev-parse --short HEAD)"
  MENSAGEM="$(git log -1 --pretty=%s)"
  DIFF="$(git show --no-color --unified=3 --format= HEAD -- . "${EXCLUIR[@]}")"
fi
ARQUIVO="$DIR_SAIDA/$(date +%Y%m%d-%H%M%S)-${ROTULO/pré-/pre-}.md"

[ -z "$DIFF" ] && { avisar "Nada para revisar."; exit 0; }

TRUNCADO=0
if [ "${#DIFF}" -gt "$MAX_CHARS" ]; then
  DIFF="${DIFF:0:$MAX_CHARS}"$'\n[... diff truncado: a mudança é maior que o limite ...]'
  TRUNCADO=1
fi

avisar "Revisando com $MODELO (pode levar até ${TIMEOUT}s)..."
notificar "Revisando ($ROTULO)..." "$MENSAGEM"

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
RESPOSTA="$(curl -sS --max-time "$TIMEOUT" "$OLLAMA_URL/api/chat" -d "$REQUISICAO" 2>&1)" \
  || liberar "A IA não respondeu em ${TIMEOUT}s."
DURACAO=$(( $(date +%s) - INICIO ))

ERRO="$(printf '%s' "$RESPOSTA" | jq -r '.error // empty' 2>/dev/null)"
CONTEUDO="$(printf '%s' "$RESPOSTA" | jq -r '.message.content // empty' 2>/dev/null)"

if [ -n "$ERRO" ] || ! printf '%s' "$CONTEUDO" | jq -e . >/dev/null 2>&1; then
  {
    echo "# Revisão ($ROTULO): falhou"
    echo
    echo "Erro: ${ERRO:-a resposta não veio no formato JSON esperado}"
    echo
    echo '```'
    printf '%s\n' "$RESPOSTA"
    echo '```'
  } > "$ARQUIVO"
  cp "$ARQUIVO" "$DIR_SAIDA/ultima.md"
  liberar "Revisão falhou (${ERRO:-resposta inválida}). Veja .revisoes/ultima.md."
fi

# 3. Transforma o JSON da IA num relatório em Markdown
ACHADOS_MD="$(printf '%s' "$CONTEUDO" | jq -r '
  (if (.achados | length) == 0 then "Nenhum achado."
   else (.achados | map(
     "- **[\(.severidade)]** `\(.arquivo)`: \(.descricao)\n  - Sugestão: \(.sugestao)"
   ) | join("\n")) end)')"
VEREDITO="$(printf '%s' "$CONTEUDO" | jq -r '.veredito')"
RESUMO="$(printf '%s' "$CONTEUDO" | jq -r '.resumo')"
QTD="$(printf '%s' "$CONTEUDO" | jq -r '.achados | length')"

{
  echo "# Revisão ($ROTULO)"
  echo
  echo "- **Mensagem:** $MENSAGEM"
  echo "- **Modelo:** $MODELO ($DURACAO s)"
  echo "- **Data:** $(date '+%d/%m/%Y %H:%M')"
  [ "$TRUNCADO" = "1" ] && echo "- **Atenção:** diff truncado em $MAX_CHARS caracteres; parte da mudança não foi revisada."
  echo
  echo "## Veredito: $VEREDITO"
  echo
  echo "$RESUMO"
  echo
  echo "## Achados"
  echo
  echo "$ACHADOS_MD"
  echo
  echo "---"
  echo "_A IA sugere, uma pessoa decide: confira cada achado antes de agir._"
} > "$ARQUIVO"
cp "$ARQUIVO" "$DIR_SAIDA/ultima.md"

# 4. Decide: bloqueia só no modo --staged e só para os vereditos configurados
if [ "$MODO" = "staged" ] && [[ " $BLOQUEIA " == *" $VEREDITO "* ]]; then
  {
    echo
    echo "============================================================"
    echo " COMMIT BLOQUEADO PELO REVISOR IA  (veredito: $VEREDITO)"
    echo "============================================================"
    echo "$RESUMO"
    echo
    echo "$ACHADOS_MD"
    echo
    echo "Relatório: .revisoes/ultima.md"
    echo "Corrija e faça o commit de novo, ou, se tiver certeza, passe por cima com:"
    echo "  git commit --no-verify -m \"...\""
    echo "============================================================"
  } >&2
  notificar "Commit BLOQUEADO: $VEREDITO" "$QTD achado(s). Veja o terminal ou .revisoes/ultima.md"
  exit 1
fi

avisar "Veredito: $VEREDITO ($QTD achado(s)). Relatório em .revisoes/ultima.md"
notificar "$ROTULO: $VEREDITO" "$QTD achado(s). Abra .revisoes/ultima.md"
exit 0
