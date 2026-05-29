// ═══════════════════════════════════════════════════════════════════
// Dream Engine — Receptor OSC para SuperCollider
//
// Escucha el protocolo /md/ del Dream Engine Python.
// Cargar después de synth_bank.scd (via start.scd).
//
// Protocolo esperado:
//   /md/{fenomeno}/trigger  [freq, amp, pan, dur]
//   /md/{fenomeno}/audio/*  parámetros individuales (continuo)
//   /md/engine/load         [nombre_fenomeno]
//   /md/engine/start        [nombre_fenomeno]
//   /md/engine/stop
//   /md/clock/bpm           [bpm]
// ═══════════════════════════════════════════════════════════════════

(

// ── Logistic Map ──────────────────────────────────────────────────
// Síntesis percusiva: un Synth por evento (trigger bundle estándar)
// Bundle: [freq, amp, pan, dur]
OSCdef(\md_logistic_trigger, {|msg, time, addr|
    var freq = msg[1];
    var amp  = msg[2];
    var pan  = msg[3];
    var dur  = msg[4];
    {
        Synth(\md_perc, [
            \freq, freq, \amp, amp, \pan, pan, \dur, dur
        ]);
    }.defer;
}, '/md/logistic/trigger');


// ── Lorenz Attractor ──────────────────────────────────────────────
// Síntesis continua: un Synth persistente que se modula en tiempo real.
~lorenz_synth = nil;

// Arrancar Lorenz solo cuando el fenomeno activo es "lorenz"
OSCdef(\md_lorenz_start, {|msg|
    if(msg[1] == "lorenz") {
        {
            if(~lorenz_synth.notNil) { ~lorenz_synth.free };
            ~lorenz_synth = Synth(\md_lorenz_fm, [\freq, 220, \amp, 0.1, \pan, 0]);
            "Lorenz: synth iniciado".postln;
        }.defer;
    };
}, '/md/engine/start');

OSCdef(\md_lorenz_audio_freq, {|msg|
    { if(~lorenz_synth.notNil) { ~lorenz_synth.set(\freq, msg[1]) } }.defer;
}, '/md/lorenz/audio/freq');

OSCdef(\md_lorenz_audio_amp, {|msg|
    { if(~lorenz_synth.notNil) { ~lorenz_synth.set(\amp, msg[1]) } }.defer;
}, '/md/lorenz/audio/amp');

OSCdef(\md_lorenz_audio_pan, {|msg|
    { if(~lorenz_synth.notNil) { ~lorenz_synth.set(\pan, msg[1]) } }.defer;
}, '/md/lorenz/audio/pan');

OSCdef(\md_lorenz_audio_modratio, {|msg|
    { if(~lorenz_synth.notNil) { ~lorenz_synth.set(\mod_ratio, msg[1]) } }.defer;
}, '/md/lorenz/audio/mod_ratio');


// ── Lissajous ─────────────────────────────────────────────────────
// El trigger estándar lleva [freq_a, amp, pan, dur].
// freq_b llega por su propio mensaje de audio — se almacena en ~lissajous_freq_b
// y se usa en cada trigger para construir el acorde.

~lissajous_freq_b = 660;

OSCdef(\md_lissajous_audio_freq_b, {|msg|
    ~lissajous_freq_b = msg[1];
}, '/md/lissajous/audio/freq_b');

OSCdef(\md_lissajous_trigger, {|msg|
    var freq_a = msg[1];
    var amp    = msg[2];
    var pan    = msg[3];
    {
        Synth(\md_lissajous_tone, [
            \freq_a, freq_a,
            \freq_b, ~lissajous_freq_b,
            \amp, amp,
            \pan, pan
        ]);
    }.defer;
}, '/md/lissajous/trigger');


// ── Motor: comandos globales ───────────────────────────────────────

OSCdef(\md_engine_stop, {|msg|
    {
        if(~lorenz_synth.notNil) { ~lorenz_synth.free; ~lorenz_synth = nil };
        "Dream Engine: stop".postln;
    }.defer;
}, '/md/engine/stop');

OSCdef(\md_engine_load, {|msg|
    { ("Dream Engine: cargando '" ++ msg[1] ++ "'").postln }.defer;
}, '/md/engine/load');

OSCdef(\md_clock_bpm, {|msg|
    { TempoClock.default.tempo = msg[1] / 60 }.defer;
}, '/md/clock/bpm');


"Dream Engine: receptores OSC activos".postln;
)
