"""Modelo local: prevê se a ação sobe nos próximos 5 pregões.

Baixa o histórico diário (Yahoo Finance), cria indicadores técnicos simples
(retornos, médias móveis, RSI, volatilidade) e treina um Random Forest com
separação temporal (treina no passado, testa no futuro — sem vazamento).
Uso: python src/modelo_investimentos.py [TICKER]   ex.: PETR4, VALE3, XPML11
Não é recomendação de investimento: é um exercício de machine learning.
"""
import json, sys, urllib.request
from pathlib import Path
import numpy as np, pandas as pd
from sklearn.ensemble import RandomForestClassifier
from sklearn.metrics import accuracy_score, classification_report
import joblib

TICKER = (sys.argv[1] if len(sys.argv) > 1 else "PETR4").upper()
HORIZONTE = 5  # pregões à frente

def baixar(ticker):
    url = f"https://query1.finance.yahoo.com/v8/finance/chart/{ticker}.SA?range=5y&interval=1d"
    req = urllib.request.Request(url, headers={"User-Agent": "Mozilla/5.0"})
    dados = json.load(urllib.request.urlopen(req, timeout=30))
    r = dados["chart"]["result"][0]
    q = r["indicators"]["quote"][0]
    df = pd.DataFrame({"data": pd.to_datetime(r["timestamp"], unit="s"),
                       "fechamento": q["close"], "volume": q["volume"]}).dropna()
    return df.set_index("data")

def indicadores(df):
    p = df["fechamento"]
    df["retorno_1d"] = p.pct_change()
    df["retorno_5d"] = p.pct_change(5)
    df["retorno_21d"] = p.pct_change(21)
    df["media_9"] = p / p.rolling(9).mean() - 1
    df["media_21"] = p / p.rolling(21).mean() - 1
    df["media_50"] = p / p.rolling(50).mean() - 1
    delta = p.diff()
    ganho = delta.clip(lower=0).rolling(14).mean()
    perda = (-delta.clip(upper=0)).rolling(14).mean()
    df["rsi_14"] = 100 - 100 / (1 + ganho / perda.replace(0, np.nan))
    df["volatilidade_21d"] = df["retorno_1d"].rolling(21).std()
    df["volume_relativo"] = df["volume"] / df["volume"].rolling(21).mean()
    df["alvo"] = (p.shift(-HORIZONTE) > p).astype(int)  # sobe em 5 pregões?
    return df

def main():
    df = indicadores(baixar(TICKER))
    colunas = ["retorno_1d","retorno_5d","retorno_21d","media_9","media_21",
               "media_50","rsi_14","volatilidade_21d","volume_relativo"]
    treino = df.dropna(subset=colunas + ["alvo"]).iloc[:-HORIZONTE]
    corte = int(len(treino) * 0.8)
    X_treino, y_treino = treino[colunas].iloc[:corte], treino["alvo"].iloc[:corte]
    X_teste, y_teste = treino[colunas].iloc[corte:], treino["alvo"].iloc[corte:]

    modelo = RandomForestClassifier(n_estimators=300, random_state=42, n_jobs=-1)
    modelo.fit(X_treino, y_treino)
    previsoes = modelo.predict(X_teste)
    base = max(y_teste.mean(), 1 - y_teste.mean())  # chutar sempre o lado mais comum
    print(f"{TICKER}: {len(treino)} pregões | teste nos últimos {len(X_teste)}")
    print(f"Acurácia do modelo: {accuracy_score(y_teste, previsoes):.1%} | chute fixo: {base:.1%}")
    print(classification_report(y_teste, previsoes, target_names=["cai", "sobe"]))

    ultimo = df.dropna(subset=colunas).iloc[[-1]]
    prob = modelo.predict_proba(ultimo[colunas])[0][1]
    print(f"Último fechamento ({ultimo.index[0].date()}): R$ {ultimo['fechamento'].iloc[0]:.2f}")
    print(f"Probabilidade de subir nos próximos {HORIZONTE} pregões: {prob:.1%}")

    destino = Path(__file__).resolve().parent.parent / "models" / f"modelo_{TICKER.lower()}.joblib"
    joblib.dump(modelo, destino)
    print(f"Modelo salvo em {destino}")

if __name__ == "__main__":
    main()
