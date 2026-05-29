// ─────────────────────────────────────────────────────────────
// Mathematical Dreams — Receptores OSC
// Escucha mensajes de Python y los traduce a acciones de síntesis
// ─────────────────────────────────────────────────────────────

(

// Synth controlado en tiempo real — se crea una vez, se modula
~controlled_synth = Synth(\sine_controlled, [\freq, 220, \amp, 0.0]);

// ─── Control de síntesis ───────────────────────────────────

OSCdef(\osc_freq, { |msg|
    ~controlled_synth.set(\freq, msg[1]);
}, '/synth/freq');

OSCdef(\osc_amp, { |msg|
    ~controlled_synth.set(\amp, msg[1]);
}, '/synth/amp');

OSCdef(\osc_pan, { |msg|
    ~controlled_synth.set(\pan, msg[1]);
}, '/synth/pan');


// ─── Trigger de nota individual ────────────────────────────

OSCdef(\osc_note, { |msg|
    var midinote = msg[1].asInteger;
    Synth(\sine_pure, [
        \freq, midinote.midicps,
        \amp,  0.25,
        \rel,  0.8
    ]);
}, '/pattern/note');


// ─── Parámetros genéricos de experimentos ──────────────────

~exp_params = Dictionary.new;

OSCdef(\osc_param_a, { |msg|
    ~exp_params[\a] = msg[1];
}, '/experiment/param_a');

OSCdef(\osc_param_b, { |msg|
    ~exp_params[\b] = msg[1];
}, '/experiment/param_b');

OSCdef(\osc_param_c, { |msg|
    ~exp_params[\c] = msg[1];
}, '/experiment/param_c');

OSCdef(\osc_trigger, { |msg|
    if(msg[1] == 1) {
        Synth(\filtered_noise, [\freq, ~exp_params[\a] ? 800, \amp, 0.3]);
    };
}, '/experiment/trigger');


"receivers.scd: receptores OSC activos en puerto 57120.".postln;

)
