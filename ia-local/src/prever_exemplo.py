"""Carrega o modelo de exemplo e faz previsões de demonstração."""
from pathlib import Path

import joblib

BASE = Path(__file__).resolve().parent.parent
MODELO = BASE / "models" / "modelo_exemplo.joblib"

AMOSTRAS = [
    [5.1, 3.5, 1.4, 0.2],
    [6.7, 3.1, 4.7, 1.5],
    [6.3, 3.3, 6.0, 2.5],
]


def main() -> None:
    if not MODELO.exists():
        raise SystemExit("Modelo não encontrado. Rode antes: python src/treinar_exemplo.py")
    pacote = joblib.load(MODELO)
    modelo, classes = pacote["modelo"], pacote["classes"]
    for amostra, indice in zip(AMOSTRAS, modelo.predict(AMOSTRAS)):
        print(f"{amostra} -> {classes[indice]}")


if __name__ == "__main__":
    main()
