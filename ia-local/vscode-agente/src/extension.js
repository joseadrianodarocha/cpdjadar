'use strict';
// Extensao "IA Local - Agente": painel de chat + comandos que falam com o
// servico local da IA (servidor_interface.py em http://localhost:8765).
// Funciona no VS Code comum e, no fork do Code-OSS, entra como extensao
// embutida em extensions/ia-local-agente.
const vscode = require('vscode');
const { perguntar, ping } = require('./cliente');

function urlBase() {
  return vscode.workspace.getConfiguration('iaLocal').get('url') || 'http://localhost:8765';
}

function mensagemErro(e) {
  return (
    'Nao consegui falar com o servico local em ' + urlBase() + '.\n' +
    'Confira se ele esta rodando (servico/servico.ps1 status) e tente de novo.\n' +
    'Detalhe: ' + (e && e.message ? e.message : e)
  );
}

class PainelAgente {
  resolveWebviewView(view) {
    this.view = view;
    view.webview.options = { enableScripts: true };
    view.webview.html = this.html();
    view.webview.onDidReceiveMessage(async (msg) => {
      if (!msg || msg.tipo !== 'perguntar' || !msg.texto) return;
      try {
        const resposta = await perguntar(urlBase(), msg.texto);
        view.webview.postMessage({ tipo: 'resposta', texto: resposta });
      } catch (e) {
        view.webview.postMessage({ tipo: 'resposta', texto: mensagemErro(e) });
      }
    });
  }

  html() {
    return `<!DOCTYPE html>
<html lang="pt-BR">
<head><meta charset="utf-8">
<style>
  body { font-family: var(--vscode-font-family); color: var(--vscode-foreground); padding: 8px; }
  #log { display: flex; flex-direction: column; gap: 8px; margin-bottom: 8px; }
  .msg { padding: 6px 8px; border-radius: 6px; white-space: pre-wrap; word-break: break-word; }
  .eu { background: var(--vscode-button-background); color: var(--vscode-button-foreground); align-self: flex-end; }
  .agente { background: var(--vscode-editorWidget-background); border: 1px solid var(--vscode-editorWidget-border); }
  .linha { display: flex; gap: 6px; }
  input { flex: 1; background: var(--vscode-input-background); color: var(--vscode-input-foreground);
          border: 1px solid var(--vscode-input-border); padding: 6px; border-radius: 4px; }
  button { background: var(--vscode-button-background); color: var(--vscode-button-foreground);
           border: none; padding: 6px 12px; border-radius: 4px; cursor: pointer; }
  .sugestoes button { background: transparent; color: var(--vscode-textLink-foreground);
                      border: 1px solid var(--vscode-input-border); margin: 0 4px 6px 0; padding: 3px 8px; }
</style></head>
<body>
  <div class="sugestoes">
    <button data-q="analisa ITSA4">analisa ITSA4</button>
    <button data-q="compara PETR4 VALE3 ITSA4">compara PETR4 VALE3 ITSA4</button>
    <button data-q="carteira">carteira</button>
    <button data-q="ajuda">ajuda</button>
  </div>
  <div id="log"></div>
  <div class="linha">
    <input id="texto" placeholder="Pergunte ao agente... (ex.: analisa ITSA4)">
    <button id="enviar">Enviar</button>
  </div>
<script>
  const vscode = acquireVsCodeApi();
  const log = document.getElementById('log');
  const texto = document.getElementById('texto');
  function adicionar(classe, conteudo) {
    const div = document.createElement('div');
    div.className = 'msg ' + classe;
    div.textContent = conteudo;
    log.appendChild(div);
    window.scrollTo(0, document.body.scrollHeight);
    return div;
  }
  let aguardando = null;
  function enviar(pergunta) {
    const q = (pergunta || texto.value).trim();
    if (!q) return;
    adicionar('eu', q);
    texto.value = '';
    aguardando = adicionar('agente', 'Pensando...');
    vscode.postMessage({ tipo: 'perguntar', texto: q });
  }
  document.getElementById('enviar').addEventListener('click', () => enviar());
  texto.addEventListener('keydown', (e) => { if (e.key === 'Enter') enviar(); });
  document.querySelectorAll('.sugestoes button').forEach((b) =>
    b.addEventListener('click', () => enviar(b.dataset.q)));
  window.addEventListener('message', (e) => {
    if (e.data && e.data.tipo === 'resposta') {
      if (aguardando) { aguardando.textContent = e.data.texto; aguardando = null; }
      else adicionar('agente', e.data.texto);
      window.scrollTo(0, document.body.scrollHeight);
    }
  });
</script>
</body></html>`;
  }
}

async function perguntarComProgresso(pergunta) {
  return vscode.window.withProgress(
    { location: vscode.ProgressLocation.Notification, title: 'IA Local: ' + pergunta },
    () => perguntar(urlBase(), pergunta)
  );
}

function activate(context) {
  const saida = vscode.window.createOutputChannel('IA Local');
  context.subscriptions.push(saida);

  context.subscriptions.push(
    vscode.window.registerWebviewViewProvider('iaLocalAgente', new PainelAgente())
  );

  context.subscriptions.push(
    vscode.commands.registerCommand('iaLocal.perguntar', async () => {
      const pergunta = await vscode.window.showInputBox({
        prompt: 'Pergunte ao agente da IA local',
        placeHolder: 'ex.: analisa ITSA4'
      });
      if (!pergunta) return;
      try {
        const resposta = await perguntarComProgresso(pergunta);
        saida.appendLine('> ' + pergunta + '\n' + resposta + '\n');
        saida.show(true);
      } catch (e) {
        vscode.window.showErrorMessage(mensagemErro(e));
      }
    })
  );

  context.subscriptions.push(
    vscode.commands.registerCommand('iaLocal.analisarAtivo', async () => {
      const ticker = await vscode.window.showInputBox({
        prompt: 'Ticker para analisar',
        placeHolder: 'ex.: ITSA4'
      });
      if (!ticker) return;
      try {
        const resposta = await perguntarComProgresso('analisa ' + ticker.trim().toUpperCase());
        saida.appendLine(resposta + '\n');
        saida.show(true);
      } catch (e) {
        vscode.window.showErrorMessage(mensagemErro(e));
      }
    })
  );

  const status = vscode.window.createStatusBarItem(vscode.StatusBarAlignment.Left, 90);
  status.command = 'iaLocal.status';
  context.subscriptions.push(status);

  async function atualizarStatus() {
    try {
      await ping(urlBase());
      status.text = '$(check) IA Local';
      status.tooltip = 'Servico local respondendo em ' + urlBase();
    } catch (e) {
      status.text = '$(circle-slash) IA Local';
      status.tooltip = 'Servico local nao respondeu em ' + urlBase();
    }
    status.show();
  }

  context.subscriptions.push(
    vscode.commands.registerCommand('iaLocal.status', async () => {
      await atualizarStatus();
      try {
        await ping(urlBase());
        vscode.window.showInformationMessage('IA Local respondendo em ' + urlBase());
      } catch (e) {
        vscode.window.showErrorMessage(mensagemErro(e));
      }
    })
  );

  atualizarStatus();
}

function deactivate() {}

module.exports = { activate, deactivate };
