# Terminal (zsh)

```bash
source ~/.zshrc                                   # recarrega a configuração sem abrir outro terminal
cp ~/.zshrc ~/.zshrc.bak                          # backup antes de editar
cp ~/.zshrc.bak ~/.zshrc                          # restaura o backup
grep -n "JAVA_HOME" ~/.zshrc                      # procura linhas no arquivo, com o número da linha
echo 'setopt interactivecomments' >> ~/.zshrc     # permite colar comandos com comentários (# ...)
which -a quarkus                                  # onde estão todas as cópias de um comando no PATH
echo $PATH                                        # pastas onde o shell procura comandos
```

## Portas e processos

```bash
lsof -i :8080        # quem está usando a porta 8080
kill <PID>           # encerra o processo pelo número (coluna PID do lsof)
kill -9 <PID>        # força o encerramento
```

## Atalhos

| Atalho | O que faz |
|---|---|
| Cmd + T | Nova aba |
| Ctrl + C | Interrompe o comando atual |
| Ctrl + R | Busca no histórico de comandos |
| Cmd + K | Limpa a tela |
