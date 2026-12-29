# Instaladores por ambiente

Um comando instala tudo: ambiente virtual, dependências, modelo de exemplo,
serviço (sobe no login) e abre a interface em http://localhost:8765.

| Sistema | Comando |
|---|---|
| Windows | `powershell -ExecutionPolicy Bypass -File instaladores\instalar-windows.ps1` |
| Linux | `./instaladores/instalar-linux.sh` |
| macOS | `./instaladores/instalar-macos.sh` |

Pré-requisito: Python 3.11+ e Git. Para baixar o projeto antes:
`git clone https://github.com/joseadrianodarocha/cpdjadar.git`
