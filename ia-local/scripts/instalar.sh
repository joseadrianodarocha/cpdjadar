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

echo "==> Atualizando pip ..."
.venv/bin/pip install --upgrade pip

echo "==> Instalando dependências (requirements.txt) ..."
.venv/bin/pip install -r requirements.txt

mkdir -p data models notebooks

echo "==> Verificando instalação ..."
./scripts/verificar.sh

echo ""
echo "Instalação concluída. Para usar:"
echo "  source .venv/bin/activate"
echo "  python src/treinar_exemplo.py"
echo "  jupyter lab"
