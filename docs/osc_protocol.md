# Protocolo OSC — Mathematical Dreams

Referencia de puertos y direcciones para la comunicación entre sistemas.

---

## Puertos

| Sistema | Escucha en | Envía a |
|---|---|---|
| SuperCollider | `57120` | — |
| TouchDesigner | `9000` | — |
| Python (feedback) | `8000` | `57120`, `9000` |

---

## Direcciones SuperCollider

### Control de síntesis

| Dirección | Tipo | Descripción |
|---|---|---|
| `/synth/freq` | `float` | Frecuencia del oscilador principal (Hz) |
| `/synth/amp` | `float` | Amplitud global (0.0 – 1.0) |
| `/synth/pan` | `float` | Panorámica (-1.0 izquierda, 1.0 derecha) |
| `/synth/cutoff` | `float` | Frecuencia de corte del filtro (Hz) |
| `/synth/res` | `float` | Resonancia del filtro (0.0 – 1.0) |

### Control de patrones

| Dirección | Tipo | Descripción |
|---|---|---|
| `/pattern/tempo` | `float` | Tempo en BPM |
| `/pattern/start` | — | Iniciar secuenciador |
| `/pattern/stop` | — | Detener secuenciador |
| `/pattern/note` | `int` | Nota MIDI a tocar inmediatamente |

### Experimentos

| Dirección | Tipo | Descripción |
|---|---|---|
| `/experiment/param_a` | `float` | Parámetro genérico A (uso por experimento) |
| `/experiment/param_b` | `float` | Parámetro genérico B |
| `/experiment/param_c` | `float` | Parámetro genérico C |
| `/experiment/trigger` | `int` | Trigger de evento (0 o 1) |

---

## Direcciones TouchDesigner

| Dirección | Tipo | Descripción |
|---|---|---|
| `/visual/x` | `float` | Posición X de elemento (-1.0 – 1.0) |
| `/visual/y` | `float` | Posición Y de elemento (-1.0 – 1.0) |
| `/visual/z` | `float` | Posición Z de elemento (-1.0 – 1.0) |
| `/visual/scale` | `float` | Escala de elemento |
| `/visual/color_r` | `float` | Canal rojo (0.0 – 1.0) |
| `/visual/color_g` | `float` | Canal verde |
| `/visual/color_b` | `float` | Canal azul |
| `/visual/brightness` | `float` | Brillo global |
| `/visual/param_a` | `float` | Parámetro genérico A |
| `/visual/param_b` | `float` | Parámetro genérico B |

---

## Ejemplo de uso desde Python

```python
from pythonosc.udp_client import SimpleUDPClient

sc = SimpleUDPClient("127.0.0.1", 57120)
td = SimpleUDPClient("127.0.0.1", 9000)

# El mismo valor matemático a ambos sistemas
valor = calcular_fractal(x, y)

sc.send_message("/synth/freq", valor * 880 + 110)
td.send_message("/visual/brightness", valor)
```

---

## Convenciones

- Todos los valores flotantes normalizados entre `0.0` y `1.0` salvo que se indique lo contrario.
- Las frecuencias siempre en Hz.
- Los ángulos siempre en radianes.
- Los parámetros de experimentos específicos se documentan en el `notes.md` de cada experimento.
