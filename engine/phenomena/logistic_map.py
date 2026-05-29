"""
Mapa Logístico: x_{n+1} = r · x_n · (1 − x_n)

La ecuación más simple que produce caos. Ideal como primer fenómeno
porque tiene un solo parámetro (r) con comportamiento completamente
clasificado: extinción → punto fijo → bifurcaciones → caos.

Clases de comportamiento:
  r < 1    → extinción (x → 0)
  1 < r < 3 → punto fijo estable (una nota constante)
  r ≈ 3.0  → primera bifurcación: dos puntos alternando
  r ≈ 3.44 → cuatro puntos
  r > 3.57 → caos determinista
  r = 4.0  → caos máximo, ergodicidad total
"""

import math
from ..core.phenomenon import Phenomenon


class LogisticMap(Phenomenon):
    name = "logistic"

    def __init__(self, r: float = 3.8, x0: float = 0.5,
                 freq_lo: float = 80.0, freq_hi: float = 2000.0):
        super().__init__(r=r, x0=x0, freq_lo=freq_lo, freq_hi=freq_hi)

    def reset(self):
        self._x = self.params["x0"]

    def step(self) -> dict:
        r = self.params["r"]
        self._x = r * self._x * (1.0 - self._x)
        return {"x": self._x, "r": r}

    def audio_projection(self, state: dict) -> dict:
        x = state["x"]
        lo, hi = self.params["freq_lo"], self.params["freq_hi"]

        # x ∈ (0,1) → Hz en escala logarítmica (percibida como lineal)
        freq = lo * math.exp(x * math.log(hi / lo)) if x > 0 else lo

        # El caos (r > 3.57) produce valores más extremos → bajar amplitud
        r_norm = (self.params["r"] - 1.0) / 3.0
        amp = 0.35 * (1.0 - 0.3 * r_norm)

        return {
            "freq": freq,
            "amp": max(0.05, min(0.5, amp)),
            "pan": (x - 0.5) * 1.6,
            "note_dur": 0.07,
        }

    def visual_projection(self, state: dict) -> dict:
        x = state["x"]
        r = state["r"]
        r_norm = (r - 1.0) / 3.0  # [0,1] donde 1 = caos máximo

        return {
            "x": (x - 0.5) * 2.0,        # [-1, 1]
            "y": r_norm * 2.0 - 1.0,      # r como posición vertical
            "brightness": x,
            "hue": r_norm * 0.35,          # azul=orden, amarillo=caos
            "saturation": 0.6 + x * 0.4,
            "scale": 0.5 + x * 0.5,
        }
