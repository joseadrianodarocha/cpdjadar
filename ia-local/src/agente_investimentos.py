"""Agente de IA local que usa o modelo de investimentos.

Conversa no terminal, entende pedidos em português e chama as ferramentas:
- analisar TICKER ......... treina o modelo e mostra acurácia + probabilidade
- comparar A B C .......... roda o modelo em vários ativos e ordena
- carteira ................ analisa os principais ativos da carteira
- indicadores TICKER ...... mostra RSI, médias, volatilidade atuais
- ajuda / sair

Uso: python src/agente_investimentos.py
     python src/agente_investimentos.py "analisa ITSA4"   (um comando só)
Não é recomendação de investimento.
"""
import re, sys
import numpy as np
from sklearn.ensemble import RandomForestClassifier
from sklearn.metrics import accuracy_score
from modelo_investimentos import baixar, indicadores, HORIZONTE

COLUNAS = ["retorno_1d","retorno_5d","retorno_21d","media_9","media_21",
           "media_50","rsi_14","volatilidade_21d","volume_relativo"]
CARTEIRA = ["PETR4","VALE3","ITSA4","XPML11","KNRI11","HGBS11","HGCR11","ALZR11"]
_cache = {}

def analisar(ticker):
    ticker = ticker.upper()
    if ticker in _cache:
        return _cache[ticker]
    df = indicadores(baixar(ticker))
    dados = df.dropna(subset=COLUNAS + ["alvo"]).iloc[:-HORIZONTE]
    corte = int(len(dados) * 0.8)
    modelo = RandomForestClassifier(n_estimators=300, random_state=42, n_jobs=-1)
    modelo.fit(dados[COLUNAS].iloc[:corte], dados["alvo"].iloc[:corte])
    teste = dados.iloc[corte:]
    acuracia = accuracy_score(teste["alvo"], modelo.predict(teste[COLUNAS]))
    chute = max(teste["alvo"].mean(), 1 - teste["alvo"].mean())
    ultimo = df.dropna(subset=COLUNAS).iloc[[-1]]
    prob = float(modelo.predict_proba(ultimo[COLUNAS])[0][1])
    resultado = {"ticker": ticker, "preco": float(ultimo["fechamento"].iloc[0]),
                 "data": str(ultimo.index[0].date()), "acuracia": acuracia,
                 "chute": chute, "prob_sobe": prob,
                 "rsi": float(ultimo["rsi_14"].iloc[0]),
                 "volatilidade": float(ultimo["volatilidade_21d"].iloc[0]),
                 "retorno_21d": float(ultimo["retorno_21d"].iloc[0])}
    _cache[ticker] = resultado
    return resultado

def relatorio(r):
    confiavel = "bateu o chute fixo" if r["acuracia"] > r["chute"] else "NÃO bateu o chute fixo — trate com ceticismo"
    return (f"{r['ticker']}: R$ {r['preco']:.2f} ({r['data']})\n"
            f"  Probabilidade de subir em {HORIZONTE} pregões: {r['prob_sobe']:.1%}\n"
            f"  Acurácia no teste: {r['acuracia']:.1%} vs chute fixo {r['chute']:.1%} ({confiavel})\n"
            f"  RSI 14: {r['rsi']:.0f} | retorno 21d: {r['retorno_21d']:+.1%} | volatilidade 21d: {r['volatilidade']:.1%}")

def responder(texto):
    texto = texto.strip().lower()
    tickers = [t.upper() for t in re.findall(r"\b[a-z]{4}\d{1,2}\b", texto)]
    if texto in ("sair", "exit", "quit"):
        return None
    if not texto or "ajuda" in texto or "help" in texto:
        return ("Posso: 'analisa ITSA4', 'compara PETR4 VALE3 ITSA4', "
                "'carteira', 'indicadores XPML11'. Digite 'sair' pra encerrar.")
    if "carteira" in texto:
        tickers = CARTEIRA
    if not tickers:
        return "Não achei um ticker no pedido. Ex.: 'analisa ITSA4' ou 'compara PETR4 VALE3'."
    resultados = []
    for t in tickers:
        try:
            resultados.append(analisar(t))
        except Exception as e:
            return f"Não consegui analisar {t}: {e}"
    if len(resultados) == 1:
        return relatorio(resultados[0])
    ordenados = sorted(resultados, key=lambda r: r["prob_sobe"], reverse=True)
    linhas = [relatorio(r) for r in ordenados]
    melhor = ordenados[0]
    linhas.append(f"\nMaior probabilidade de alta: {melhor['ticker']} ({melhor['prob_sobe']:.1%}). "
                  "Lembre: probabilidade do modelo não é recomendação de compra.")
    return "\n\n".join(linhas)

def main():
    if len(sys.argv) > 1:
        print(responder(" ".join(sys.argv[1:])))
        return
    print("Agente de investimentos local. Digite 'ajuda' ou 'sair'.")
    while True:
        try:
            texto = input("\nVocê: ")
        except (EOFError, KeyboardInterrupt):
            break
        resposta = responder(texto)
        if resposta is None:
            break
        print("\nAgente:", resposta)

if __name__ == "__main__":
    main()
