// ===================================================
// MATHEMATICAL DREAMS — Experimento 001
// "Armonía Pitagórica"
//
// Las razones entre frecuencias que suenan consonantes
// son razones de números enteros pequeños.
// La consonancia no es estética — es resonancia.
// ===================================================

s.boot;

// ─── INSTRUMENTO ────────────────────────────────────

(
SynthDef(\tono_puro, {
    arg freq = 440, amp = 0.3, atk = 0.01, rel = 1.5, pan = 0;
    var sig, env;

    env = EnvGen.kr(
        Env.perc(atk, rel, amp, -4),
        doneAction: 2
    );

    // Dos parciales con micro-desafinación: el sonido gana
    // movimiento sin perder su carácter sinusoidal
    sig = SinOsc.ar(freq, 0, 0.7)
        + SinOsc.ar(freq * 1.002, 0, 0.3);

    sig = Pan2.ar(sig * env, pan);
    Out.ar(0, sig);
}).add;
)

// ─── LA ESCALA ──────────────────────────────────────
//
// Justa Entonación en Do — las razones son fracciones exactas
// de números enteros pequeños. Esta es la escala tal como
// la describió Ptolomeo en el siglo II.

(
~fundamental = 220;   // La 3 — punto de referencia

~razones = [
    1/1,   // Do  — la fundamental
    9/8,   // Re  — razón 9:8
    5/4,   // Mi  — razón 5:4 (tercera mayor "pura")
    4/3,   // Fa  — razón 4:3
    3/2,   // Sol — razón 3:2 (quinta perfecta)
    5/3,   // La  — razón 5:3
    15/8,  // Si  — razón 15:8
    2/1    // Do  — octava exacta (2:1)
];

~frecuencias = ~razones.collect({ |r| ~fundamental * r });

// Imprimir las frecuencias para ver los números
"".postln;
"Escala de Justa Entonación — La 3 (220 Hz)".postln;
"───────────────────────────────────────────".postln;
["Do", "Re", "Mi", "Fa", "Sol", "La", "Si", "Do"].do({ |nombre, i|
    var razones_str = ["1:1", "9:8", "5:4", "4:3", "3:2", "5:3", "15:8", "2:1"];
    (nombre.padRight(5) ++ razones_str[i].padRight(7)
        ++ (~frecuencias[i].round(0.01)).asString ++ " Hz").postln;
});
)

// ─── MODO A: Escala ascendente ──────────────────────
// Escuchar la estructura. Notar la estabilidad del Sol (3:2)
// y la tensión del Si (15:8).

(
Pbind(
    \instrument, \tono_puro,
    \freq,       Pseq(~frecuencias, 1),
    \dur,        0.55,
    \amp,        0.25,
    \rel,        0.9
).play;
)

// ─── MODO B: Acorde mayor ───────────────────────────
// Tónica + Tercera mayor (5:4) + Quinta (3:2)
// Los armónicos se alinean → mínima interferencia → consonancia

(
var tiempos = [0, 0.08, 0.16];   // arpeggio leve

[0, 2, 4].do({ |idx, i|
    SystemClock.sched(tiempos[i], {
        Synth(\tono_puro, [
            \freq, ~frecuencias[idx],
            \amp,  0.2,
            \rel,  3.0
        ]);
    });
});
)

// ─── MODO C: Comparación de terceras ───────────────
// La diferencia entre estas tres alturas es menor a 6 Hz,
// pero el carácter es distinto.
// Escuchar primero C1, luego C2, luego C3.

// C1: Tercera de Justa Entonación — 5:4
(
Synth(\tono_puro, [\freq, ~fundamental * (5/4), \amp, 0.25, \rel, 3]);
Synth(\tono_puro, [\freq, ~fundamental, \amp, 0.25, \rel, 3]);
)

// C2: Tercera pitagórica — 81:64 (construida apilando quintas 3:2)
(
Synth(\tono_puro, [\freq, ~fundamental * (81/64), \amp, 0.25, \rel, 3]);
Synth(\tono_puro, [\freq, ~fundamental, \amp, 0.25, \rel, 3]);
)

// C3: Tercera de temperamento igual — 2^(4/12)
(
Synth(\tono_puro, [\freq, ~fundamental * (2 ** (4/12)), \amp, 0.25, \rel, 3]);
Synth(\tono_puro, [\freq, ~fundamental, \amp, 0.25, \rel, 3]);
)

// Comparación numérica:
(
[
    ["Justa (5:4)",        ~fundamental * (5/4)],
    ["Pitagórica (81:64)", ~fundamental * (81/64)],
    ["Temperamento igual", ~fundamental * (2 ** (4/12))]
].do({ |par|
    (par[0].padRight(25) ++ par[1].round(0.01).asString ++ " Hz").postln;
});
)

// ─── EXPLORACIÓN LIBRE ──────────────────────────────
// Modificar ~razones para explorar otras escalas.
// Pistas:
//   7/4   → séptima natural (no existe en temperamento igual)
//   11/8  → undécimo armónico (cuarta aumentada "de la naturaleza")
//   13/8  → decimotercer armónico
//
// Reemplazar cualquier razón de ~razones y volver a ejecutar Modo A.
