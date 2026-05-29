"""
Segundo experimento: Curvas de Lissajous → SC + TD

Las mismas razones matemáticas que producen consonancia musical
producen simetría visual. No es metáfora — es la misma ecuación.

Ejecutar con SuperCollider abierto y dream_receiver.scd cargado:
    python engine/examples/run_lissajous.py
"""

import time
import sys
import os

sys.path.insert(0, os.path.abspath(os.path.join(os.path.dirname(__file__), "../..")))

from engine import DreamEngine
from engine.phenomena import LissajousCurve

# Razones a/b → intervalos musicales → figuras de Lissajous
INTERVALOS = [
    (1, 1,  "Unísono      → círculo / elipse"),
    (2, 1,  "Octava       → figura-8"),
    (3, 2,  "Quinta justa → espiral doble"),
    (4, 3,  "Cuarta justa → trenza de 3"),
    (5, 4,  "Tercera mayor → nudo de 4"),
    (5, 3,  "Sexta mayor  → red de 3×5"),
    (7, 4,  "Séptima menor → red densa"),
]


def main():
    engine = DreamEngine(step_rate=20)
    fenomeno = LissajousCurve(freq_a=1.0, freq_b=1.0, speed=0.02)
    engine.load(fenomeno).start()

    print("\nCurvas de Lissajous → Dream Engine")
    print("=" * 45)
    print("SC escucha en: /md/lissajous/trigger")
    print("TD escucha en: /md/lissajous/visual/*")
    print("=" * 45)
    print("La razón a/b define simultáneamente la figura")
    print("y el intervalo musical que escuchas.")
    print("=" * 45)

    for a, b, descripcion in INTERVALOS:
        print(f"\nfrecA={a}, frecB={b}  →  razón {a}/{b}")
        print(f"  {descripcion}")
        engine.set_param("freq_a", float(a))
        engine.set_param("freq_b", float(b))
        input("  [Enter] para siguiente intervalo...")

    print("\nFinalizando.")
    engine.stop()


if __name__ == "__main__":
    main()
