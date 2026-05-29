// ─────────────────────────────────────────────────────────────
// Mathematical Dreams — Startup
// Ejecutar este archivo al comenzar una sesión (Ctrl+Shift+Enter)
// ─────────────────────────────────────────────────────────────

(
s.options.memSize = 65536;   // 64 MB de memoria para buffers
s.options.numBuffers = 1024;
s.options.maxNodes = 1024;

s.waitForBoot({

    "─────────────────────────────────────".postln;
    "  Mathematical Dreams — Servidor OK  ".postln;
    "─────────────────────────────────────".postln;

    // Cargar SynthDefs fundamentales
    thisProcess.nowExecutingPath.dirname +/+ "../synths/core_synths.scd"
        |> { |path| path.load };

    // Activar receptores OSC
    thisProcess.nowExecutingPath.dirname +/+ "../osc/receivers.scd"
        |> { |path| path.load };

    "SynthDefs y OSC cargados.".postln;

});
)
