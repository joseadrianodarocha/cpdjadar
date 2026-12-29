#!/usr/bin/env bash
# Instalador completo IA Local - Linux
set -euo pipefail
cd "$(dirname "$0")/.."
echo "== IA Local: instalando no Linux =="
command -v python3 >/dev/null || { echo "Instale o Python 3.11+ (ex.: sudo apt install python3 python3-venv)"; exit 1; }
python3 --version
./scripts/instalar.sh
./scripts/configurar.sh
./servico/servico.sh instalar
command -v xdg-open >/dev/null && xdg-open http://localhost:8765 || true
echo "Pronto! Interface em http://localhost:8765"
