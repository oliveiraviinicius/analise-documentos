# Postman (extensão do VS Code)

## Organização

| Item | Nome |
|---|---|
| Workspace | `analise-documentos` |
| Collection | `analise-documentos` |
| Environment | `local` (`baseUrl` = `http://localhost:8080`) |

Variáveis são usadas como `{{baseUrl}}`. Se aparecer em vermelho, nenhum environment está selecionado.

## Scripts de teste (aba Scripts → Post-response)

```javascript
pm.test("status 200", () => pm.response.to.have.status(200));          // confere o status HTTP
pm.test("mensagem em português", () =>
    pm.expect(pm.response.text()).to.include("análise de documentos")); // confere o corpo
pm.environment.set("token", pm.response.json().token);                 // salva um valor no environment (login, Etapa 5)
```

## Erros comuns

| Erro | Causa |
|---|---|
| `ECONNREFUSED` / Could not send request | `quarkus dev` não está rodando ou a porta do `baseUrl` está errada |
| `{{baseUrl}}` em vermelho | Nenhum environment selecionado |

Segurança: senhas e tokens só em **Current value**; ao exportar para o Git eles não vão junto.
