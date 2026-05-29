"""
Dream Engine — el ejecutor central.

Responsabilidades:
  - Controlar el ritmo de ejecución (step_rate: pasos/segundo)
  - Llamar step(), audio_projection(), visual_projection() en cada tick
  - Enviar todo al OscBus
  - Gestionar el ciclo de vida del fenómeno

Uso:
    engine = DreamEngine(step_rate=30)
    engine.load(LogisticMap(r=3.8)).start()
    ...
    engine.stop()
"""

import time
import threading
import logging
from typing import Optional

from .phenomenon import Phenomenon
from .osc_bus import OscBus


class DreamEngine:
    def __init__(self, bus: OscBus = None, step_rate: float = 30.0):
        self.bus = bus or OscBus()
        self.step_rate = step_rate
        self._phenomenon: Optional[Phenomenon] = None
        self._running = False
        self._thread: Optional[threading.Thread] = None
        self._beat = 0

    # ── Lifecycle ─────────────────────────────────────────────────────

    def load(self, phenomenon: Phenomenon) -> "DreamEngine":
        self.stop()
        self._phenomenon = phenomenon
        self._phenomenon.reset()
        self._beat = 0
        self.bus.engine_command("load", phenomenon.name)
        logging.info(f"DreamEngine: cargado '{phenomenon.name}'")
        return self

    def start(self) -> "DreamEngine":
        if not self._phenomenon:
            raise RuntimeError("Ningún fenómeno cargado. Usa engine.load(fenómeno).")
        self._running = True
        self._thread = threading.Thread(target=self._loop, daemon=True, name="dream-engine")
        self._thread.start()
        self.bus.engine_command("start", self._phenomenon.name)
        logging.info(f"DreamEngine: iniciado @ {self.step_rate} pasos/s")
        return self

    def stop(self) -> "DreamEngine":
        self._running = False
        if self._thread and self._thread.is_alive():
            self._thread.join(timeout=2.0)
        self.bus.engine_command("stop")
        return self

    def reset(self) -> "DreamEngine":
        was_running = self._running
        self.stop()
        if self._phenomenon:
            self._phenomenon.reset()
        if was_running:
            self.start()
        return self

    def set_param(self, key: str, value) -> "DreamEngine":
        """Actualiza un parámetro del fenómeno en caliente."""
        if self._phenomenon:
            self._phenomenon.params[key] = value
        return self

    # ── Loop interno ──────────────────────────────────────────────────

    def _loop(self):
        interval = 1.0 / self.step_rate
        while self._running:
            t0 = time.perf_counter()

            try:
                state = self._phenomenon.step()
                audio = self._phenomenon.audio_projection(state)
                visual = self._phenomenon.visual_projection(state)

                self.bus.emit_state(self._phenomenon.name, state)
                self.bus.emit_audio(self._phenomenon.name, audio)
                self.bus.emit_visual(self._phenomenon.name, visual)

                self._beat += 1
            except Exception as e:
                logging.error(f"DreamEngine error en step: {e}")

            elapsed = time.perf_counter() - t0
            sleep_time = max(0.0, interval - elapsed)
            time.sleep(sleep_time)
