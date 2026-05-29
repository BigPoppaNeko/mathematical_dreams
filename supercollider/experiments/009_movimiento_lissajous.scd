// ═══════════════════════════════════════════════════════════════════
// Mathematical Dreams — Experimento 009
// MOVIMIENTO ESPACIAL: "Las Figuras de Lissajous"
// ═══════════════════════════════════════════════════════════════════
//
// Jules Antoine Lissajous (1857): figuras trazadas por movimiento
// compuesto de dos oscilaciones perpendiculares.
//
//   x(t) = A · sin(a·t + δ)
//   y(t) = B · sin(b·t)
//
// La razón a:b determina la forma:
//   1:1  → elipse (o línea con δ=0)
//   1:2  → parábola (figura en 8)
//   2:3  → figura de trío, tres lóbulos
//   3:4  → cuatro lóbulos
//   n:m  → lóbulos: a en vertical, b en horizontal
//
// APLICACIÓN SONORA:
//   x(t) → panning izquierda/derecha
//   y(t) → amplitud (intensidad)
//   a/b  → razón de frecuencias de dos LFOs
//
// Cuando a:b es racional → la figura se cierra (patrón periódico)
// Cuando a:b es irracional → la figura nunca se cierra (cuasiperiódico)
//
// QUÉ ESCUCHAR:
//   Razón 1:1  → movimiento de balanceo suave (elipse estéreo)
//   Razón 1:2  → el sonido "hace figuras en 8"
//   Razón 3:5  → patrón complejo, ciclo de 15 pasos
//   Razón 1:φ  → nunca se repite exactamente
//
// MATEMÁTICA:
//   Teorema: la figura de Lissajous es cerrada ↔ a/b ∈ ℚ
//   Número de veces que toca el borde vertical: b
//   Número de veces que toca el borde horizontal: a
// ═══════════════════════════════════════════════════════════════════

// ── VERSIÓN BÁSICA — Una fuente sonora en órbita de Lissajous ─────
(
s.waitForBoot({

    // PARÁMETROS — la razón a:b define la forma de la órbita
    var freqA   = 0.33;   // Hz del LFO horizontal (prueba: 0.1, 0.5, 1.0)
    var freqB   = 0.66;   // Hz del LFO vertical  (razón 1:2)
    var phase   = 0.25;   // desfase δ (0.0=línea, 0.25=elipse, 0.5=figura8)
    var carrier = 330;    // frecuencia de la portadora (Hz)

    // Razones sugeridas:
    //   freqA=0.2 freqB=0.2  → 1:1 círculo/elipse
    //   freqA=0.2 freqB=0.4  → 1:2 figura 8
    //   freqA=0.3 freqB=0.5  → 3:5 patrón complejo
    //   freqA=0.2 freqB=0.324 → 1:φ nunca se cierra

    SynthDef(\lissajous_source, {
        arg carrier = 330, freqA = 0.33, freqB = 0.66,
            phase = 0.25, amp = 0.4;
        var x, y, sig, modFreq;

        // LFOs de Lissajous
        x = SinOsc.kr(freqA, phase * 2pi);     // posición horizontal → pan
        y = SinOsc.kr(freqB, 0);               // posición vertical → amplitude env

        // Modulación FM suave: la frecuencia del carrier varía levemente
        // con la posición y → sonido más rico
        modFreq = carrier * (1 + (y * 0.02));

        sig = SinOsc.ar(modFreq)
            + (SinOsc.ar(modFreq * 2) * 0.2)
            + (SinOsc.ar(modFreq * 3) * 0.08);

        // y controla amplitude (cuando está "al frente" suena más fuerte)
        sig = sig * amp * y.abs.max(0.1);

        // x controla panning
        sig = Pan2.ar(sig, x * 0.9);
        Out.ar(0, sig);
    }).add;

    s.sync;

    ~liss = Synth(\lissajous_source, [
        \carrier, carrier,
        \freqA,   freqA,
        \freqB,   freqB,
        \phase,   phase,
        \amp,     0.4
    ]);

    ("Lissajous activo. Razón: " ++ (freqA/freqB).round(0.001)).postln;
    "Modifica ~liss.set(\\freqA, 0.2) para cambiar la órbita".postln;
    "~liss.free  para detener".postln;
});
)

// Para modificar en vivo (mientras suena):
// ~liss.set(\freqA, 0.2, \freqB, 0.2)    → círculo
// ~liss.set(\freqA, 0.2, \freqB, 0.4)    → figura 8
// ~liss.set(\freqA, 0.3, \freqB, 0.5)    → 3:5
// ~liss.set(\freqA, 0.2, \freqB, 0.324)  → irracional
// ~liss.set(\phase, 0.0)                  → línea diagonal
// ~liss.set(\phase, 0.5)                  → figura 8 orientada
// ~liss.free                              → detener

// ── VERSIÓN EXTENDIDA — Constelación de Lissajous ─────────────────
// Múltiples fuentes sonoras, cada una con una razón de Lissajous distinta.
// Crean un campo sonoro espacial con movimientos orbitales entrelazados.
(
s.waitForBoot({

    // Definir las razones de Lissajous para cada fuente
    // [freqA, freqB, phase, carrier_Hz, amp]
    var orbitas = [
        [0.1,  0.1,  0.25,  220,  0.25],   // 1:1  → elipse, grave
        [0.1,  0.2,  0.5,   330,  0.22],   // 1:2  → figura 8
        [0.15, 0.25, 0.33,  440,  0.18],   // 3:5  → patrón complejo
        [0.2,  0.5,  0.1,   550,  0.15],   // 2:5  → 5 lóbulos
        [0.1,  0.324,0.5,   660,  0.12],   // 1:φ  → cuasi-periódica
    ];

    SynthDef(\liss_orbit, {
        arg carrier = 440, freqA = 0.2, freqB = 0.4, phase = 0.25, amp = 0.2;
        var x, y, sig;
        x   = SinOsc.kr(freqA, phase * 2pi);
        y   = SinOsc.kr(freqB, 0);
        sig = SinOsc.ar(carrier * (1 + (y * 0.015)))
            + (SinOsc.ar(carrier * 2) * 0.18);
        sig = sig * amp * (y.abs + 0.15).clip(0, 1);
        sig = Pan2.ar(sig, x * 0.88);
        Out.ar(0, sig);
    }).add;

    s.sync;

    "Constelación de Lissajous:".postln;
    orbitas.do({ |o, i|
        var labels = ["1:1", "1:2", "3:5", "2:5", "1:φ"];
        Synth(\liss_orbit, [
            \carrier, o[3],
            \freqA,   o[0],
            \freqB,   o[1],
            \phase,   o[2],
            \amp,     o[4]
        ]);
        ("  " ++ labels[i] ++ " → " ++ o[3] ++ " Hz").postln;
    });
});
)

// ── MODIFICACIONES ────────────────────────────────────────────────
// 1. phase = 0.0 → movimiento lineal (no circular)
// 2. freqB / freqA = 1.414 → √2, irracional, nunca se cierra
// 3. carrier = 110 → grave, sientes el movimiento en el cuerpo
// 4. Agrega más fuentes en la versión extendida
// 5. Modifica el FM: cambia 0.02 por 0.1 → vibrato intenso
