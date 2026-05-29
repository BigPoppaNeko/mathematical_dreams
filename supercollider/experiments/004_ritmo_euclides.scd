// ═══════════════════════════════════════════════════════════════════
// Mathematical Dreams — Experimento 004
// RITMO: "El Algoritmo de Euclides"
// ═══════════════════════════════════════════════════════════════════
//
// El algoritmo de Euclides (300 a.C.) calcula el máximo común divisor.
// Aplicado al ritmo, distribuye k golpes en n pasos de la manera más
// uniforme posible. Este proceso genera los ritmos más comunes de la
// música mundial: tresillo, clave cubana, ritmos de tambor africano.
//
// E(k, n) = k golpes en n pasos, distribuidos euclídeamente:
//   E(3,8)  = [1,0,0,1,0,0,1,0]  → tresillo cubano / tumbao
//   E(5,8)  = [1,0,1,1,0,1,0,1]  → clave son cubano
//   E(7,12) = [1,0,1,0,1,1,0,1,0,1,1,0] → ritmo de flamenco
//   E(5,16) = patrón de bossa nova
//
// QUÉ ESCUCHAR:
//   Tres capas rítmicas simultáneas con patrones Euclidianos distintos.
//   Las capas se desplazan de fase entre sí creando polirritmos complejos.
//   Cada ciclo completo = mcm(n₁, n₂, n₃) pasos — el "super-ciclo".
//
// MATEMÁTICA:
//   Bjorklund: distribuye k hits en n slots como GCD
//   Super-ciclo: T = mcm(n₁, n₂, n₃) / tempo
//   Polirritmo 3:5:7: ciclo de 105 pasos
// ═══════════════════════════════════════════════════════════════════

// ── Algoritmo de distribución euclidiana ─────────────────────────
~euclidean = { |k, n|
    // Distribuye k hits en n pasos (aproximación de Bjorklund)
    var arr = Array.fill(n, 0);
    k.do({ |i| arr[((i * n / k) + 0.001).asInteger % n] = 1 });
    arr
};

// Verifica los patrones en el Post Window:
~euclidean.(3, 8).postln;  // → tresillo
~euclidean.(5, 8).postln;  // → clave
~euclidean.(7, 16).postln; // → ritmo de samba

// ── VERSIÓN BÁSICA ────────────────────────────────────────────────
(
s.waitForBoot({

    // PARÁMETROS
    var tempo   = 120; // BPM
    var stepDur = 60 / tempo / 4; // duración de un subdivisión (semicorchea)

    // Tres capas con patrones Euclidianos distintos
    // [k hits, n pasos, nota MIDI, amp]
    var capas = [
        [3, 8,  60, 0.7],   // bombo  — tresillo
        [5, 8,  67, 0.5],   // caja   — clave
        [7, 16, 74, 0.35],  // hi-hat — patrón denso
    ];

    SynthDef(\perc_eucl, {
        arg freq = 200, amp = 0.5, tone = 0;  // tone 0=grave, 1=agudo
        var sig, env;
        env = EnvGen.kr(Env.perc(0.001, 0.15 + (tone * 0.05)), doneAction: 2);
        sig = SinOsc.ar(freq * XLine.kr(1, 0.3, 0.15))  // pitch drop percusivo
            + WhiteNoise.ar(0.3 * (1 - tone));           // componente de ruido
        sig = sig * env * amp;
        sig = sig ! 2;
        Out.ar(0, sig);
    }).add;

    s.sync;

    TempoClock.default.tempo = tempo / 60;

    capas.do({ |capa, j|
        var k     = capa[0];
        var n     = capa[1];
        var midin = capa[2];
        var amp   = capa[3];
        var pat   = ~euclidean.(k, n);
        var freq  = midin.midicps;
        var tone  = j / (capas.size - 1); // 0=bombo, 1=hi-hat

        Pbind(
            \instrument, \perc_eucl,
            \freq,       freq,
            \amp,        Pseq(pat.collect({ |hit| hit * amp }), inf),
            \dur,        stepDur,
            \tone,       tone
        ).play;

        ("Capa " ++ (j+1) ++ ": E(" ++ k ++ "," ++ n ++ ") = " ++ pat).postln;
    });

    ("Tempo: " ++ tempo ++ " BPM | Paso: " ++ stepDur.round(0.001) ++ " s").postln;
    ("Super-ciclo: " ++ [8, 8, 16].reduce({ |a, b| (a * b) / a.gcd(b) }) ++ " pasos").postln;
});
)

// ── VERSIÓN EXTENDIDA — Morphing entre patrones ───────────────────
// Los patrones cambian gradualmente cada 4 compases.
// Escucha cómo la densidad y el groove se transforman.
(
s.waitForBoot({
    var tempo   = 116;
    var stepDur = 60 / tempo / 4;

    SynthDef(\perc_morph, {
        arg freq = 200, amp = 0.5, decay = 0.15, noise = 0.3;
        var sig, env;
        env = EnvGen.kr(Env.perc(0.001, decay), doneAction: 2);
        sig = SinOsc.ar(freq * XLine.kr(1.0, 0.25, decay))
            + WhiteNoise.ar(noise);
        sig = sig * env * amp ! 2;
        Out.ar(0, sig);
    }).add;

    s.sync;
    TempoClock.default.tempo = tempo / 60;

    // Secuencia de patrones Euclidianos que mutan
    ~sequences = [
        ~euclidean.(2, 8),
        ~euclidean.(3, 8),
        ~euclidean.(4, 8),
        ~euclidean.(5, 8),
        ~euclidean.(6, 8),
        ~euclidean.(7, 8),
    ];

    // Capa 1: muta lentamente entre densidades
    Pbind(
        \instrument, \perc_morph,
        \freq,       80,
        \amp,        Pseq(~sequences.collect({ |seq|
            Pseq(seq.collect({ |h| h * 0.65 }), 4)  // repite 4 veces cada patrón
        }), inf),
        \dur,        stepDur,
        \decay,      0.2,
        \noise,      0.2
    ).play;

    // Capa 2: patrón fijo de clave
    Pbind(
        \instrument, \perc_morph,
        \freq,       320,
        \amp,        Pseq(~euclidean.(5, 16).collect({ |h| h * 0.4 }), inf),
        \dur,        stepDur / 2,
        \decay,      0.07,
        \noise,      0.8
    ).play;
});
)

// ── MODIFICACIONES ────────────────────────────────────────────────
// 1. Cambia [3,8] a [5,12] → nuevo sabor rítmico
// 2. Cambia tempo a 90 → escuchas los espacios entre golpes
// 3. Prueba E(1,4) E(2,3) E(3,5) simultáneamente → polirritmo 3:4:5
// 4. ~euclidean.(12,16).postln → imprime el patrón antes de escucharlo
// 5. Cambia stepDur * 2 → tempo a la mitad sin cambiar el patrón
