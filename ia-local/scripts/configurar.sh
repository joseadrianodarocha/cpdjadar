#!/usr/bin/env bash
# Configura o ambiente: kernel do Jupyter e arquivo .env de exemplo.
set -euo pipefail
cd "$(dirname "$0")/.."

if [ ! -d .venv ]; then
  echo "Ambiente .venv não encontrado. Rode ./scripts/instalar.sh primeiro." >&2
  exit 1
fi

echo "==> Registrando kernel 'ia-local' no Jupyter ..."
source scripts/_ambiente.sh
"$VENV_PY" -m ipykernel install --user --name ia-local --display-name "IA Local (Python)"

if [ ! -f .env ]; then
  cat > .env <<'EOF'
# Variáveis do projeto IA Local
IA_LOCAL_DATA_DIR=./data
IA_LOCAL_MODELS_DIR=./models
EOF
  echo "==> Arquivo .env criado."
fi

echo "Configuração concluída."
