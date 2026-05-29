"""
Clase base del Dream Engine.

Un Phenomenon es una entidad matemática que existe simultáneamente
como estructura, sonido, imagen y comportamiento.
"""

from abc import ABC, abstractmethod


class Phenomenon(ABC):
    """
    Unidad atómica del Dream Engine.

    Contrato:
      - params: dict fijo que define el carácter del sistema (r=3.8, sigma=10...)
      - step()  → avanza la ecuación, retorna el nuevo estado como dict
      - audio() → mapea el estado a parámetros de síntesis
      - visual()→ mapea el estado a parámetros gráficos

    Los dicts de estado definen el namespace OSC automáticamente:
      {'x': 0.5, 'y': 0.3} → /md/{name}/state/x, /md/{name}/state/y
    """

    name: str  # Identificador único. Define el namespace OSC.

    def __init__(self, **params):
        self.params = params
        self._n = 0
        self.reset()

    @abstractmethod
    def reset(self) -> None:
        """Reinicia al estado inicial. Llamado en __init__ y por el Engine."""
        ...

    @abstractmethod
    def step(self) -> dict:
        """
        Avanza un paso de la ecuación.
        Retorna el estado actual como dict de valores numéricos.
        """
        ...

    @abstractmethod
    def audio_projection(self, state: dict) -> dict:
        """
        Mapea el estado a parámetros de síntesis.

        Claves recomendadas (no obligatorias):
          freq      : frecuencia en Hz
          amp       : amplitud [0, 1]
          pan       : panorámica [-1, 1]
          note_dur  : duración de nota en segundos (para síntesis percusiva)
          mod_freq  : frecuencia de modulación (FM, AM)
          cutoff    : frecuencia de corte de filtro
        """
        ...

    @abstractmethod
    def visual_projection(self, state: dict) -> dict:
        """
        Mapea el estado a parámetros visuales.

        Claves recomendadas (no obligatorias):
          x, y, z   : posición normalizada [-1, 1]
          hue       : tono de color [0, 1]
          saturation: saturación [0, 1]
          brightness: brillo [0, 1]
          scale     : escala relativa
          trail     : longitud de estela (entero)
        """
        ...

    @property
    def osc_namespace(self) -> str:
        return f"/md/{self.name}"
