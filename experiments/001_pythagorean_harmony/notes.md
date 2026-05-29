# 001 — Armonía Pitagórica

**Herramientas**: SuperCollider  
**Concepto central**: Justa Entonación, series armónicas, consonancia como matemática

---

## La Idea

Las razones entre frecuencias que suenan consonantes son razones de números enteros pequeños. Esto no es una convención cultural — es una consecuencia de la física de la resonancia.

```
Octava:     2:1
Quinta:     3:2
Cuarta:     4:3
Tercera M:  5:4
Tercera m:  6:5
```

Este experimento construye la escala de Justa Entonación desde estas razones y la compara con el temperamento igual moderno.

---

## Cómo Ejecutar

1. Arrancar SuperCollider
2. Abrir `supercollider/main.scd`
3. Ejecutar todo el archivo (`Ctrl+Shift+Enter`)
4. Seguir los bloques en orden

---

## Tres Modos

**Modo A — Escala ascendente**  
Escuchar la estructura de la escala. Notar la "estabilidad" del Sol (3/2) vs la "tensión" del Si (15/8).

**Modo B — Acordes**  
La tríada mayor suena más limpia que en temperamento igual. Los armónicos se alinean porque las frecuencias son proporcionales.

**Modo C — Comparación de terceras**  
`5/4` (386.31 Hz) vs `81/64` (386.71 Hz) vs temperamento igual `2^(4/12)` (392.00 Hz).  
Solo 0.4 Hz de diferencia entre las dos primeras pero el oído lo detecta.

---

## Observaciones

*(Anotar aquí lo que escuchas al ejecutar el experimento)*

- 
- 
- 

---

## Preguntas que surgen

- ¿La consonancia es una propiedad de los números o de la percepción?
- ¿Qué pasa si usas un límite de primos más alto (7, 11)?
- ¿Se puede construir una escala basada en la serie de Fibonacci?

---

## Conexiones

- **Física**: Los armónicos alineados crean mínima interferencia destructiva.
- **Historia**: El temperamento igual fue adoptado en Europa en el siglo XVII para permitir modulación entre tonalidades. Es un compromiso.
- **Música microtonal**: Harry Partch construyó sus propios instrumentos para tocar en límite-11 (usa los primos 2, 3, 5, 7, 11).
- **Siguiente experimento**: Generar la escala desde Python con `fractions.Fraction` y enviarla por OSC.
