// ═══════════════════════════════════════════════════════════════════
// Mathematical Dreams — Experimento 007
// FRACTALES: "La Melodía del Dragón"
// ═══════════════════════════════════════════════════════════════════
//
// Un fractal musical: melodía autosimilar construida por sustitución.
//
// Regla de Koch musical:
//   Cada nota larga → se reemplaza por [arriba, arriba, abajo, arriba]
//   Aplicar la regla recursivamente genera una estructura fractal.
//   A nivel 1: 4 notas. Nivel 2: 16 notas. Nivel 3: 64 notas.
//
// La propiedad clave: la melodía completa suena como las partes.
// Si tocas solo el primer cuarto de la melodía, suena como la versión
// ralentizada de la melodía completa.
//
// QUÉ ESCUCHAR:
//   Nivel 1 (4 notas):  el "germen" — patrón simple
//   Nivel 2 (16 notas): reconoces el nivel 1 dentro
//   Nivel 3 (64 notas): la melodía completa, autosimilar
//   Nivel 4 (256 notas): textura fractal densa
//
// También: dos niveles en simultáneo = el fractal se escucha como
// una pieza a dos voces donde una voz es la versión aumentada de la otra.
//
// MATEMÁTICA:
//   Sistema L (Lindenmayer): axioma + reglas de reescritura
//   Autosimilaridad: f(x) ≡ f(x/4) (escalado temporal)
//   Dimensión fractal: D = log(N) / log(s) = log(4)/log(4) = 1
//                     (curva fractal, dimensión topológica 1)
// ═══════════════════════════════════════════════════════════════════

// ── Generador fractal — Sistema L musical ─────────────────────────
~fractalMelody = { |level, seed|
    // seed: array de intervalos (en semitonos desde la tónica)
    // regla: cada nota → [+2, +2, -2, +2] (relativo)
    var expand = { |notes|
        notes.collect({ |n|
            [n + 2, n + 2, n - 2, n + 2]
        }).flatten
    };
    var result = seed;
    level.do({ result = expand.(result) });
    result
};

// Germen: una sola nota (posición 0 = tónica)
~level1 = ~fractalMelody.(1, [0]);   // 4 notas
~level2 = ~fractalMelody.(2, [0]);   // 16 notas
~level3 = ~fractalMelody.(3, [0]);   // 64 notas

// Ver los patrones:
"Nivel 1:".postln; ~level1.postln;
"Nivel 2 (primeras 16):".postln; ~level2.postln;

// ── VERSIÓN BÁSICA — Tres niveles en secuencia ────────────────────
(
s.waitForBoot({

    // PARÁMETROS
    var tonica     = 60;      // MIDI (prueba: 48, 55, 62)
    var noteDurL1  = 0.5;     // duración en nivel 1
    var noteDurL2  = 0.125;   // L1/4 → autosimilaridad temporal
    var noteDurL3  = 0.0313;  // L2/4
    var scale      = [0, 2, 4, 7, 9];   // pentatónica mayor

    SynthDef(\fractal_note, {
        arg midinote = 60, amp = 0.25, decay = 0.15, pan = 0;
        var sig, env, freq;
        freq = midinote.midicps;
        env  = EnvGen.kr(Env.perc(0.005, decay, amp, -4), doneAction: 2);
        sig  = SinOsc.ar(freq) + (SinOsc.ar(freq * 2) * 0.25);
        sig  = Pan2.ar(sig * env, pan);
        Out.ar(0, sig);
    }).add;

    s.sync;

    ~toScaleNote = { |interval, tonica, scale|
        // Mapea intervalo diatónico a escala
        var oct   = (interval / scale.size).floor * 12;
        var step  = scale[interval % scale.size];
        tonica + oct + step
    };

    Routine({
        "Nivel 1 — patrón germen".postln;
        ~level1.do({ |interval|
            Synth(\fractal_note, [
                \midinote, ~toScaleNote.(interval.max(0), tonica, scale),
                \amp,      0.3,
                \decay,    noteDurL1 * 0.85,
                \pan,      interval.linlin(-4, 8, -0.7, 0.7)
            ]);
            noteDurL1.wait;
        });

        1.wait;
        "Nivel 2 — el germen se expande".postln;
        ~level2.do({ |interval|
            Synth(\fractal_note, [
                \midinote, ~toScaleNote.(interval.max(0), tonica, scale),
                \amp,      0.25,
                \decay,    noteDurL2 * 0.85,
                \pan,      interval.linlin(-6, 12, -0.7, 0.7)
            ]);
            noteDurL2.wait;
        });

        1.wait;
        "Nivel 3 — textura fractal".postln;
        ~level3.do({ |interval|
            Synth(\fractal_note, [
                \midinote, ~toScaleNote.(interval.max(0), tonica, scale),
                \amp,      0.20,
                \decay,    noteDurL3 * 0.85,
                \pan,      interval.linlin(-8, 16, -0.7, 0.7)
            ]);
            noteDurL3.wait;
        });
    }).play;
});
)

