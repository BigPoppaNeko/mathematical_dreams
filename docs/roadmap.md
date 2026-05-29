# Roadmap — 12 Meses

El objetivo no es completar una lista. Es construir un Atlas de Fenómenos
Matemáticos Audiovisuales donde cada entrada sea una pieza completa en sí misma.

---

## Fase I — Fundación del Motor (Meses 1–2)
*Objetivo: que el Dream Engine funcione con tres fenómenos.*

### Mes 1 — El Motor Arranca

**Semana 1–2: Primer ciclo completo**
- Cargar `LogisticMap` en el Dream Engine
- `dream_receiver.scd` escuchando `/md/logistic/trigger`
- Ver los primeros valores en SC post window mientras Python corre
- Experimento `002_logistic_integrated/`: mapa logístico audible desde Python

**Semana 3–4: Lissajous — la primera imagen**
- Implementar `LissajousCurve` con el Engine
- Primera sesión en TouchDesigner: CHOP `OSC In` → geo en 2D
- Experimentar con freq_a/freq_b (5/4=tercera, 3/2=quinta, 7/4=séptima)
- Resultado: el sonido y la figura son la misma relación de frecuencias

### Mes 2 — Lorenz: El Primer Sistema Complejo

**Semana 5–6: Atractor de Lorenz integrado**
- FM continua en SC (el `\md_lorenz_fm` SynthDef)
- Trail de partículas en TD (tres valores xyz → geometría 3D)
- Ajustar sigma, rho, beta: explorar otros atractores (Rössler, Chen)

**Semana 7–8: Refinamiento y primera "obra"**
- Explorar condiciones iniciales: el efecto mariposa en audio+visual simultáneo
- Documentar el experimento `003_lorenz/` con notas de observación
- Crear un preset de parámetros que suene y se vea bien

---

## Fase II — Fenómenos Complejos (Meses 3–5)
*Objetivo: cinco fenómenos funcionando, cada uno con carácter propio.*

### Mes 3 — Fractales: Mandelbrot y Julia

**Mandelbrot como mapa de escala de grises → síntesis de granos**
- Tiempo de escape [0,1] → amplitud del grano
- Recorrido de la frontera del conjunto como melodía
- Zoom progresivo como modulación tímbrica
- GLSL shader en TD: el mismo algoritmo que genera el audio

**Julia Set paramétrico**
- El parámetro c varía en el tiempo → la figura transiciona
- c = e^(iθ) con θ creciendo: animación continua del conjunto
- Audio: θ → frecuencia, conectando rotación y tono

### Mes 4 — Autómatas Celulares

**Game of Life → síntesis de eventos**
- Cada célula que nace = evento sonoro en posición (x,y) del grid
- Densidad de población → amplitud global
- Patrones conocidos (Glider, R-pentomino) como "temas" musicales
- TD: grid visualizado con color por edad de la célula

**Rule 30 (Wolfram) como generador de escala**
- La regla unidimensional genera el desarrollo horizontal
- Fila actual → escala musical de 8 notas
- Observar la diferencia entre reglas periódicas (Rule 4) y caóticas (Rule 30)

### Mes 5 — Series Armónicas y Polirritmos

**Serie armónica como síntesis progresiva**
- Construir onda cuadrada en tiempo real añadiendo armónicos impares
- Escuchar la convergencia: Fourier hecho audible
- TD: espectro visual que crece con cada armónico

**Polirritmos por teoría de números**
- n pulsos sobre m pulsos: patrones de Euclidean rhythms
- Bjorklund algorithm: distribución maximalmente uniforme
- Visualización: círculo con n y m puntos que se alinean periódicamente
- Audio: cada coincidencia es un acento

---

## Fase III — Reacción-Difusión y Física (Meses 6–8)
*Objetivo: sistemas de ecuaciones en derivadas parciales.*

### Mes 6–7 — Reacción-Difusión (Turing Patterns)

- Ecuaciones de Gray-Scott: du/dt = Du·∇²u - uv² + F(1-u)
- El comportamiento depende críticamente de F y k: explorar el espacio de parámetros
- Audio: la concentración en un punto → frecuencia; la difusión → reverb
- GLSL en TD: simulación GPU del campo completo en tiempo real
- Resultado: patrones de manchas de leopardo que suenan

### Mes 8 — Péndulos y Gravedad

- Péndulo doble: caos en mecánica clásica
- N-body gravitational: órbitas como polirritmos
- Audio: período de oscilación → tempo, ángulo → timbre
- Resultado: la mecánica celeste como composición musical

---

## Fase IV — Composición y Performance (Meses 9–12)
*Objetivo: herramientas para componer con los fenómenos.*

### Mes 9–10 — Composición de Fenómenos

**Fenómenos en paralelo**
- Lorenz + Game of Life simultáneos, independientes
- Protocolo: `/md/lorenz/*` y `/md/gameoflife/*` coexisten sin conflicto
- Mezcla en SC con buses separados por fenómeno

**Fenómenos encadenados**
- La salida de un fenómeno modifica los parámetros del otro
- Ejemplo: la x de Lorenz → el parámetro r del Mapa Logístico
- Esto crea jerarquías de caos

### Mes 11 — Instrumentos para Performance en Vivo

- Controlador: MIDI o sensor → modifica params del fenómeno activo
- Modos de exploración: sweep de un parámetro mientras otros son fijos
- Presets guardables: la condición inicial completa de un fenómeno
- Transición entre fenómenos con fade-in/fade-out de los OSC streams

### Mes 12 — Primera Obra Formal

**"Atlas" — presentación de los fenómenos**
- Cada fenómeno como un movimiento de una pieza mayor
- Unidad narrativa: de la simplicidad (logístico) a la complejidad (reacción-difusión)
- Documentación completa de cada experimento
- Posible performance en vivo o instalación

---

## Criterio de Decisión para Nuevos Fenómenos

Un fenómeno vale la pena si:
1. La proyección visual y la auditiva se _sorprenden mutuamente_ (revela algo que no esperabas)
2. Tiene al menos un parámetro que produce comportamiento cualitativamente diferente
3. El código del fenómeno puede explicarse matemáticamente en < 5 líneas

---

## Temas fuera del roadmap (Mes 13+)

- Redes neuronales como generadores (ONNX Runtime en Python)
- Síntesis granular con granos generados por fractales
- Justa entonación extendida hasta límite-11 (Harry Partch)
- Integración con cámara: visión computacional como sensor matemático
- Síntesis de síntesis: un fenómeno que genera SynthDefs en tiempo real
