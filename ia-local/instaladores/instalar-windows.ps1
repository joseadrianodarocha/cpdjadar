# Instalador completo IA Local - Windows (PowerShell)
# Uso: powershell -ExecutionPolicy Bypass -File instaladores\instalar-windows.ps1
$ErrorActionPreference = 'Stop'
$Raiz = Split-Path -Parent $PSScriptRoot
Set-Location $Raiz
Write-Host '== IA Local: instalando no Windows =='
$Python = (Get-Command python -ErrorAction SilentlyContinue).Source
if (-not $Python) { $Python = (Get-Command py -ErrorAction SilentlyContinue).Source }
if (-not $Python) { Write-Host 'Instale o Python 3.11+ em python.org e rode de novo.'; exit 1 }
& $Python --version
if (-not (Test-Path '.venv')) { & $Python -m venv .venv }
& '.venv\Scripts\python.exe' -m pip install --upgrade pip
& '.venv\Scripts\python.exe' -m pip install -r requirements.txt
& '.venv\Scripts\python.exe' src\treinar_exemplo.py
& (Join-Path $Raiz 'servico\servico.ps1') instalar
Start-Process 'http://localhost:8765'
Write-Host 'Pronto! Interface em http://localhost:8765'
