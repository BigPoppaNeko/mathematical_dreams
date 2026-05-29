// ═══════════════════════════════════════════════════════════════════
// Dream Engine — Punto de entrada SuperCollider
//
// Cómo usar:
//   1. Abre este archivo en SuperCollider
//   2. Ejecuta todo el bloque (Ctrl+Shift+Enter en Windows/Linux,
//      Cmd+Shift+Enter en macOS)
//   3. Espera "Dream Engine: listo" en el Post Window
//   4. Ejecuta el script Python desde la raíz del repo:
//        python engine/examples/run_logistic.py
//        python engine/examples/run_lissajous.py
//
// El Post Window mostrará los mensajes OSC recibidos.
// ═══════════════════════════════════════════════════════════════════

(
var engineDir = thisProcess.nowExecutingPath.dirname;

s.options.memSize  = 65536;   // 64 MB — necesario para síntesis densa
s.options.numBuffers = 1024;
s.options.maxNodes   = 2048;

s.waitForBoot({
    Routine({

        "─────────────────────────────────────────".postln;
        "  Dream Engine — Servidor OK             ".postln;
        "─────────────────────────────────────────".postln;

        // 1. SynthDefs — todos los instrumentos del engine
        (engineDir +/+ "synth_bank.scd").load;
        s.sync;   // esperar a que el servidor registre los SynthDefs

        // 2. Receptores OSC — protocolo /md/
        (engineDir +/+ "dream_receiver.scd").load;

        "─────────────────────────────────────────".postln;
        "  Dream Engine: listo                    ".postln;
        "  Puerto OSC: " ++ NetAddr.langPort.postln;
        "  Ejecuta el script Python ahora.        ".postln;
        "─────────────────────────────────────────".postln;

    }).play;
});
)
