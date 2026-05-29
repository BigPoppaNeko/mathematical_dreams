// ═══════════════════════════════════════════════════════════════════
// Mathematical Dreams — Experimento 008
// ARMONÍA MATEMÁTICA: "La Espiral de Fibonacci"
// ═══════════════════════════════════════════════════════════════════
//
// La sucesión de Fibonacci: 1, 1, 2, 3, 5, 8, 13, 21, 34, 55, 89...
// Cada número es la suma de los dos anteriores: F(n) = F(n-1) + F(n-2)
//
// Las razones entre números consecutivos convergen a φ (phi):
//   2/1 = 2.0
//   3/2 = 1.5
//   5/3 = 1.667
//   8/5 = 1.6
//  13/8 = 1.625
//  21/13 = 1.615
//  ...→ φ = (1 + √5) / 2 ≈ 1.6180339887...
//
// φ es el número más "irracional": la peor aproximación por fracciones.
// Por eso la espiral de girasol usa el ángulo áureo (137.5°):
// ningún pétalo queda justo detrás de otro.
//
// QUÉ ESCUCHAR:
//   Acorde de Fibonacci: las razones 1:2:3:5:8... como frecuencias
//   Los intervalos no son los de ninguna escala temperada.
//   Entre 8 y 13: 13/8 = 1.625 ≠ ningún intervalo temperado
//   Suena "natural" pero ligeramente "otro".
//
// MATEMÁTICA:
//   φ² = φ + 1  (propiedad única del número áureo)
//   φ  = 1 + 1/φ  (fracción continua infinita [1;1,1,1,1,...])
//   F(n) = (φⁿ − ψⁿ) / √5  (fórmula de Binet)
// ═══════════════════════════════════════════════════════════════════

// Sucesión de Fibonacci
~fibonacci = { |n|
    var seq = [1, 1];
    (n - 2).do({ seq = seq.add(seq[seq.size-1] + seq[seq.size-2]) });
    seq
};

~fib = ~fibonacci.(16);
"Fibonacci: ".post; ~fib.postln;
"Razones (→ φ): ".post; ~fib[1..].collect({ |f, i| (f / ~fib[i]).round(0.001) }).postln;

// ── VERSIÓN BÁSICA — La escala de Fibonacci ───────────────────────
(
s.waitForBoot({

    // PARÁMETROS
    var fundamental = 55;    // Hz — base de la escala (prueba: 110, 82)
    var numFib      = 8;     // cuántos armónicos de Fibonacci (máx 16)
    var noteDur     = 0.65;  // duración de cada nota
    var mode        = 0;     // 0=melodía, 1=arpegio, 2=acorde

    SynthDef(\fib_note, {
        arg freq = 440, amp = 0.2, decay = 0.6, pan = 0;
        var sig, env;
        env = EnvGen.kr(Env.perc(0.008, decay, amp, -3), doneAction: 2);
        sig = SinOsc.ar(freq)
            + (SinOsc.ar(freq * 2)   * 0.20)
            + (SinOsc.ar(freq / 2)   * 0.15)   // sub-armónico
            + (SinOsc.ar(freq * 1.5) * 0.10);  // quinta natural
        sig = Pan2.ar(sig * env, pan);
        Out.ar(0, sig);
    }).add;

    s.sync;

    "La Espiral de Fibonacci — Escala áurea".postln;
    "Frecuencias: ".post;
    ~fib[..numFib-1].collect({ |f| (fundamental * f / ~fib[0]).round(0.1) }).postln;

    Routine({
        var freqs = ~fib[..numFib-1].collect({ |f|
            // Normalizar a octavas perceptivas desde la fundamental
            var ratio = f / ~fib[0];
            // Reducir a primera o segunda octava
            while({ ratio > 2 }) { ratio = ratio / 2 };
            fundamental * ratio
        });

        // Melodía ascendente
        "Escala Fibonacci ascendente:".postln;
        freqs.do({ |freq, i|
            var pan = i.linlin(0, freqs.size-1, -0.7, 0.7);
            Synth(\fib_note, [\freq, freq, \amp, 0.22, \decay, noteDur * 0.8, \pan, pan]);
            noteDur.wait;
        });

        0.5.wait;

        // Arpegio inverso
        "Arpegio inverso:".postln;
        freqs.reverse.do({ |freq, i|
            var pan = i.linlin(0, freqs.size-1, 0.7, -0.7);
            Synth(\fib_note, [\freq, freq, \amp, 0.22, \decay, noteDur * 0.8, \pan, pan]);
            noteDur.wait;
        });

        1.wait;

        // Acorde completo
        "Acorde de Fibonacci:".postln;
        freqs.do({ |freq, i|
            var pan = i.linlin(0, freqs.size-1, -0.8, 0.8);
            Synth(\fib_note, [\freq, freq, \amp, 0.15, \decay, 3.0, \pan, pan]);
        });
    }).play;
});
)

// ── VERSIÓN EXTENDIDA — La Espiral Áurea como panning ─────────────
// El ángulo áureo θ = 2π/φ² ≈ 137.5°
// Si distribuyes n puntos girando θ cada vez, nunca se solapan.
// Esto es lo que hace el girasol con sus semillas.
// Aquí: cada nota gira θ en el campo estéreo, y sube por Fibonacci.
(
s.waitForBoot({
    var fundamental = 110;
    var numNotes    = 34;    // número de Fibonacci para ciclo completo
    var tempo       = 5.5;  // notas por segundo
    var phi         = (1 + 5.sqrt) / 2;
    var goldenAngle = 2pi / phi.squared;  // ≈ 2.399 rad = 137.5°

    SynthDef(\golden_note, {
        arg freq = 440, amp = 0.2, pan = 0, decay = 0.22;
        var sig, env;
        env = EnvGen.kr(Env.perc(0.004, decay, amp, -4), doneAction: 2);
        sig = SinOsc.ar(freq)
            + (SinOsc.ar(freq * phi) * 0.12)   // "armónico áureo"
            + (SinOsc.ar(freq / phi) * 0.10);  // subáureo
        sig = Pan2.ar(sig * env, pan);
        Out.ar(0, sig);
    }).add;

    s.sync;

    ("φ = " ++ phi.round(0.0001)).postln;
    ("Ángulo áureo = " ++ goldenAngle.round(0.001) ++ " rad ≈ 137.5°").postln;

    Routine({
        var angle = 0;
        numNotes.do({ |i|
            var fibIdx  = i % ~fib.size;
            var ratio   = ~fib[fibIdx] / ~fib[0];
            var octave  = 0;

            // Reducir a rango de dos octavas
            while({ ratio > 4 }) { ratio = ratio / 2; octave = octave + 1 };

            var freq = fundamental * ratio;
            var pan  = sin(angle);  // proyección en eje estéreo

            Synth(\golden_note, [
                \freq,  freq,
                \amp,   0.18 + (octave * 0.02),
                \pan,   pan,
                \decay, 0.25
            ]);

            // Rotar por el ángulo áureo
            angle = (angle + goldenAngle) % (2pi);

            (1 / tempo).wait;
        });

        "Ciclo áureo completo.".postln;
    }).play;
});
)

// ── MODIFICACIONES ────────────────────────────────────────────────
// 1. fundamental = 110 con numFib = 12 → más armónicos, rango mayor
// 2. En versión extendida: cambia goldenAngle por pi*0.618 → otro patrón
// 3. Usa ~fib[8..] como frecuencias → empiezas en los números más grandes
// 4. fundamental = 32.7 → Do₁, muy grave, escuchas sub-graves
// 5. Cambia el "armónico áureo": freq * phi → interval específico de φ
