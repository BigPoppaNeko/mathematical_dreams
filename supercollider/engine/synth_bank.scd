// ═══════════════════════════════════════════════════════════════════
// Dream Engine — Banco de SynthDefs
//
// SynthDefs compartidos por todos los fenómenos.
// Cargar una vez al inicio, antes de dream_receiver.scd.
//
// Nomenclatura:
//   \md_perc          → síntesis percusiva genérica (eventos discretos)
//   \md_lorenz_fm     → FM continua para el Atractor de Lorenz
//   \md_lissajous_tone → dos tonos relacionados para Lissajous
//   \md_additive      → síntesis aditiva genérica (Series Armónicas)
// ═══════════════════════════════════════════════════════════════════

(
// ── Percusivo genérico — para fenómenos iterativos ────────────────
// Recibe: freq, amp, pan, dur
SynthDef(\md_perc, {
    arg freq = 440, amp = 0.3, pan = 0, dur = 0.08;
    var sig, env;
    env = EnvGen.kr(
        Env.perc(0.003, dur, amp, -5),
        doneAction: Done.freeSelf
    );
    sig = SinOsc.ar(freq)
        + (SinOsc.ar(freq * 2) * 0.15)
        + (SinOsc.ar(freq * 3) * 0.05);
    sig = Pan2.ar(sig * env, pan);
    Out.ar(0, sig);
}).add;

// ── FM continua — para Lorenz y sistemas de flujo continuo ────────
// Recibe: freq, amp, pan, mod_ratio
// La FM produce sidebands que cambian con el estado del atractor
SynthDef(\md_lorenz_fm, {
    arg freq = 220, amp = 0.1, pan = 0,
        mod_ratio = 2.0, mod_depth = 200;
    var mod, sig;
    mod = SinOsc.ar(freq * mod_ratio, 0, mod_depth);
    sig = SinOsc.ar(freq + mod, 0, amp);
    sig = sig * 0.8;  // headroom para la modulación
    sig = Pan2.ar(sig, pan);
    sig = LPF.ar(sig, 5000);
    Out.ar(0, sig);
}).add;

// ── Dos tonos relacionados — para Lissajous ───────────────────────
// Las dos frecuencias de la curva se convierten en los dos parciales
// Esto hace audible la relación matemática que produce la figura
SynthDef(\md_lissajous_tone, {
    arg freq_a = 440, freq_b = 660, amp = 0.2, pan = 0;
    var sig, env;
    env = EnvGen.kr(
        Env.perc(0.01, 0.15, amp, -3),
        doneAction: Done.freeSelf
    );
    sig = SinOsc.ar(freq_a, 0, 0.5)
        + SinOsc.ar(freq_b, 0, 0.5);
    sig = sig * env;
    sig = Pan2.ar(sig, pan);
    Out.ar(0, sig);
}).add;

// ── Síntesis aditiva — para Series Armónicas ──────────────────────
// Genera N armónicos. nHarmonics determina el timbre.
SynthDef(\md_additive, {
    arg freq = 110, amp = 0.2, nHarmonics = 8, pan = 0;
    var sigs, sig;
    sigs = Array.fill(nHarmonics, {|i|
        var n = i + 1;  // armónico 1, 2, 3...
        SinOsc.ar(freq * n, 0, amp / n)  // amplitud 1/n = onda diente de sierra
    });
    sig = Mix(sigs);
    sig = Pan2.ar(sig, pan);
    Out.ar(0, sig);
}).add;

"Dream Engine: SynthDefs cargados".postln;
)
