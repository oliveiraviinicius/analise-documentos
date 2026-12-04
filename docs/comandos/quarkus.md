# Quarkus

## Projeto

```bash
quarkus --version                                                              # versão do CLI
quarkus create app br.dev.estudo:analise-documentos --extension=rest-jackson   # cria o projeto (a pasta não pode existir)
quarkus ext list                                                               # extensões instaladas no projeto
quarkus ext list --installable                                                 # extensões disponíveis
quarkus ext add smallrye-openapi                                               # adiciona uma extensão ao pom.xml
quarkus ext remove smallrye-openapi                                            # remove uma extensão
```

## Modo dev

```bash
quarkus dev                                  # sobe a app com live reload (salvou, recarregou)
quarkus dev -Dquarkus.http.port=8081         # sobe em outra porta
```

Teclas dentro do `quarkus dev`:

| Tecla | O que faz |
|---|---|
| `r` | Roda os testes e liga o teste contínuo (roda de novo a cada mudança) |
| `d` | Abre a Dev UI no navegador |
| `s` | Força o restart da aplicação |
| `h` | Lista todas as teclas |
| `q` | Encerra |

Endereços úteis (com a app rodando):

| URL | O que é |
|---|---|
| `http://localhost:8080/q/dev-ui` | Dev UI: extensões, configuração, banco, LangChain4j, MCP |
| `http://localhost:8080/q/swagger-ui` | Swagger UI (com a extensão smallrye-openapi) |
| `http://localhost:8080/q/openapi` | Especificação OpenAPI (importável no Postman) |
| `http://localhost:8080/q/health` | Saúde da aplicação (com a extensão smallrye-health) |

## Maven wrapper e testes

```bash
./mvnw test                                       # roda os testes (o "./" é obrigatório)
./mvnw test -Dtest=GreetingResourceTest           # roda uma classe de teste
./mvnw test -Dtest=GreetingResourceTest#testHelloEndpoint  # roda um método de teste
./mvnw verify                                     # testes + testes de integração (*IT)
./mvnw clean package                              # limpa e gera o pacote em target/
./mvnw dependency:tree                            # árvore de dependências
```
