"""
Sistema nervioso del Dream Engine.

El OscBus recibe estado matemático y lo transmite a los sistemas de
renderizado. No sabe nada sobre síntesis ni gráficos — solo transmite.

Protocolo de namespaces:
  /md/{nombre}/state/{clave}   → estado bruto (broadcast a todos)
  /md/{nombre}/audio/{clave}   → proyección de audio (→ SC)
  /md/{nombre}/visual/{clave}  → proyección visual (→ TD)
  /md/{nombre}/trigger         → nota discreta: [freq, amp, pan, dur]
  /md/engine/{comando}         → lifecycle: load, start, stop, reset
  /md/clock/bpm                → tempo global
  /md/clock/beat               → pulso global
"""

import logging
from pythonosc.udp_client import SimpleUDPClient


DEFAULT_ENDPOINTS = {
    "sc": ("127.0.0.1", 57120),
    "td": ("127.0.0.1", 9000),
}


class OscBus:
    def __init__(self, endpoints: dict = None):
        self._clients: dict[str, SimpleUDPClient] = {}
        for name, (host, port) in (endpoints or DEFAULT_ENDPOINTS).items():
            try:
                self._clients[name] = SimpleUDPClient(host, port)
                logging.info(f"OscBus: conectado a {name} @ {host}:{port}")
            except Exception as e:
                logging.warning(f"OscBus: no se pudo conectar a {name}: {e}")

    # ── Envío primitivo ────────────────────────────────────────────────

    def send(self, endpoint: str, address: str, *values):
        client = self._clients.get(endpoint)
        if not client:
            return
        payload = list(values) if len(values) > 1 else (values[0] if values else [])
        client.send_message(address, payload)

    def broadcast(self, address: str, *values, to: list = None):
        for ep in (to or list(self._clients.keys())):
            self.send(ep, address, *values)

    # ── Emisión de fenómenos ────────────────────────────────────────────

    def emit_state(self, phenomenon_name: str, state: dict):
        """Estado bruto → todos los sistemas."""
        ns = f"/md/{phenomenon_name}/state"
        for key, value in state.items():
            self.broadcast(f"{ns}/{key}", float(value))

    def emit_audio(self, phenomenon_name: str, audio: dict):
        """Proyección de audio → SuperCollider."""
        ns = f"/md/{phenomenon_name}/audio"
        for key, value in audio.items():
            self.send("sc", f"{ns}/{key}", float(value))

        # Bundle compacto para síntesis percusiva
        trigger = [
            float(audio.get("freq", 440)),
            float(audio.get("amp", 0.3)),
            float(audio.get("pan", 0.0)),
            float(audio.get("note_dur", 0.1)),
        ]
        self.send("sc", f"/md/{phenomenon_name}/trigger", *trigger)

    def emit_visual(self, phenomenon_name: str, visual: dict):
        """Proyección visual → TouchDesigner."""
        ns = f"/md/{phenomenon_name}/visual"
        for key, value in visual.items():
            self.send("td", f"{ns}/{key}", float(value))

    # ── Comandos del motor ─────────────────────────────────────────────

    def engine_command(self, command: str, *args):
        payload = [str(a) for a in args] if args else []
        self.broadcast(f"/md/engine/{command}", *payload)

    def tick(self, bpm: float, beat: int):
        self.broadcast("/md/clock/bpm", float(bpm))
        self.broadcast("/md/clock/beat", int(beat))
