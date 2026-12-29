#!/usr/bin/env bash
# (Opcional) Instala PyTorch CPU para redes neurais / deep learning.
set -euo pipefail
cd "$(dirname "$0")/.."

if [ ! -d .venv ]; then
  echo "Ambiente .venv não encontrado. Rode ./scripts/instalar.sh primeiro." >&2
  exit 1
fi

echo "==> Instalando PyTorch (CPU) ..."
source scripts/_ambiente.sh
"$VENV_PY" -m pip install torch --index-url https://download.pytorch.org/whl/cpu

"$VENV_PY" -c "import torch; print('PyTorch', torch.__version__, '| CUDA:', torch.cuda.is_available())"
echo "PyTorch instalado."
