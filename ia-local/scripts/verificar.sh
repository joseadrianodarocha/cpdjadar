#!/usr/bin/env bash
# Verifica o ambiente: imports principais + treino do modelo de exemplo.
set -euo pipefail
cd "$(dirname "$0")/.."

source scripts/_ambiente.sh
"$VENV_PY" - <<'PY'
import numpy, pandas, sklearn, matplotlib
print(f"numpy {numpy.__version__} | pandas {pandas.__version__} | scikit-learn {sklearn.__version__} | matplotlib {matplotlib.__version__}")
PY

echo "==> Treinando modelo de exemplo ..."
"$VENV_PY" src/treinar_exemplo.py

echo "==> Testando previsão ..."
"$VENV_PY" src/prever_exemplo.py

echo "Ambiente OK."
