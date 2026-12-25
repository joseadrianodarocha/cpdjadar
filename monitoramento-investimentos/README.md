# Monitoramento de Investimentos

App de monitoramento de investimentos de José: ações brasileiras pagadoras de dividendos, dividendos em dólar, ETFs pagadores de dividendos e CDB com juros mensais. Foto dos dados de 23–24/12/2026, com fontes linkadas no app.

Análise informativa, não é recomendação de investimento.

## Arquivos

- `index.html` — o app completo em um único arquivo (abre direto no navegador).
- `manifest.webmanifest` + `sw.js` — instalação como PWA e uso offline.
- `capacitor.config.json` + `package.json` — empacotamento nativo Android/iOS com Capacitor.

## Instalar no celular (PWA, sem loja)

Hospede esta pasta em qualquer servidor HTTPS (por exemplo, GitHub Pages) e abra o endereço no celular:

- **Android (Chrome):** menu ⋮ → **Instalar app** (ou Adicionar à tela inicial).
- **iOS (Safari):** botão **Compartilhar** → **Adicionar à Tela de Início**.

O app passa a abrir pela tela inicial, em tela cheia e com uso offline.

## Gerar os apps nativos (Android e iOS)

Pré-requisitos: Node.js; para Android, Android Studio; para iOS, um Mac com Xcode.

```bash
npm install
npx cap add android
npx cap add ios
npx cap sync
npx cap open android   # gera o .apk/.aab no Android Studio
npx cap open ios       # gera o .ipa no Xcode
```

## Critérios de alerta

- Dividend yield ≥ 6% (Brasil) ou ≥ 2,5% (dólar).
- Queda prévia ≥ 10% da máxima de 52 semanas.
- Curva ascendente após a queda, com crescimento estável de lucro/receita e payout sustentável.

Os critérios são editáveis dentro do app.
