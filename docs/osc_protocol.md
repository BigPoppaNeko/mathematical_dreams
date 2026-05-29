# Protocolo OSC — Dream Engine v2

El protocolo sigue el esquema:

```
/md/{fenómeno}/{dominio}/{parámetro}   valor
```

Donde `md` = Mathematical Dreams, `fenómeno` es el nombre del Phenomenon,
`dominio` es `state`, `audio`, o `visual`.

---

## Puertos

| Sistema        | Escucha en | Enviado por |
|----------------|------------|-------------|
| SuperCollider  | `57120`    | Python      |
| TouchDesigner  | `9000`     | Python      |
| Python feedback| `8000`     | SC / TD     |

---

## Mensajes del Motor (lifecycle)

| Dirección              | Tipo     | Descripción                         |
|------------------------|----------|-------------------------------------|
| `/md/engine/load`      | `string` | Nombre del fenómeno cargado         |
| `/md/engine/start`     | —        | El fenómeno empieza a correr        |
| `/md/engine/stop`      | —        | El fenómeno se detiene              |
| `/md/clock/bpm`        | `float`  | Tempo global del motor              |
| `/md/clock/beat`       | `int`    | Pulso global (contador)             |

---

## Mensajes de Estado (broadcast → todos)

Emitidos en cada paso del fenómeno. Los keys del dict `step()` definen
las direcciones automáticamente:

```
/md/{nombre}/state/{key}   float
```

Ejemplos:
```
/md/logistic/state/x       0.732
/md/lorenz/state/x         -8.431
/md/lorenz/state/y          15.2
/md/lorenz/state/z          28.7
/md/lissajous/state/x       0.866
/md/lissajous/state/speed   2.341
```

---

## Trigger Bundle (→ SuperCollider)

Para síntesis percusiva/discreta, se envía un bundle compacto en cada paso:

```
/md/{nombre}/trigger   [freq: float, amp: float, pan: float, dur: float]
```

SC recibe los cuatro valores en un solo mensaje → `Synth(\md_perc, [...])`

---

## Mensajes de Audio (→ SuperCollider)

Parámetros individuales para síntesis continua (p. ej. Lorenz):

| Dirección                    | Tipo    | Descripción                    |
|------------------------------|---------|--------------------------------|
| `/md/{nombre}/audio/freq`    | `float` | Frecuencia Hz                  |
| `/md/{nombre}/audio/amp`     | `float` | Amplitud [0, 1]                |
| `/md/{nombre}/audio/pan`     | `float` | Panorámica [-1, 1]             |
| `/md/{nombre}/audio/mod_ratio`| `float`| Ratio de modulación FM         |
| `/md/{nombre}/audio/cutoff`  | `float` | Frecuencia de corte Hz         |
| `/md/{nombre}/audio/note_dur`| `float` | Duración de nota (s)           |

---

## Mensajes Visuales (→ TouchDesigner)

| Dirección                      | Tipo    | Descripción                  |
|--------------------------------|---------|------------------------------|
| `/md/{nombre}/visual/x`        | `float` | Posición X normalizada [-1,1]|
| `/md/{nombre}/visual/y`        | `float` | Posición Y normalizada [-1,1]|
| `/md/{nombre}/visual/z`        | `float` | Posición Z normalizada [-1,1]|
| `/md/{nombre}/visual/hue`      | `float` | Tono de color [0, 1]         |
| `/md/{nombre}/visual/saturation`| `float`| Saturación [0, 1]            |
| `/md/{nombre}/visual/brightness`| `float`| Brillo [0, 1]                |
| `/md/{nombre}/visual/scale`    | `float` | Escala relativa              |
| `/md/{nombre}/visual/trail`    | `float` | Longitud de estela (pasos)   |

---

## Convenciones

- Todos los floats normalizados en [0,1] o [-1,1] según dominio.
- Frecuencias siempre en Hz.
- Ángulos siempre en radianes.
- El estado bruto puede contener valores no normalizados (son los valores matemáticos directos).
- Cada fenómeno documenta sus rangos reales en su docstring.

---

## Fenómenos registrados

| Nombre       | Clase Python     | Tipo matemático        |
|--------------|------------------|------------------------|
| `logistic`   | LogisticMap      | Mapa iterativo         |
| `lorenz`     | LorenzAttractor  | ODE caótica            |
| `lissajous`  | LissajousCurve   | Curva paramétrica      |
| `mandelbrot` | *(pendiente)*    | Conjunto fractal       |
| `julia`      | *(pendiente)*    | Familia fractal        |
| `gameoflife` | *(pendiente)*    | Autómata celular       |
| `harmonic`   | *(pendiente)*    | Serie armónica         |
| `polyrhythm` | *(pendiente)*    | Teoría de números      |
