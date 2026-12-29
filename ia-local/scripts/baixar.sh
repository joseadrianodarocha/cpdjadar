#!/usr/bin/env bash
# Baixa o projeto IA Local do GitHub (ou atualiza se já existir).
set -euo pipefail

REPO_URL="${REPO_URL:-https://github.com/joseadrianodarocha/cpdjadar.git}"
DESTINO="${1:-cpdjadar}"

if [ -d "$DESTINO/.git" ]; then
  echo "==> Atualizando $DESTINO ..."
  git -C "$DESTINO" pull --ff-only
else
  echo "==> Clonando $REPO_URL em $DESTINO ..."
  git clone "$REPO_URL" "$DESTINO"
fi

echo "==> Pronto. Entre em: cd $DESTINO/ia-local && ./scripts/instalar.sh"
