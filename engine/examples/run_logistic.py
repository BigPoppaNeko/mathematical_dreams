"""
Primer experimento integrado: Mapa Logístico → SC + TD

Ejecutar con SuperCollider abierto y dream_receiver.scd cargado.

Demostración interactiva:
  - Presiona Enter para avanzar por los regímenes de r
  - Observa cómo el mismo parámetro transforma audio y visual
"""

import time
import sys
import os

sys.path.insert(0, os.path.abspath(os.path.join(os.path.dirname(__file__), "../..")))

from engine import DreamEngine
from engine.phenomena import LogisticMap

REGIMENES = [
    (2.0,  "Punto fijo: converge a una nota"),
    (3.0,  "Primera bifurcación: dos notas alternando"),
    (3.44, "Cuatro notas en ciclo"),
    (3.54, "Ocho notas en ciclo (casi caos)"),
    (3.7,  "Caos parcial: ventanas de orden"),
    (3.9,  "Caos total: máxima imprevisibilidad"),
    (4.0,  "Caos máximo: ergodicidad"),
]


def main():
    engine = DreamEngine(step_rate=15)
    fenomeno = LogisticMap(r=2.0, x0=0.5)
    engine.load(fenomeno).start()

    print("\nMapa Logístico → Dream Engine")
    print("=" * 45)
    print("SC escucha en: /md/logistic/trigger")
    print("TD escucha en: /md/logistic/visual/*")
    print("=" * 45)

    for r, descripcion in REGIMENES:
        print(f"\nr = {r}")
        print(f"  {descripcion}")
        engine.set_param("r", r)
        input("  [Enter] para siguiente régimen...")

    print("\nFinalizando.")
    engine.stop()


if __name__ == "__main__":
    main()
