// ═══════════════════════════════════════════════════════════════════
// Mathematical Dreams — Experimento 003
// RESONANCIA: "El Nacimiento de una Galaxia Sonora"
// ═══════════════════════════════════════════════════════════════════
//
// 16 osciladores nacen en unísono (55 Hz) y migran lentamente
// a sus posiciones en la serie armónica: 55, 110, 165, 220... Hz.
//
// FENÓMENO CLAVE — Batidos (beating):
//   Dos frecuencias f₁ y f₂ cercanas producen pulsaciones a f₂-f₁ Hz.
//   Durante la migración: batidos caóticos = textura viva e impredecible.
//   Al llegar a razones enteras: resonancia → timbre coherente emerge.
//
// QUÉ ESCUCHAR:
//   0–14 s  → pulsos irregulares, los parciales se dispersan
//   14–24 s → la textura "cristaliza", el timbre toma forma
//   24–30 s → La₁ completo con 16 armónicos naturales
//
// MATEMÁTICA:
//   Serie armónica:    f_n = n · f₀,   n = 1, 2, 3, 4...
//   Batido:            Δf  = |f_a − f_b|
//   Amplitud natural:  a_n = 1 / n^α
// ═══════════════════════════════════════════════════════════════════

// ── VERSIÓN BÁSICA ────────────────────────────────────────────────
(
s.waitForBoot({

    // PARÁMETROS — modifica y re-ejecuta para explorar
    var fundamental = 55;    // Hz  (prueba: 110, 82.41, 65.41)
    var numPartials = 16;    // armónicos (prueba: 4, 8, 32)
    var spreadTime  = 14;    // segundos de dispersión (prueba: 5, 30)
    var holdTime    = 10;
    var releaseTime = 6;
    var ampRolloff  = 1.3;   // 0.5=brillante  1.0=natural  2.5=oscuro

    SynthDef(\galaxy_partial, {
        arg startFreq = 55, endFreq = 110,
            amp = 0.1, pan = 0,
            spreadTime = 14, holdTime = 10, releaseTime = 6;
        var sig, env, freq;

        env = EnvGen.kr(
            Env([0, 1, 1, 0], [1.5, holdTime, releaseTime]),
            doneAction: 2
        );

        // XLine: glide exponencial — correcto perceptualmente para pitch
        freq = XLine.kr(startFreq, endFreq, spreadTime + 1);

        // Micro-coro de 3 parciales: añade calidez sin perder carácter sinusoidal
        sig = SinOsc.ar(freq)           * 0.60
            + SinOsc.ar(freq * 1.0031)  * 0.27
            + SinOsc.ar(freq * 0.9971)  * 0.13;

        sig = Pan2.ar(sig * env * amp, pan);
        Out.ar(0, sig);
    }).add;

    s.sync;

    "═══════════════════════════════════════".postln;
    "  Galaxia iniciada — escucha los batidos".postln;
    ("  Fundamental: " ++ fundamental ++ " Hz  |  " ++ numPartials ++ " armónicos").postln;
    "═══════════════════════════════════════".postln;

    numPartials.do({ |i|
        var n          = i + 1;
        var targetFreq = fundamental * n;
        var amp        = (1.0 / n.pow(ampRolloff)) * 0.12;
        var pan        = sin(i / numPartials * 2pi) * 0.88;   // espiral estéreo
        var lag        = i * 0.45;   // los graves emergen primero

        SystemClock.sched(lag, {
            Synth(\galaxy_partial, [
                \startFreq,   fundamental * (1 + (i * 0.0015)), // micro-desvíos iniciales
                \endFreq,     targetFreq,
                \amp,         amp,
                \pan,         pan,
                \spreadTime,  spreadTime,
                \holdTime,    holdTime,
                \releaseTime, releaseTime
            ]);
            nil
        });
    });
});
)

// ── VERSIÓN EXTENDIDA — Batidos audibles como ritmo ───────────────
// Solo 4 osciladores, dispersión muy lenta.
// Puedes escuchar cada batido claramente como un pulso rítmico.
// Los batidos aceleran a medida que los parciales se alejan.
(
s.waitForBoot({
    var fundamental = 55;
    var totalTime   = 40;

    SynthDef(\galaxy_slow, {
        arg startFreq = 55, endFreq = 110, amp = 0.22, pan = 0, dur = 40;
        var sig, env, freq;
        env  = EnvGen.kr(Env([0, 1, 1, 0], [2, dur - 4, 2]), doneAction: 2);
        freq = XLine.kr(startFreq, endFreq, dur);
        sig  = SinOsc.ar(freq);
        sig  = Pan2.ar(sig * env * amp, pan);
        Out.ar(0, sig);
    }).add;

    s.sync;

    "Versión lenta: escucha los batidos acelerarse.".postln;

    4.do({ |i|
        var n = i + 1;
        Synth(\galaxy_slow, [
            \startFreq, fundamental * (1 + (i * 0.003)),
            \endFreq,   fundamental * n,
            \amp,       0.22 / (n * 0.8),
            \pan,       [-0.8, -0.27, 0.27, 0.8][i],
            \dur,       totalTime + (i * 4)
        ]);
    });
});
)

// ── MODIFICACIONES ────────────────────────────────────────────────
// 1. fundamental = 110  → Una octava más arriba
// 2. numPartials = 4    → Escuchas los batidos individualmente
// 3. spreadTime  = 4    → Explosión rápida
// 4. ampRolloff  = 0.5  → Timbre muy brillante (muchos agudos)
// 5. ampRolloff  = 2.5  → Timbre muy oscuro (solo graves)
// 6. Cambia el micro-coro: reemplaza 1.0031 por 1.01 → vibrato más notorio