// ── VERSIÓN EXTENDIDA — Dos voces autosimilares simultáneas ───────
// Voz aguda: nivel 3 (velocidad rápida)
// Voz grave: nivel 2 (4 veces más lento)
// Son la misma melodía a escalas de tiempo distintas → contrapunto fractal
(
s.waitForBoot({
    var tonica  = 55;
    var durFast = 0.06;   // voz rápida: nivel 3
    var durSlow = durFast * 4;  // voz lenta: nivel 2 (4x más lento)
    var scale   = [0, 2, 3, 7, 10];  // pentatónica menor

    SynthDef(\fractal_fast, {
        arg midinote = 72, amp = 0.2;
        var sig, env;
        env = EnvGen.kr(Env.perc(0.003, 0.055, amp, -5), doneAction: 2);
        sig = SinOsc.ar(midinote.midicps)
            + (SinOsc.ar(midinote.midicps * 2) * 0.15);
        sig = Pan2.ar(sig * env, 0.6);
        Out.ar(0, sig);
    }).add;

    SynthDef(\fractal_slow, {
        arg midinote = 48, amp = 0.28;
        var sig, env;
        env = EnvGen.kr(Env.perc(0.01, durSlow * 0.7, amp, -3), doneAction: 2);
        sig = SinOsc.ar(midinote.midicps)
            + (SinOsc.ar(midinote.midicps * 3) * 0.12);
        sig = Pan2.ar(sig * env, -0.6);
        Out.ar(0, sig);
    }).add;

    s.sync;

    ~toNote = { |i, base, sc|
        var oct  = (i / sc.size).floor * 12;
        var step = sc[i.abs % sc.size];
        base + oct + step
    };

    // Voz rápida: nivel 3
    Routine({
        ~level3.do({ |i|
            Synth(\fractal_fast, [\midinote, ~toNote.(i.max(0) + 2, tonica + 12, scale)]);
            durFast.wait;
        });
    }).play;

    // Voz lenta: nivel 2 (misma melodía, 4x más lento)
    Routine({
        ~level2.do({ |i|
            Synth(\fractal_slow, [\midinote, ~toNote.(i.max(0), tonica, scale)]);
            durSlow.wait;
        });
    }).play;
});
)

// ── MODIFICACIONES ────────────────────────────────────────────────
// 1. Cambia el germen: [0] → [0, 4, 7] para un acorde como germen
// 2. Cambia la regla: [n+2, n+2, n-2, n+2] → [n+3, n-1, n+4, n-2]
// 3. scale = [0,1,3,5,6,8,10] → escala de tonos enteros
// 4. Nivel 4: ~fractalMelody.(4,[0]) → 256 notas (muy denso)
// 5. noteDurL1 = 1.0 → muy lento, escuchas el patrón claramente
