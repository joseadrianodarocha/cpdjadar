# IA Local — ambiente para criação de modelos

Ambiente local para criar, treinar e testar modelos de IA (machine learning e deep learning leve em CPU), com scripts prontos para baixar, instalar e configurar.

## Instalação rápida (Linux/macOS/Windows Git Bash)

```bash
git clone https://github.com/joseadrianodarocha/cpdjadar.git
cd cpdjadar/ia-local
chmod +x scripts/*.sh
./scripts/instalar.sh
```

O script cria o ambiente virtual `.venv`, instala as dependências de `requirements.txt` e roda o teste de verificação.

## Uso

```bash
source .venv/bin/activate   # Windows Git Bash: source .venv/Scripts/activate
python src/treinar_exemplo.py     # treina e salva um modelo de exemplo em models/
python src/prever_exemplo.py      # carrega o modelo e faz previsões
jupyter lab                        # notebooks em notebooks/
```

## Scripts

| Script | O que faz |
|---|---|
| `scripts/baixar.sh` | Baixa/clona o projeto do GitHub (ou atualiza com `git pull`) |
| `scripts/instalar.sh` | Cria `.venv`, instala dependências e verifica |
| `scripts/configurar.sh` | Configura kernel do Jupyter e variáveis de ambiente |
| `scripts/verificar.sh` | Testa imports e treina o modelo de exemplo |
| `scripts/instalar_pytorch.sh` | (Opcional) Instala PyTorch CPU para redes neurais |

## Estrutura

```
ia-local/
├── scripts/        # shell scripts de download, instalação e configuração
├── src/            # código de treino e previsão
├── notebooks/      # Jupyter notebooks
├── data/           # datasets (não versionados)
├── models/         # modelos treinados (não versionados)
└── requirements.txt
```

## Requisitos

- Python 3.10+
- ~2 GB de disco para o ambiente base (PyTorch CPU adiciona ~1 GB)
- Funciona em CPU; GPU é opcional

## Agente de investimentos

Agente local que conversa no terminal e usa o modelo (`src/modelo_investimentos.py`):

```bash
python src/agente_investimentos.py                 # conversa interativa
python src/agente_investimentos.py "analisa ITSA4" # um comando só
```

Comandos: `analisa TICKER`, `compara A B C`, `carteira`, `indicadores TICKER`, `ajuda`, `sair`.
Não é recomendação de investimento.

## Interface (estilo VS Code + agente)

```bash
python src/servidor_interface.py
# abra http://localhost:8765
```

Explorador de arquivos, editor com abas, terminal e painel do agente à direita —
o chat executa o modelo de verdade.

## Interface como serviço (Windows, Linux, macOS)

Sobe no login e para como aplicativo — detalhes em `servico/README.md`:

```powershell
.\servico\servico.ps1 instalar   # Windows
```
```bash
./servico/servico.sh instalar     # Linux e macOS
```

## Instalador por ambiente

Um comando instala tudo e abre a interface (detalhes em `instaladores/README.md`):

- Windows: `powershell -ExecutionPolicy Bypass -File instaladores\instalar-windows.ps1`
- Linux: `./instaladores/instalar-linux.sh`
- macOS: `./instaladores/instalar-macos.sh`
