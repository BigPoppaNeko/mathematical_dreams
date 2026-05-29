# Arquitectura del Dream Engine

## El problema que resuelve

Sin esta arquitectura, cada experimento es un script aislado.
Con ella, cada fenómeno matemático es un objeto que:
- se puede cargar, correr, pausar y recargar
- emite OSC automáticamente en un namespace predecible
- define su propia proyección de audio y visual

## Diagrama de flujo

```
Python (Dream Engine)
│
├── Phenomenon.step()           ← evoluciona la ecuación
│     └── retorna dict {x, y, z, ...}
│
├── Phenomenon.audio_projection(state)
│     └── retorna dict {freq, amp, pan, ...}
│
├── Phenomenon.visual_projection(state)
│     └── retorna dict {x, y, hue, ...}
│
└── OscBus.emit_*(nombre, dict)
      │
      ├── /md/{nombre}/state/*   → SC + TD  (estado matemático bruto)
      ├── /md/{nombre}/audio/*   → SC       (parámetros de síntesis)
      ├── /md/{nombre}/trigger   → SC       (bundle percusivo)
      └── /md/{nombre}/visual/*  → TD       (parámetros gráficos)

SuperCollider
  OSCdef(\md_logistic_trigger) → Synth(\md_perc)
  OSCdef(\md_lorenz_audio_freq) → ~lorenz_synth.set(\freq, ...)

TouchDesigner
  OSC In CHOP → select channel → geometry / shader params
```

## Estructura de carpetas

```
mathematical_dreams/
│
├── engine/                     # Dream Engine (Python)
│   ├── core/
│   │   ├── phenomenon.py       # Clase base abstracta
│   │   ├── osc_bus.py          # Sistema nervioso OSC
│   │   └── engine.py           # Runner con threading
│   ├── phenomena/              # Un archivo por fenómeno
│   │   ├── logistic_map.py
│   │   ├── lorenz.py
│   │   ├── lissajous.py
│   │   └── ...                 # harmonic_series, julia, etc.
│   └── examples/               # Scripts de demostración
│       └── run_logistic.py
│
├── supercollider/
│   ├── engine/                 # SC del Dream Engine
│   │   ├── synth_bank.scd      # SynthDefs compartidos
│   │   └── dream_receiver.scd  # OSCdefs del protocolo /md/
│   ├── sketches/               # Experimentos libres de SC (aprendizaje)
│   │   └── 006_caos_logistico.scd   ← aquí van los scripts actuales
│   └── startup/
│       └── boot.scd
│
├── touchdesigner/
│   ├── engine/                 # Proyecto TD base con OSC In + routing
│   └── components/             # Sub-redes TD reutilizables
│
├── shaders/
│   ├── phenomena/              # GLSL para fractales, reacción-difusión
│   └── utils/                  # Funciones GLSL reutilizables (hsv2rgb, etc.)
│
├── experiments/                # Experimentos integrados multi-herramienta
│   ├── 001_pythagorean_harmony/
│   ├── 002_logistic_integrated/
│   └── NNN_nombre/
│       ├── notes.md            # Observaciones: qué salió, qué falló
│       ├── run.py              # Script Python del experimento
│       └── sc_patch.scd        # Patch SC específico (si difiere del engine)
│
└── docs/
    ├── philosophy.md
    ├── architecture.md         # Este archivo
    ├── osc_protocol.md
    └── roadmap.md
```

## Cómo añadir un nuevo fenómeno

1. Crear `engine/phenomena/nombre.py` con una clase que herede de `Phenomenon`
2. Implementar `reset()`, `step()`, `audio_projection()`, `visual_projection()`
3. Añadir el import a `engine/phenomena/__init__.py`
4. Añadir OSCdefs en `dream_receiver.scd` para el nuevo namespace
5. Registrar el nombre en la tabla de `docs/osc_protocol.md`

No tocar el Engine, el Bus, ni el protocolo base.

## Invariantes del sistema

- **Python es el único que genera matemáticas.** SC y TD solo renderizan.
- **El OscBus no sabe qué es un fenómeno.** Solo envía dicts a namespaces.
- **Cada fenómeno es stateless externamente.** El Engine puede reiniciarlo en cualquier momento.
- **El protocolo OSC es jerárquico.** `/md/nombre/dominio/param` — nunca paths planos.
- **Los sketches de SC son libres.** No tienen que seguir el protocolo. Son para aprender.
