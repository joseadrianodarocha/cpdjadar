# IA Local — Agente (extensão do editor)

Projeto do agente integrado à IA local, pensado em dois usos com o **mesmo
código**:

1. **Extensão no VS Code comum** — instala e usa hoje, sem compilar nada.
2. **Extensão embutida no fork do VSCodium** (`VSCodium/vscodium`) — o
   VSCodium já é a distribuição livre do Code-OSS, sem telemetria e sem a
   marca da Microsoft; o repositório dele são os scripts de build que clonam
   o `microsoft/vscode`, aplicam patches e geram os binários. A pasta do
   agente entra em `src/stable/extensions/ia-local-agente` do fork e a
   versão própria do editor já nasce com o agente integrado.

Nos dois casos, quem executa o modelo é o serviço local já existente
(`src/servidor_interface.py`, http://localhost:8765):

- `POST /api/agente` com `{ "mensagem": "..." }` → `{ "resposta": "..." }`
- `GET /` serve a interface web (usado como verificação de status)

## O que a extensão faz

- Ícone **IA Local** na barra de atividades, com painel de chat do agente
  (sugestões: `analisa ITSA4`, `compara PETR4 VALE3 ITSA4`, `carteira`, `ajuda`).
- Comandos na paleta (Ctrl+Shift+P): **IA Local: Perguntar ao agente**,
  **IA Local: Analisar ativo**, **IA Local: Verificar servico**.
- Indicador na barra de status mostrando se o serviço local responde.
- Configuração `iaLocal.url` (padrão `http://localhost:8765`).

## Pré-requisito

O serviço da IA local rodando na mesma máquina (no Windows:
`powershell -ExecutionPolicy Bypass -File servico/servico.ps1 status`).

## Testar no VS Code (sem empacotar)

1. Abra esta pasta (`ia-local/vscode-agente`) no VS Code.
2. Pressione **F5** — abre uma janela "Extension Development Host".
3. Nessa janela, clique no ícone **IA Local** e pergunte `analisa ITSA4`.

## Empacotar (.vsix)

```bash
npx @vscode/vsce package
code --install-extension ia-local-agente-0.1.0.vsix
```

## No fork do VSCodium

1. Fork de `VSCodium/vscodium` na conta do GitHub.
2. Copiar esta pasta para `src/stable/extensions/ia-local-agente` do fork.
   O `prepare_vscode.sh` copia `src/stable/*` para dentro da árvore do
   `vscode/` clonada no build, então a extensão cai em
   `vscode/extensions/ia-local-agente` e entra como extensão embutida.
3. Ajustar nome/marca do produto no `prepare_vscode.sh`/`product.json` do
   fork, se quiser uma identidade própria além do VSCodium.
4. Gerar os binários pelo build do próprio fork (GitHub Actions do
   repositório ou scripts locais; build pesado, melhor no CI).

Estrutura:

```
vscode-agente/
  package.json        manifesto da extensão
  src/extension.js    painel, comandos e status
  src/cliente.js      cliente HTTP do serviço local (testável com Node puro)
  media/icon.svg      ícone da barra de atividades
```
