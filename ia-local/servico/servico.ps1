# Servico da interface IA Local no Windows (Tarefa Agendada, sem admin).
# Uso: .\servico\servico.ps1 instalar|iniciar|parar|status|desinstalar
param([Parameter(Mandatory=$true)][ValidateSet('instalar','iniciar','parar','status','desinstalar')][string]$Acao)
$Nome = 'IA-Local-Interface'
$Raiz = Split-Path -Parent $PSScriptRoot
$Python = Join-Path $Raiz '.venv\Scripts\pythonw.exe'
if (-not (Test-Path $Python)) { $Python = Join-Path $Raiz '.venv\Scripts\python.exe' }
$Script = Join-Path $Raiz 'src\servidor_interface.py'
switch ($Acao) {
  'instalar' {
    if (-not (Test-Path $Python)) { Write-Host 'Rode .\scripts\instalar.sh (Git Bash) primeiro.'; exit 1 }
    $acaoTarefa = New-ScheduledTaskAction -Execute $Python -Argument "`"$Script`"" -WorkingDirectory $Raiz
    $gatilho = New-ScheduledTaskTrigger -AtLogOn -User $env:USERNAME
    $config = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -RestartCount 3 -RestartInterval (New-TimeSpan -Minutes 1)
    Register-ScheduledTask -TaskName $Nome -Action $acaoTarefa -Trigger $gatilho -Settings $config -Force | Out-Null
    Start-ScheduledTask -TaskName $Nome
    Write-Host "Servico instalado e iniciado: http://localhost:8765"
  }
  'iniciar' { Start-ScheduledTask -TaskName $Nome; Write-Host 'Iniciado: http://localhost:8765' }
  'parar' {
    Stop-ScheduledTask -TaskName $Nome -ErrorAction SilentlyContinue
    Get-CimInstance Win32_Process -Filter "Name like 'python%'" |
      Where-Object { $_.CommandLine -like '*servidor_interface.py*' } |
      ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }
    Write-Host 'Parado.'
  }
  'status' {
    $t = Get-ScheduledTask -TaskName $Nome -ErrorAction SilentlyContinue
    if ($t) { Write-Host "Tarefa: $($t.State) - http://localhost:8765" } else { Write-Host 'Nao instalado.' }
  }
  'desinstalar' {
    & $PSCommandPath parar
    Unregister-ScheduledTask -TaskName $Nome -Confirm:$false -ErrorAction SilentlyContinue
    Write-Host 'Desinstalado.'
  }
}
