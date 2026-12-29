# Cria o atalho "IA Local" na area de trabalho do Windows.
# O atalho inicia o servico (se estiver parado) e abre a interface no navegador.
# Uso (Git Bash): powershell -ExecutionPolicy Bypass -File servico/criar-atalho.ps1
# Para criar sem abrir a interface agora: acrescente -NaoAbrir
param([switch]$NaoAbrir)
$ErrorActionPreference = 'Stop'
$NomeTarefa = 'IA-Local-Interface'
$Url = 'http://localhost:8765'

$AreaTrabalho = [Environment]::GetFolderPath('Desktop')
if (-not $AreaTrabalho) { $AreaTrabalho = Join-Path $env:USERPROFILE 'Desktop' }
$CaminhoAtalho = Join-Path $AreaTrabalho 'IA Local.lnk'

$Comando = "try { Start-ScheduledTask -TaskName '$NomeTarefa' -ErrorAction SilentlyContinue } catch { }; Start-Sleep -Seconds 1; Start-Process '$Url'"

$Shell = New-Object -ComObject WScript.Shell
$Atalho = $Shell.CreateShortcut($CaminhoAtalho)
$Atalho.TargetPath = Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'
$Atalho.Arguments = "-NoProfile -WindowStyle Hidden -Command `"$Comando`""
$Atalho.WorkingDirectory = $env:USERPROFILE
$Atalho.Description = 'Abre a interface IA Local em http://localhost:8765'
$Atalho.IconLocation = Join-Path $env:SystemRoot 'System32\shell32.dll,13'
$Atalho.Save()

Write-Host "Atalho criado: $CaminhoAtalho"
if (-not $NaoAbrir) {
  try { Start-ScheduledTask -TaskName $NomeTarefa -ErrorAction SilentlyContinue } catch { }
  Start-Process $Url
  Write-Host "Interface aberta: $Url"
}
