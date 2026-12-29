"""Treina um modelo de exemplo (classificação) e salva em models/modelo_exemplo.joblib."""
from pathlib import Path

import joblib
from sklearn.datasets import load_iris
from sklearn.ensemble import RandomForestClassifier
from sklearn.metrics import accuracy_score, classification_report
from sklearn.model_selection import train_test_split

BASE = Path(__file__).resolve().parent.parent
MODELO = BASE / "models" / "modelo_exemplo.joblib"


def main() -> None:
    dados = load_iris()
    X_treino, X_teste, y_treino, y_teste = train_test_split(
        dados.data, dados.target, test_size=0.25, random_state=42
    )
    modelo = RandomForestClassifier(n_estimators=200, random_state=42)
    modelo.fit(X_treino, y_treino)

    previsoes = modelo.predict(X_teste)
    print(f"Acurácia no teste: {accuracy_score(y_teste, previsoes):.1%}")
    print(classification_report(y_teste, previsoes, target_names=dados.target_names))

    MODELO.parent.mkdir(parents=True, exist_ok=True)
    joblib.dump({"modelo": modelo, "classes": list(dados.target_names)}, MODELO)
    print(f"Modelo salvo em {MODELO}")


if __name__ == "__main__":
    main()
