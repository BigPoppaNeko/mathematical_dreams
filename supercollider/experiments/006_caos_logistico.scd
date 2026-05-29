// ═══════════════════════════════════════════════════════════════════
// Mathematical Dreams — Experimento 006
// CAOS: "El Mapa Logístico"
// ═══════════════════════════════════════════════════════════════════
//
// La ecuación más simple que produce caos:
//
//   x_{n+1} = r · x_n · (1 − x_n)
//
// x ∈ [0,1]  →  frecuencia
// r ∈ [0,4]  →  parámetro de control (el "calor" del sistema)
//
// La historia del parámetro r:
//   r < 1    → x converge a 0  (extinción)
//   1 < r < 3 → punto fijo estable (una nota constante)
//   r ≈ 3.0  → bifurcación: dos puntos (dos notas alternando)
//   r ≈ 3.44 → bifurcación: cuatro puntos
//   r ≈ 3.54 → ocho puntos... 16... 32... (duplicación de periodo)
//   r > 3.57 → caos: nunca se repite, pero tampoco escapa de [0,1]
//   r = 4.0  → caos máximo
//
// QUÉ ESCUCHAR:
//   Escucha el experimento con r creciendo: la nota estable →
//   empieza a oscilar → oscila más rápido → se vuelve impredecible.
//   El momento de la primera bifurcación (r≈3) es audible.
//
// MATEMÁTICA:
//   Razón de Feigenbaum: δ ≈ 4.669...
//   Cada bifurcación ocurre δ veces más rápido que la anterior.
//   Este número aparece en TODOS los sistemas caóticos.
// ═══════════════════════════════════════════════════════════════════

// ── VERSIÓN BÁSICA — Barrer r de 2.5 a 4.0 ───────────────────────
(
s.waitForBoot({

    // PARÁMETROS
    var rStart   = 2.5;   // r inicial (prueba: 1.0, 3.0)
    var rEnd     = 4.0;   // r final   (prueba: 3.6, 3.9)
    var duration = 30;    // segundos de barrido
    var noteDur  = 0.08;  // duración de cada nota (prueba: 0.04, 0.15)
    var loFreq   = 150;   // frecuencia mínima Hz
    var hiFreq   = 2200;  // frecuencia máxima Hz

    SynthDef(\logistic_note, {
        arg freq = 440, amp = 0.3;
        var sig, env;
        env = EnvGen.kr(Env.perc(0.003, 0.06, amp, -5), doneAction: 2);
        sig = SinOsc.ar(freq) + (SinOsc.ar(freq * 2) * 0.2);
        sig = sig * env ! 2;
        Out.ar(0, sig);
    }).add;

    s.sync;

    Routine({
        var x = 0.5;  // condición inicial
        var r = rStart;
        var steps = (duration / noteDur).asInteger;

        "Mapa Logístico iniciado. Escucha la bifurcación en r ≈ 3.0".postln;

        steps.do({ |i|
            // Barrido lineal de r
            r = rStart + ((rEnd - rStart) * (i / steps));

            // Iterar la ecuación logística
            x = r * x * (1 - x);

            // Saltar las primeras iteraciones para alcanzar el atractor
            if(i % 3 == 0) {
                var freq = x.linexp(0, 1, loFreq, hiFreq);
                Synth(\logistic_note, [\freq, freq, \amp, 0.25]);
                ("r=" ++ r.round(0.001) ++ "  x=" ++ x.round(0.001)).postln;
            };

            noteDur.wait;
        });
    }).play;
});
)

