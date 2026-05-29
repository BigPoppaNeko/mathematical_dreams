(
// ======================================
// Mathematical Dreams - Audio Test
// ======================================

// Arrancar servidor
s.waitForBoot({

    "Servidor iniciado correctamente".postln;

    // Abrir medidor
    s.meter;

    // Crear sintetizador de prueba
    x = {
        var freq = 440;
        var amp = 0.15;

        SinOsc.ar(freq, 0, amp)!2
    }.play;

});
)