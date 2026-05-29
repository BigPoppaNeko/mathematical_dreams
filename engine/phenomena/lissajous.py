"""
Curvas de Lissajous: x(t) = A·sin(at + δ),  y(t) = B·sin(bt)

Las figuras emergen de la relación entre dos frecuencias.
Si a/b es racional → figura cerrada (periódica).
Si a/b es irracional → figura que llena el espacio (cuasi-periódica).

Conexión armónica directa:
  a/b = 1/1 → círculo / elipse (unísono)
  a/b = 2/1 → figura-8 (octava)
  a/b = 3/2 → espiral doble (quinta justa)
  a/b = 5/4 → tercera mayor
  a/b = 7/4 → séptima menor
  a/b = φ   → espiral áurea (casi-periódica)

La misma relación de frecuencias que produce consonancia musical
produce simetría visual. Son la misma matemática en dos dominios.
"""

import math
from ..core.phenomenon import Phenomenon

PHI = (1 + math.sqrt(5)) / 2  # razón áurea


class LissajousCurve(Phenomenon):
    name = "lissajous"

    def __init__(self,
                 freq_a: float = 3.0,
                 freq_b: float = 2.0,
                 delta: float = math.pi / 4,
                 speed: float = 0.01,
                 amp_a: float = 1.0,
                 amp_b: float = 1.0):
        super().__init__(
            freq_a=freq_a, freq_b=freq_b, delta=delta,
            speed=speed, amp_a=amp_a, amp_b=amp_b
        )

    def reset(self):
        self._t = 0.0

    def step(self) -> dict:
        p = self.params
        self._t += p["speed"]

        x = p["amp_a"] * math.sin(p["freq_a"] * self._t + p["delta"])
        y = p["amp_b"] * math.sin(p["freq_b"] * self._t)

        # Velocidad de la partícula (= "energía" instantánea)
        vx = p["amp_a"] * p["freq_a"] * math.cos(p["freq_a"] * self._t + p["delta"])
        vy = p["amp_b"] * p["freq_b"] * math.cos(p["freq_b"] * self._t)
        speed = math.sqrt(vx**2 + vy**2)

        return {"x": x, "y": y, "vx": vx, "vy": vy, "speed": speed, "t": self._t}

    def audio_projection(self, state: dict) -> dict:
        p = self.params
        # Las frecuencias de la curva SE CONVIERTEN en las frecuencias del sonido
        # Esto no es metáfora — es literalmente la misma relación matemática
        base_freq = 110.0  # A2
        freq_a = base_freq * p["freq_a"]
        freq_b = base_freq * p["freq_b"]

        # La posición x modula la freq, y modula la amplitud
        freq = freq_a * (1.0 + 0.02 * state["x"])
        amp = 0.25 + 0.15 * abs(state["y"])

        # Velocidad alta → timbre más brillante (más armónicos)
        brightness = min(1.0, state["speed"] / (p["freq_a"] + p["freq_b"]))

        return {
            "freq": freq,
            "freq_b": freq_b,
            "amp": amp,
            "brightness": brightness,
            "pan": state["x"],
            "note_dur": 0.05,
        }

    def visual_projection(self, state: dict) -> dict:
        # Ángulo de la velocidad → tono de color
        angle = math.atan2(state["vy"], state["vx"])
        hue = (angle + math.pi) / (2 * math.pi)

        # Velocidad → brillo (los puntos lentos son más brillantes)
        p = self.params
        max_speed = p["freq_a"] + p["freq_b"]
        speed_n = min(1.0, state["speed"] / max_speed)

        return {
            "x": state["x"],
            "y": state["y"],
            "hue": hue,
            "saturation": 0.9,
            "brightness": 0.3 + (1.0 - speed_n) * 0.7,
            "scale": 0.3 + speed_n * 0.4,
            "trail": 500,
        }
