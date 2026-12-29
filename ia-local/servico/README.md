# Interface como serviço

Sobe sozinha no login e pode ser parada como aplicativo, nos três sistemas.
Endereço: http://localhost:8765

## Windows (PowerShell, sem admin — Tarefa Agendada)
```powershell
.\servico\servico.ps1 instalar
.\servico\servico.ps1 parar
.\servico\servico.ps1 iniciar
.\servico\servico.ps1 status
.\servico\servico.ps1 desinstalar
```
Se o PowerShell bloquear o script: `Set-ExecutionPolicy -Scope CurrentUser RemoteSigned`

### Atalho na área de trabalho (Windows)
Cria o atalho **IA Local** na área de trabalho. Ao clicar, ele inicia o
serviço (se estiver parado) e abre http://localhost:8765 no navegador:
```bash
powershell -ExecutionPolicy Bypass -File servico/criar-atalho.ps1
```

## Linux (systemd do usuário)
```bash
./servico/servico.sh instalar
./servico/servico.sh parar
./servico/servico.sh iniciar
./servico/servico.sh status
./servico/servico.sh desinstalar
```

## macOS (launchd)
```bash
./servico/servico.sh instalar
./servico/servico.sh parar
./servico/servico.sh iniciar
./servico/servico.sh status
./servico/servico.sh desinstalar
```

Pré-requisito nos três: ambiente instalado (`./scripts/instalar.sh`).
