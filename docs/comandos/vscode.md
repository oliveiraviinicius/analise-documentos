# VS Code

```bash
code .                                              # abre a pasta atual
code arquivo.md                                     # abre um arquivo
code --version                                      # versão (se der "command not found", veja abaixo)
code --list-extensions                              # extensões instaladas
code --install-extension vscjava.vscode-java-pack   # Java
code --install-extension redhat.vscode-quarkus      # Quarkus
code --install-extension Postman.postman-for-vscode # Postman
```

## Comandos da paleta (Cmd + Shift + P)

| Comando | Quando usar |
|---|---|
| Shell Command: Install 'code' command in PATH | `code` não é reconhecido no terminal |
| Java: Clean Java Language Server Workspace | VS Code não reconhece classes Java |
| MCP: List Servers | Ver, iniciar e reiniciar servidores MCP (Etapa 5 em diante) |
| Developer: Reload Window | Recarregar a janela sem fechar |

## Atalhos

| Atalho | O que faz |
|---|---|
| Ctrl + ` | Abre/fecha o terminal integrado |
| Cmd + P | Abre arquivo pelo nome |
| Cmd + Shift + F | Busca em todos os arquivos |
| F12 | Vai para a definição |
