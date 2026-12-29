#!/usr/bin/env bash
# Servico da interface IA Local: Linux (systemd --user) e macOS (launchd).
# Uso: ./servico/servico.sh instalar|iniciar|parar|status|desinstalar
set -euo pipefail
ACAO="${1:-status}"
RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
PYTHON="$RAIZ/.venv/bin/python"
SCRIPT="$RAIZ/src/servidor_interface.py"
SO="$(uname -s)"

if [ "$SO" = "Linux" ]; then
  UNIDADE="ia-local-interface.service"
  ARQUIVO="$HOME/.config/systemd/user/$UNIDADE"
  case "$ACAO" in
    instalar)
      [ -x "$PYTHON" ] || { echo "Rode ./scripts/instalar.sh primeiro."; exit 1; }
      mkdir -p "$(dirname "$ARQUIVO")"
      cat > "$ARQUIVO" <<EOF
[Unit]
Description=Interface IA Local (agente de investimentos)
After=network.target

[Service]
WorkingDirectory=$RAIZ
ExecStart=$PYTHON $SCRIPT
Restart=on-failure
RestartSec=5

[Install]
WantedBy=default.target
EOF
      systemctl --user daemon-reload
      systemctl --user enable --now "$UNIDADE"
      echo "Servico instalado e iniciado: http://localhost:8765" ;;
    iniciar) systemctl --user start "$UNIDADE"; echo "Iniciado: http://localhost:8765" ;;
    parar) systemctl --user stop "$UNIDADE"; echo "Parado." ;;
    status) systemctl --user status "$UNIDADE" --no-pager || true ;;
    desinstalar)
      systemctl --user disable --now "$UNIDADE" || true
      rm -f "$ARQUIVO"; systemctl --user daemon-reload
      echo "Desinstalado." ;;
    *) echo "Uso: $0 instalar|iniciar|parar|status|desinstalar"; exit 1 ;;
  esac
elif [ "$SO" = "Darwin" ]; then
  ROTULO="com.ialocal.interface"
  PLIST="$HOME/Library/LaunchAgents/$ROTULO.plist"
  case "$ACAO" in
    instalar)
      [ -x "$PYTHON" ] || { echo "Rode ./scripts/instalar.sh primeiro."; exit 1; }
      mkdir -p "$(dirname "$PLIST")"
      cat > "$PLIST" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>Label</key><string>$ROTULO</string>
  <key>ProgramArguments</key><array><string>$PYTHON</string><string>$SCRIPT</string></array>
  <key>WorkingDirectory</key><string>$RAIZ</string>
  <key>RunAtLoad</key><true/>
  <key>KeepAlive</key><true/>
  <key>StandardOutPath</key><string>/tmp/ia-local-interface.log</string>
  <key>StandardErrorPath</key><string>/tmp/ia-local-interface.log</string>
</dict></plist>
EOF
      launchctl unload "$PLIST" 2>/dev/null || true
      launchctl load "$PLIST"
      echo "Servico instalado e iniciado: http://localhost:8765" ;;
    iniciar) launchctl load "$PLIST"; echo "Iniciado: http://localhost:8765" ;;
    parar) launchctl unload "$PLIST"; echo "Parado." ;;
    status) launchctl list | grep "$ROTULO" || echo "Nao esta rodando." ;;
    desinstalar)
      launchctl unload "$PLIST" 2>/dev/null || true
      rm -f "$PLIST"; echo "Desinstalado." ;;
    *) echo "Uso: $0 instalar|iniciar|parar|status|desinstalar"; exit 1 ;;
  esac
else
  echo "Sistema nao suportado aqui ($SO). No Windows use servico\\servico.ps1"
  exit 1
fi
