# Roadmap — 3 Meses

Un plan de aprendizaje progresivo. No es rígido — es una brújula.

---

## Mes 1 — El Sonido Como Matemática

*Objetivo: SuperCollider como instrumento matemático. Hacer que las ecuaciones suenen.*

### Semana 1 — El Universo Sonoro de SuperCollider
- Arquitectura sclang / scsynth
- SinOsc, Saw, Pulse, WhiteNoise
- Frecuencia como función: f(t) = A · sin(2π · freq · t)
- **Experimento**: primeros sonidos deliberados

### Semana 2 — Fourier: Todo es Suma de Senos
- Síntesis aditiva, serie armónica
- SynthDef, Mix, Array
- **Experimento**: construir onda cuadrada desde armónicos impares

### Semana 3 — Ritmo Como Fracción
- Pbind, Pseq, Prand, TempoClock
- Poliritmos como relaciones numéricas (3:4, 5:7)
- **Experimento**: poliritmo basado en números primos

### Semana 4 — Caos y Probabilidad
- WhiteNoise, PinkNoise, BrownNoise, LFNoise
- Diferencia entre 1/f y 1/f² espectral
- **Experimento**: composición probabilística, cadenas de Markov simples

---

## Mes 2 — Conectando Los Mundos

*Objetivo: Python como cerebro. TouchDesigner como retina. OSC como sistema nervioso.*

### Semana 5 — Python Como Motor Matemático
- python-osc, numpy
- Separación cálculo/síntesis
- **Experimento**: Fibonacci → frecuencias → SuperCollider

### Semana 6 — OSC: El Sistema Nervioso
- Comunicación bidireccional Python ↔ SuperCollider
- Arquitectura de red local para tiempo real
- **Experimento**: Python conduce múltiples SynthDefs en vivo

### Semana 7 — TouchDesigner: La Retina Visual
- Operadores TOP / CHOP / SOP / DAT
- El paradigma de flujo de nodos
- **Experimento**: figuras de Lissajous interactivas

### Semana 8 — El Primer Sistema Integrado
- Python → OSC → SuperCollider + TouchDesigner simultáneo
- Mapa logístico como fuente compartida
- **Experimento**: el mismo dato genera audio y visual

---

## Mes 3 — Sistemas Complejos y Arte

*Objetivo: Fractales, atractores, autómatas. Construir la biblioteca de experimentos.*

### Semana 9 — Fractales: Geometría del Infinito
- Algoritmo de escape, conjunto de Mandelbrot y Julia
- Números complejos, autosimilaridad, dimensión fractal
- **Experimento**: shader GLSL interactivo de fractal

### Semana 10 — Sonificación de Fractales
- Mapeo creativo: tiempo de escape → frecuencia / amplitud / timbre
- Recorrido del espacio fractal como partitura
- **Experimento**: escuchar y ver el mismo fractal simultáneamente

### Semana 11 — Atractores Caóticos
- Sistema de Lorenz, método de Runge-Kutta
- Caos determinista, sensibilidad a condiciones iniciales
- **Experimento**: el atractor de Lorenz como instrumento musical

### Semana 12 — Síntesis: Primera Obra
- Integración completa del stack
- Documentación de la pieza
- **Resultado**: primera entrada formal en la biblioteca de experimentos

---

## Temas Pendientes (Mes 4+)

- Autómatas celulares (Rule 30, Game of Life)
- Ecuaciones de reacción-difusión (Turing patterns)
- Simulaciones de partículas y campos de flujo
- Síntesis FM y síntesis granular
- Redes neuronales como generadores
- Justa entonación extendida (Harry Partch, límite-11)