// ── VERSIÓN EXTENDIDA — Efecto Mariposa ──────────────────────────
// Dos trayectorias con condiciones iniciales casi idénticas.
// Al principio suenan igual. En el régimen caótico, divergen.
// Esta es la demostración auditiva del "efecto mariposa".
(
s.waitForBoot({

    var r        = 3.8;   // en régimen caótico
    var noteDur  = 0.07;
    var duration = 25;
    var loFreq   = 200;
    var hiFreq   = 1800;

    // r = 3.5 para escuchar ciclo de 4  |  r = 3.8 para caos
    // r = 3.2 para ciclo de 2 (dos notas alternando)

    SynthDef(\butterfly_a, {
        arg freq = 440, amp = 0.25;
        var sig, env;
        env = EnvGen.kr(Env.perc(0.002, 0.065, amp, -5), doneAction: 2);
        sig = SinOsc.ar(freq) * env;
        sig = Pan2.ar(sig, -0.75);
        Out.ar(0, sig);
    }).add;

    SynthDef(\butterfly_b, {
        arg freq = 440, amp = 0.25;
        var sig, env;
        env = EnvGen.kr(Env.perc(0.002, 0.065, amp, -5), doneAction: 2);
        sig = SinOsc.ar(freq) * env;
        sig = Pan2.ar(sig, 0.75);
        Out.ar(0, sig);
    }).add;

    s.sync;

    Routine({
        // Dos condiciones iniciales separadas por 0.000001
        var xa = 0.500000;
        var xb = 0.500001;
        var steps = (duration / noteDur).asInteger;

        "Efecto Mariposa:".postln;
        "  Izquierda: x₀ = 0.500000".postln;
        "  Derecha:   x₀ = 0.500001".postln;
        ("  r = " ++ r ++ " (régimen caótico)").postln;
        "Escucha cuándo divergen...".postln;

        steps.do({ |i|
            xa = r * xa * (1 - xa);
            xb = r * xb * (1 - xb);

            Synth(\butterfly_a, [\freq, xa.linexp(0.01, 0.99, loFreq, hiFreq)]);
            Synth(\butterfly_b, [\freq, xb.linexp(0.01, 0.99, loFreq, hiFreq)]);

            // Imprime la diferencia — observa cuándo crece
            if(i % 20 == 0) {
                ("paso " ++ i ++ "  |  diferencia: " ++ (xa - xb).abs.round(0.000001)).postln;
            };

            noteDur.wait;
        });
    }).play;
});
)

// ── VERSIÓN EXTENDIDA 2 — El diagrama de bifurcaciones como música ─
// Recorre el diagrama de bifurcaciones de izquierda a derecha.
// Cada columna del diagrama es un acorde en el tiempo.
(
s.waitForBoot({

    var rValues  = Array.series(200, 2.4, (4.0 - 2.4) / 200);
    var warmup   = 500;   // iteraciones para alcanzar el atractor
    var display  = 6;     // cuántos puntos del atractor mostrar por r

    SynthDef(\bif_note, {
        arg freq = 440, amp = 0.15, pan = 0;
        var sig, env;
        env = EnvGen.kr(Env.perc(0.005, 0.3, amp, -4), doneAction: 2);
        sig = SinOsc.ar(freq) * env;
        sig = Pan2.ar(sig, pan);
        Out.ar(0, sig);
    }).add;

    s.sync;

    Routine({
        rValues.do({ |r|
            var x = 0.5;

            // Warmup: descartar transiente
            warmup.do({ x = r * x * (1 - x) });

            // Sonificar el atractor
            display.do({
                x = r * x * (1 - x);
                Synth(\bif_note, [
                    \freq, x.linexp(0.01, 0.99, 150, 2000),
                    \amp,  0.12,
                    \pan,  r.linlin(2.4, 4.0, -0.8, 0.8)
                ]);
            });

            0.08.wait;
        });
    }).play;
});
)

// ── MODIFICACIONES ────────────────────────────────────────────────
// 1. r = 3.0 → primera bifurcación: dos notas alternando
// 2. r = 3.2 → ciclo de 2
// 3. r = 3.5 → ciclo de 4 (cuatro notas en loop)
// 4. r = 3.55 → ciclo de 8
// 5. r = 3.9 → caos total
// 6. noteDur = 0.03 → ráfaga rápida, es difícil seguir el patrón
// 7. Cambia xb a 0.5001 → la divergencia ocurre más rápido
