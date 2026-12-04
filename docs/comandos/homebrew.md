# Homebrew

```bash
brew -v                      # versão (se der "command not found", não está instalado ou falta o PATH)
brew update                  # atualiza a lista de pacotes
brew install jq              # instala um programa de linha de comando
brew install --cask app      # instala um app gráfico
brew upgrade                 # atualiza tudo que foi instalado pelo brew
brew list                    # o que está instalado
brew info openjdk@21         # detalhes e avisos de um pacote
brew doctor                  # diagnostica problemas
brew --prefix                # pasta base do Homebrew (/opt/homebrew no Mac M1/M2)
```

## Erro "Your Xcode / Command Line Tools are too outdated"

```bash
softwareupdate --list                 # atualizações disponíveis (inclui Command Line Tools)
softwareupdate --install --all        # instala todas
sudo xcodebuild -license accept       # aceita a licença do Xcode depois de atualizar
xcode-select --install                # instala as Command Line Tools
```

Xcode completo se atualiza pela App Store.
