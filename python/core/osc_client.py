"""
Wrapper OSC para Mathematical Dreams.
Centraliza las conexiones a SuperCollider y TouchDesigner.
"""

from pythonosc.udp_client import SimpleUDPClient


SC_HOST = "127.0.0.1"
SC_PORT = 57120

TD_HOST = "127.0.0.1"
TD_PORT = 9000


class MathDreamsOSC:
    def __init__(self, connect_sc=True, connect_td=True):
        self._sc = SimpleUDPClient(SC_HOST, SC_PORT) if connect_sc else None
        self._td = SimpleUDPClient(TD_HOST, TD_PORT) if connect_td else None

    def sc(self, address: str, *args):
        if self._sc:
            self._sc.send_message(address, list(args) if len(args) > 1 else args[0])

    def td(self, address: str, *args):
        if self._td:
            self._td.send_message(address, list(args) if len(args) > 1 else args[0])

    def broadcast(self, address: str, value):
        """Envía el mismo valor a ambos sistemas."""
        self.sc(address, value)
        self.td(address, value)

    def synth_freq(self, hz: float):
        self.sc("/synth/freq", float(hz))

    def synth_amp(self, amp: float):
        self.sc("/synth/amp", float(amp))

    def visual_pos(self, x: float, y: float, z: float = 0.0):
        self.td("/visual/x", float(x))
        self.td("/visual/y", float(y))
        self.td("/visual/z", float(z))

    def visual_color(self, r: float, g: float, b: float):
        self.td("/visual/color_r", float(r))
        self.td("/visual/color_g", float(g))
        self.td("/visual/color_b", float(b))
