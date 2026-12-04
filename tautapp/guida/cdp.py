"""Client minimo del Chrome DevTools Protocol (solo libreria standard).

Usato da 01_schermate.py per catturare le schermate della guida: chromote in R
non risponde con Chrome 157 su questo PC (12/11/2026).
"""
import base64, json, os, socket, struct, subprocess, tempfile, time, urllib.request


class Chrome:
    def __init__(self, porta=9333, chrome=r"C:\Program Files\Google\Chrome\Application\chrome.exe"):
        self.profilo = tempfile.mkdtemp(prefix="guida_chrome_")
        self.proc = subprocess.Popen([chrome, "--headless=new", f"--remote-debugging-port={porta}",
                                      f"--user-data-dir={self.profilo}", "--no-first-run",
                                      "--hide-scrollbars", "about:blank"],
                                     stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        for _ in range(60):
            try:
                pagine = json.load(urllib.request.urlopen(f"http://127.0.0.1:{porta}/json", timeout=2))
                ws = [p for p in pagine if p["type"] == "page"][0]["webSocketDebuggerUrl"]
                break
            except Exception:
                time.sleep(1)
        else:
            raise RuntimeError("Chrome non risponde")
        self._connetti(ws)
        self.n = 0

    def _connetti(self, ws):
        hp, percorso = ws[len("ws://"):].split("/", 1)
        host, porta = hp.split(":")
        self.s = socket.create_connection((host, int(porta)))
        chiave = base64.b64encode(os.urandom(16)).decode()
        self.s.sendall((f"GET /{percorso} HTTP/1.1\r\nHost: {hp}\r\nUpgrade: websocket\r\n"
                        f"Connection: Upgrade\r\nSec-WebSocket-Key: {chiave}\r\n"
                        "Sec-WebSocket-Version: 13\r\n\r\n").encode())
        risposta = b""
        while b"\r\n\r\n" not in risposta:
            risposta += self.s.recv(1)
        self.buf = b""

    def _invia(self, testo):
        dati = testo.encode()
        testa = bytearray([0x81])
        n = len(dati)
        if n < 126:
            testa.append(0x80 | n)
        elif n < 65536:
            testa.append(0x80 | 126); testa += struct.pack(">H", n)
        else:
            testa.append(0x80 | 127); testa += struct.pack(">Q", n)
        maschera = os.urandom(4)
        self.s.sendall(bytes(testa) + maschera + bytes(b ^ maschera[i % 4] for i, b in enumerate(dati)))

    def _leggi(self, k):
        while len(self.buf) < k:
            pezzo = self.s.recv(1 << 20)
            if not pezzo:
                raise RuntimeError("connessione chiusa")
            self.buf += pezzo
        out, self.buf = self.buf[:k], self.buf[k:]
        return out

    def _ricevi(self):
        messaggio = b""
        while True:
            b0, b1 = self._leggi(2)
            n = b1 & 0x7F
            if n == 126:
                n = struct.unpack(">H", self._leggi(2))[0]
            elif n == 127:
                n = struct.unpack(">Q", self._leggi(8))[0]
            messaggio += self._leggi(n)
            if b0 & 0x80:
                return messaggio.decode()

    def cmd(self, metodo, **param):
        self.n += 1
        self._invia(json.dumps({"id": self.n, "method": metodo, "params": param}))
        while True:
            r = json.loads(self._ricevi())
            if r.get("id") == self.n:
                if "error" in r:
                    raise RuntimeError(r["error"])
                return r.get("result", {})

    def js(self, codice):
        r = self.cmd("Runtime.evaluate", expression=codice, awaitPromise=True, returnByValue=True)
        return r.get("result", {}).get("value")

    def chiudi(self):
        try:
            self.cmd("Browser.close")
        except Exception:
            pass
        try:
            self.proc.wait(timeout=10)
        except subprocess.TimeoutExpired:
            self.proc.kill()
