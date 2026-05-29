"""
Atractor de Lorenz: sistema de ecuaciones diferenciales del caos.

dx/dt = σ(y − x)
dy/dt = x(ρ − z) − y
dz/dt = xy − βz

Parámetros clásicos: σ=10, ρ=28, β=8/3
El sistema es caótico pero acotado: la trayectoria nunca escapa
de la forma de mariposa, pero nunca se repite exactamente.

Integración: Euler explícito (simple) o RK4 (más preciso).
Para audio+visual en tiempo real, Euler con dt pequeño es suficiente.

Rangos aproximados del atractor para normalización:
  x ∈ [-25, 25]
  y ∈ [-30, 30]
  z ∈ [0, 50]
"""

import math
from ..core.phenomenon import Phenomenon


class LorenzAttractor(Phenomenon):
    name = "lorenz"

    def __init__(self,
                 sigma: float = 10.0,
                 rho: float = 28.0,
                 beta: float = 8.0 / 3.0,
                 dt: float = 0.005,
                 x0: float = 1.0,
                 y0: float = 0.0,
                 z0: float = 0.0):
        super().__init__(sigma=sigma, rho=rho, beta=beta, dt=dt, x0=x0, y0=y0, z0=z0)

    def reset(self):
        p = self.params
        self._x = p["x0"]
        self._y = p["y0"]
        self._z = p["z0"]

    def step(self) -> dict:
        p = self.params
        dt = p["dt"]

        dx = p["sigma"] * (self._y - self._x)
        dy = self._x * (p["rho"] - self._z) - self._y
        dz = self._x * self._y - p["beta"] * self._z

        self._x += dx * dt
        self._y += dy * dt
        self._z += dz * dt

        return {"x": self._x, "y": self._y, "z": self._z}

    def audio_projection(self, state: dict) -> dict:
        # z ∈ [0, 50] → frecuencia en 4 octavas
        z_n = max(0.0, min(1.0, state["z"] / 50.0))
        freq = 60.0 * (2.0 ** (z_n * 4.0))  # 60 Hz → 960 Hz

        # x controla el paneo (la mariposa oscila entre -x y +x)
        pan = max(-1.0, min(1.0, state["x"] / 25.0))

        # y controla la amplitud y la modulación FM
        y_n = abs(state["y"]) / 30.0
        amp = 0.08 + y_n * 0.25

        # Velocidad de cambio → densidad tímbrica
        mod_ratio = 1.0 + z_n * 3.0

        return {
            "freq": freq,
            "amp": amp,
            "pan": pan,
            "mod_ratio": mod_ratio,
            "note_dur": 0.04,
        }

    def visual_projection(self, state: dict) -> dict:
        x_n = max(-1.0, min(1.0, state["x"] / 25.0))
        y_n = max(-1.0, min(1.0, state["y"] / 30.0))
        z_n = max(0.0, min(1.0, state["z"] / 50.0))

        # Alas de la mariposa: z_n determina en qué ala estamos
        in_left_wing = state["x"] < 0

        return {
            "x": x_n,
            "y": y_n,
            "z": z_n * 2.0 - 1.0,
            "hue": z_n * 0.55,              # frío (abajo) → cálido (arriba)
            "saturation": 0.8,
            "brightness": 0.4 + abs(x_n) * 0.6,
            "trail": 300,
            "wing": 0.0 if in_left_wing else 1.0,
        }
