// ─────────────────────────────────────────────────────────────
// Mathematical Dreams — SynthDefs fundamentales
// ─────────────────────────────────────────────────────────────

(

// Oscilador sinusoidal puro con envolvente percusiva.
// Dos partiales con micro-desafinación para evitar la frialdad
// de un seno matemáticamente perfecto.
SynthDef(\sine_pure, {
    arg freq = 440, amp = 0.3, atk = 0.01, rel = 1.5, pan = 0;
    var sig, env;
    env = EnvGen.kr(Env.perc(atk, rel, amp, -4), doneAction: 2);
    sig = SinOsc.ar(freq, 0, 0.7) + SinOsc.ar(freq * 1.002, 0, 0.3);
    sig = Pan2.ar(sig * env, pan);
    Out.ar(0, sig);
}).add;


// Oscilador sinusoidal con modulación de frecuencia continua.
// Diseñado para ser controlado via OSC en tiempo real.
SynthDef(\sine_controlled, {
    arg freq = 440, amp = 0.2, pan = 0;
    var sig;
    freq = freq.lag(0.05);   // suaviza cambios bruscos de frecuencia
    amp  = amp.lag(0.02);
    sig  = SinOsc.ar(freq) * amp;
    sig  = Pan2.ar(sig, pan);
    Out.ar(0, sig);
}).add;


// Síntesis aditiva — suma de parciales configurables.
// partials: array de razones de frecuencia respecto a freq
// weights:  array de amplitudes relativas por parcial
SynthDef(\additive, {
    arg freq = 220, amp = 0.2, atk = 0.05, rel = 2.0, pan = 0;
    arg p0 = 1, p1 = 2, p2 = 3, p3 = 4, p4 = 5, p5 = 6, p6 = 7, p7 = 8;
    arg w0 = 1, w1 = 0.5, w2 = 0.33, w3 = 0.25,
        w4 = 0.2, w5 = 0.16, w6 = 0.14, w7 = 0.12;
    var sig, env, partials, weights, total;

    partials = [p0, p1, p2, p3, p4, p5, p6, p7];
    weights  = [w0, w1, w2, w3, w4, w5, w6, w7];
    total    = weights.sum.max(0.001);

    env = EnvGen.kr(Env.perc(atk, rel, amp, -3), doneAction: 2);
    sig = Mix(
        partials.collect({ |p, i|
            SinOsc.ar(freq * p) * (weights[i] / total)
        })
    );

    sig = Pan2.ar(sig * env, pan);
    Out.ar(0, sig);
}).add;


// Ruido filtrado — útil para texturas y percusión.
SynthDef(\filtered_noise, {
    arg freq = 800, amp = 0.15, atk = 0.001, rel = 0.5,
        res = 0.5, pan = 0;
    var sig, env;
    env = EnvGen.kr(Env.perc(atk, rel, amp, -6), doneAction: 2);
    sig = BPF.ar(WhiteNoise.ar, freq, res);
    sig = Pan2.ar(sig * env, pan);
    Out.ar(0, sig);
}).add;


"core_synths.scd: 4 SynthDefs cargados.".postln;

)
