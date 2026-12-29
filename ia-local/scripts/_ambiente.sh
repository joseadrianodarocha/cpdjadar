# Detecta o layout do .venv: Linux/macOS usa bin/, Windows (Git Bash) usa Scripts/.
# Uso: source "$(dirname "$0")/_ambiente.sh"  -> define VENV_PY e VENV_PIP
if [ -x ".venv/Scripts/python.exe" ]; then
  VENV_PY=".venv/Scripts/python.exe"
  VENV_PIP=".venv/Scripts/pip.exe"
else
  VENV_PY=".venv/bin/python"
  VENV_PIP=".venv/bin/pip"
fi
