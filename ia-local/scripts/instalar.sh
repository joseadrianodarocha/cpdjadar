#!/usr/bin/env bash
# Instala o ambiente IA Local: cria .venv e instala as dependências.
set -euo pipefail
cd "$(dirname "$0")/.."

PYTHON="${PYTHON:-python3}"
echo "==> Python: $($PYTHON --version)"

if [ ! -d .venv ]; then
  echo "==> Criando ambiente virtual .venv ..."
  "$PYTHON" -m venv .venv
fi

source scripts/_ambiente.sh
echo "==> Atualizando pip ..."
"$VENV_PY" -m pip install --upgrade pip

echo "==> Instalando dependências (requirements.txt) ..."
"$VENV_PY" -m pip install -r requirements.txt

mkdir -p data models notebooks

echo "==> Verificando instalação ..."
./scripts/verificar.sh

echo ""
echo "Instalação concluída. Para usar:"
echo "  source .venv/bin/activate   (Windows Git Bash: source .venv/Scripts/activate)"
echo "  python src/treinar_exemplo.py"
echo "  jupyter lab"
