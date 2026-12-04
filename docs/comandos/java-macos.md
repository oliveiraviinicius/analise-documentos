# Java no Mac

```bash
java -version                                   # versão do java que está no PATH
echo $JAVA_HOME                                 # JDK que as ferramentas (Maven, Quarkus) usam
/usr/libexec/java_home -V                       # JDKs registrados no macOS
/usr/libexec/java_home -v 21                    # caminho do JDK 21
export JAVA_HOME=$(/usr/libexec/java_home -v 20)  # troca de versão só neste terminal
```

## Instalar um JDK pelo Homebrew e registrar no macOS

```bash
brew install openjdk@21
sudo ln -sfn "$(brew --prefix)/opt/openjdk@21/libexec/openjdk.jdk" \
  /Library/Java/JavaVirtualMachines/openjdk-21.jdk   # registra no macOS (aparece no java_home -V)
```

Aviso `openjdk@21 was installed but not linked`: normal quando há outras versões. **Não** rode `brew link`; usamos `JAVA_HOME` + `PATH`.

## Configuração no ~/.zshrc (versão padrão = 21)

```bash
export JAVA_HOME=$(/usr/libexec/java_home -v 21)
export PATH="$JAVA_HOME/bin:$PATH"
```

O `PATH` é necessário: sem ele, um `openjdk/bin` antigo no PATH continua respondendo ao comando `java`.
