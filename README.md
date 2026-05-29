# Mathematical Dreams

> *Un laboratorio personal en la intersección de matemáticas, música e imagen.*

No es un producto. No es un framework. Es un microscopio que transforma ecuaciones en experiencias sensoriales.

---

## La Pregunta Central

¿Qué pasa cuando la misma ecuación genera simultáneamente un sonido y una imagen?

Este proyecto explora esa pregunta desde varios ángulos: fractales, atractores caóticos, series armónicas, autómatas celulares, sistemas dinámicos. Cada experimento es una ventana hacia un sistema matemático diferente.

---

## Stack

| Herramienta | Rol |
|---|---|
| **Python** | Motor matemático — calcula, genera datos, orquesta sistemas |
| **SuperCollider** | Motor sonoro — convierte números en audio en tiempo real |
| **TouchDesigner** | Motor visual — convierte números en geometría e imagen |
| **GLSL** | Shaders — geometría fractal directamente en GPU |
| **OSC** | Sistema nervioso — protocolo que conecta todo |

La arquitectura es deliberada:

```
Python (matemáticas)
    ↓ OSC
    ├── SuperCollider (sonido)
    └── TouchDesigner (imagen)
              ↓
           GLSL (shaders)
```

El mismo dato matemático se proyecta simultáneamente como audio y visual. No son dos cosas que van al mismo tiempo — son dos proyecciones del mismo objeto.

---

## Estructura

```
mathematical_dreams/
│
├── python/
│   ├── core/               # Módulos reutilizables (OSC, matemáticas)
│   └── experiments/        # Scripts Python por experimento
│
├── supercollider/
│   ├── startup/            # boot.scd — configuración inicial del servidor
│   ├── synths/             # SynthDefs reutilizables
│   ├── patterns/           # Patterns y secuenciadores
│   ├── osc/                # Receptores OSC
│   └── experiments/        # Sketches y exploración en SC
│
├── touchdesigner/
│   └── experiments/        # Proyectos .toe por experimento
│
├── shaders/
│   ├── utils/              # Funciones GLSL compartidas
│   └── experiments/        # Shaders por experimento
│
├── experiments/            # Experimentos integrados (multi-herramienta)
│   └── 001_pythagorean_harmony/
│
└── docs/
    ├── philosophy.md        # El "por qué" del proyecto
    ├── roadmap.md           # Plan de 3 meses
    └── osc_protocol.md      # Referencia de direcciones OSC
```

---

## Inicio Rápido

### SuperCollider

```supercollider
// 1. Abrir supercollider/startup/boot.scd
// 2. Ejecutar todo el archivo (Ctrl+Shift+Enter)
// 3. Explorar supercollider/experiments/
```

### Python

```bash
cd python
pip install -r requirements.txt
python experiments/001_pythagorean_scale/main.py
```

### Conexión OSC

Por defecto, todos los sistemas escuchan en `localhost`:

| Sistema | Puerto de entrada |
|---|---|
| SuperCollider | `57120` |
| TouchDesigner | `9000` |
| Python | `8000` |

Ver `docs/osc_protocol.md` para la lista completa de direcciones.

---

## Experimentos

Cada experimento es independiente. Algunos usan solo SuperCollider, otros conectan todo el stack.

| # | Nombre | Herramientas | Concepto |
|---|---|---|---|
| [001](experiments/001_pythagorean_harmony/) | Armonía Pitagórica | SuperCollider | Series armónicas, Justa Entonación |

*La lista crece con el laboratorio.*

---

## Temas de Exploración

- Series armónicas y síntesis aditiva
- Fractales (Mandelbrot, Julia, IFS)
- Atractores caóticos (Lorenz, Rössler, Thomas)
- Autómatas celulares (Rule 30, Game of Life)
- Ecuaciones de reacción-difusión (Turing patterns)
- Campos de partículas y simulaciones N-cuerpos
- Sonificación de datos matemáticos
- Poliritmos y teoría de números
- Justa entonación y temperamento musical

---

## Filosofía

Ver [`docs/philosophy.md`](docs/philosophy.md).

El punto de partida: el sonido es vibración matemática, la imagen es geometría proyectada, el caos es orden que no entendemos todavía.

---

## Roadmap

Ver [`docs/roadmap.md`](docs/roadmap.md) — plan de 3 meses desde cero hasta sistemas integrados.

---

## Estado

Trabajo en progreso permanente. Este laboratorio no tiene fecha de entrega.

---

*Construido con SuperCollider, TouchDesigner, Python, GLSL y curiosidad matemática.*
