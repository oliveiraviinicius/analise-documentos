# Ollama (IA local)

```bash
OLLAMA_CONTEXT_LENGTH=8192 ollama serve   # sobe o servidor (deixe numa aba própria) com contexto de 8192 tokens
ollama pull qwen3.5:4b                    # baixa o modelo (~3,4 GB)
ollama list                               # modelos baixados
ollama ps                                 # modelos carregados na memória agora
ollama run qwen3.5:4b                     # conversa com o modelo no terminal (/bye para sair)
ollama stop qwen3.5:4b                    # descarrega o modelo da memória (libera RAM)
ollama rm nome-do-modelo                  # apaga um modelo do disco
ollama --version                          # versão
```

Aviso `could not connect to a running Ollama instance`: o servidor não está rodando; falta o `ollama serve`.
Erro `address already in use` no `ollama serve`: já está rodando (por exemplo, pelo app na barra de menu).

## API (o que os nossos scripts e o Quarkus usam)

```bash
curl http://localhost:11434/api/tags      # lista modelos (serve para ver se o servidor está no ar)

curl http://localhost:11434/api/chat -d '{
  "model": "qwen3.5:4b",
  "stream": false,
  "messages": [{ "role": "user", "content": "Diga olá em uma frase." }]
}'                                        # uma pergunta ao modelo, resposta em JSON
```
