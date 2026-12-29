#!/usr/bin/env bash
# Instalador completo IA Local - macOS
set -euo pipefail
cd "$(dirname "$0")/.."
echo "== IA Local: instalando no macOS =="
command -v python3 >/dev/null || { echo "Instale o Python 3.11+ (python.org ou: brew install python)"; exit 1; }
python3 --version
./scripts/instalar.sh
./scripts/configurar.sh
./servico/servico.sh instalar
open http://localhost:8765 || true
echo "Pronto! Interface em http://localhost:8765"
