'use strict';
// Cliente HTTP do servico local da IA (sem dependencia do VS Code,
// para poder ser testado com Node puro).
// API do servidor_interface.py:
//   GET  /            -> interface web (usado como ping)
//   POST /api/agente  -> { "mensagem": "..." } responde { "resposta": "..." }
const http = require('http');
const https = require('https');

function requisicao(urlBase, metodo, caminho, corpo) {
  return new Promise((resolve, reject) => {
    const url = new URL(caminho, urlBase);
    const lib = url.protocol === 'https:' ? https : http;
    const dados = corpo ? Buffer.from(JSON.stringify(corpo), 'utf-8') : null;
    const req = lib.request(
      {
        hostname: url.hostname,
        port: url.port,
        path: url.pathname,
        method: metodo,
        headers: dados
          ? { 'Content-Type': 'application/json', 'Content-Length': dados.length }
          : {},
        timeout: 120000
      },
      (res) => {
        const partes = [];
        res.on('data', (p) => partes.push(p));
        res.on('end', () => {
          const texto = Buffer.concat(partes).toString('utf-8');
          if (res.statusCode < 200 || res.statusCode >= 300) {
            reject(new Error(`HTTP ${res.statusCode}: ${texto.slice(0, 200)}`));
            return;
          }
          resolve(texto);
        });
      }
    );
    req.on('timeout', () => req.destroy(new Error('Tempo esgotado esperando o servico local.')));
    req.on('error', reject);
    if (dados) req.write(dados);
    req.end();
  });
}

async function perguntar(urlBase, mensagem) {
  const texto = await requisicao(urlBase, 'POST', '/api/agente', { mensagem });
  const dados = JSON.parse(texto);
  return dados.resposta || '';
}

async function ping(urlBase) {
  await requisicao(urlBase, 'GET', '/');
  return true;
}

module.exports = { perguntar, ping };
