"""Servidor local da interface (estilo VS Code + agente).

Uso: python src/servidor_interface.py  ->  http://localhost:8765
Só biblioteca padrão; o chat chama o agente de investimentos de verdade.
"""
import json
from http.server import BaseHTTPRequestHandler, HTTPServer
from pathlib import Path
from agente_investimentos import responder

INTERFACE = Path(__file__).resolve().parent.parent / "interface" / "index.html"

class Manipulador(BaseHTTPRequestHandler):
    def do_GET(self):
        if self.path in ("/", "/index.html"):
            corpo = INTERFACE.read_bytes()
            self.send_response(200)
            self.send_header("Content-Type", "text/html; charset=utf-8")
            self.send_header("Content-Length", str(len(corpo)))
            self.end_headers()
            self.wfile.write(corpo)
        else:
            self.send_error(404)

    def do_POST(self):
        if self.path != "/api/agente":
            self.send_error(404)
            return
        tamanho = int(self.headers.get("Content-Length", 0))
        pedido = json.loads(self.rfile.read(tamanho) or b"{}")
        try:
            resposta = responder(pedido.get("mensagem", "")) or "Até logo!"
        except Exception as e:
            resposta = f"Erro ao executar o modelo: {e}"
        corpo = json.dumps({"resposta": resposta}, ensure_ascii=False).encode()
        self.send_response(200)
        self.send_header("Content-Type", "application/json; charset=utf-8")
        self.send_header("Content-Length", str(len(corpo)))
        self.end_headers()
        self.wfile.write(corpo)

    def log_message(self, *args):
        pass

if __name__ == "__main__":
    print("Interface do agente em http://localhost:8765  (Ctrl+C para parar)")
    HTTPServer(("127.0.0.1", 8765), Manipulador).serve_forever()
