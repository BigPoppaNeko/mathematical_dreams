// ═══════════════════════════════════════════════════════════════════
// Mathematical Dreams — Experimento 005
// AZAR: "La Caminata del Borracho Cuántico"
// ═══════════════════════════════════════════════════════════════════
//
// No toda aleatoriedad suena igual. Existe una jerarquía:
//
//   Ruido blanco  (1/f⁰): cada paso es independiente → salta impredeciblemente
//   Ruido rosa    (1/f¹): correlaciones a todas las escalas → suena "musical"
//   Ruido marrón  (1/f²): cada paso depende del anterior → deriva lentamente
//
// El ruido rosa (1/f) aparece en:
//   → La fluctuación de tempo en músicos humanos
//   → Los latidos del corazón
//   → El caudal de ríos
//   → La frecuencia de palabras en un texto
//
// QUÉ ESCUCHAR:
//   Voz 1 (blanca): salta sin memoria — nerviosa, impredecible
//   Voz 2 (marrón): camina lentamente — melancólica, deriva
//   Voz 3 (rosa):   balance entre ambas — suena "humana"
//
// MATEMÁTICA:
//   Caminata browniana: x(t+1) = x(t) + ε,  ε ~ N(0,σ)
//   Varianza crece: σ²(t) = σ₀² · t
//   Espectro: S(f) ∝ 1/fᵝ  (β=0 blanco, β=1 rosa, β=2 marrón)
// ═══════════════════════════════════════════════════════════════════

// ── VERSIÓN BÁSICA — Tres colores de ruido como melodía ───────────
(
s.waitForBoot({

    // PARÁMETROS
    var tempo    = 5.5;   // notas por segundo (prueba: 3, 8, 12)
    var octaves  = 3;     // rango en octavas (prueba: 1, 4, 5)
    var loNote   = 48;    // MIDI más grave (prueba: 36, 60)
    var stepSize = 3;     // paso máximo en semitonos para marrón (prueba: 1, 7)

    SynthDef(\random_voice, {
        arg freq = 440, amp = 0.2, pan = 0, decay = 0.18;
        var sig, env;
        env = EnvGen.kr(Env.perc(0.005, decay, amp, -4), doneAction: 2);
        sig = SinOsc.ar(freq)
            + (SinOsc.ar(freq * 2) * 0.3)
            + (SinOsc.ar(freq * 3) * 0.1);
        sig = Pan2.ar(sig * env, pan);
        Out.ar(0, sig);
    }).add;

    s.sync;

    // ── VOZ 1: Ruido blanco — saltos completamente aleatorios ───
    Pbind(
        \instrument, \random_voice,
        \midinote,   Pwhite(loNote, loNote + (octaves * 12), inf),
        \dur,        1 / tempo,
        \amp,        0.18,
        \pan,        -0.7,
        \decay,      0.12
    ).play;

    // ── VOZ 2: Ruido marrón — caminata con memoria ───────────────
    Pbind(
        \instrument, \random_voice,
        \midinote,   Pbrown(loNote, loNote + (octaves * 12), stepSize, inf),
        \dur,        1 / tempo,
        \amp,        0.20,
        \pan,        0.7,
        \decay,      0.22
    ).play;

    // ── VOZ 3: Ruido rosa — 1/f (aproximación) ───────────────────
    // Suma de movimientos brownianos a diferentes velocidades
    // La suma de procesos Brownianos de escala diferente ≈ 1/f
    ~pinkVoice = Routine({
        var pos   = (loNote + (octaves * 6)).asFloat;
        var slow  = 0;
        var med   = 0;
        var fast  = 0;
        inf.do({
            slow = (slow + rrand(-0.5, 0.5)).clip(-3, 3);
            med  = (med  + rrand(-1.0, 1.0)).clip(-4, 4);
            fast = (fast + rrand(-1.5, 1.5)).clip(-3, 3);
            pos  = (pos + slow * 0.4 + med * 0.35 + fast * 0.25)
                       .clip(loNote, loNote + (octaves * 12));

            Synth(\random_voice, [
                \freq,  pos.round.midicps,
                \amp,   0.22,
                \pan,   0.0,
                \decay, 0.18
            ]);
            (1 / tempo).wait;
        });
    }).play;

    "Tres colores de ruido activos:".postln;
    "  Izquierda → Blanco (saltos)".postln;
    "  Centro    → Rosa   (1/f, balance)".postln;
    "  Derecha   → Marrón (deriva lenta)".postln;
});
)

// ── VERSIÓN EXTENDIDA — Música estocástica de Xenakis ─────────────
// Iannis Xenakis fue el pionero de la música estocástica.
// Usaba distribuciones de probabilidad para componer.
// Esta versión usa distribuciones diferentes para crear
// texturas contrastantes: caos explosivo vs deriva contemplativa.
(
s.waitForBoot({

    SynthDef(\stochastic_voice, {
        arg freq = 440, amp = 0.15, pan = 0, decay = 0.3, brightness = 0.5;
        var sig, env, harmonics;
        env = EnvGen.kr(Env.perc(0.003, decay, amp, -3), doneAction: 2);

        // Timbre varía con brightness (0=oscuro, 1=brillante)
        harmonics = [1, 2, 3, 4, 5].collect({ |n|
            SinOsc.ar(freq * n) * (1 / n.pow(1 + brightness))
        });
        sig = Mix(harmonics);
        sig = Pan2.ar(sig * env, pan);
        Out.ar(0, sig);
    }).add;

    s.sync;
    TempoClock.default.tempo = 2.8;

    // Distribución exponencial: muchas notas cortas, pocas largas
    Pbind(
        \instrument,  \stochastic_voice,
        \midinote,    Pbrown(48, 84, Pwhite(0.5, 6.0), inf),
        \dur,         Pexprand(0.05, 1.2, inf),    // exponencial
        \amp,         Pgauss(0.18, 0.06, inf),     // gaussiana
        \pan,         Pgauss(0.0, 0.5, inf),
        \brightness,  Pbrown(0.0, 1.0, 0.1, inf),
        \decay,       Pexprand(0.08, 0.6, inf)
    ).play;

    // Segunda voz: muy lenta, graves — como un bajo improvisando
    Pbind(
        \instrument,  \stochastic_voice,
        \midinote,    Pbrown(36, 55, 2, inf),
        \dur,         Pexprand(0.3, 3.0, inf),
        \amp,         0.25,
        \pan,         Pgauss(0.0, 0.3, inf),
        \brightness,  0.1,
        \decay,       Pexprand(0.5, 2.0, inf)
    ).play;
});
)

// ── MODIFICACIONES ────────────────────────────────────────────────
// 1. Cambia stepSize a 1  → melodía muy conjunta (cromatismo lento)
// 2. Cambia stepSize a 12 → saltos de hasta una octava en el marrón
// 3. Cambia tempo a 12    → ráfagas rápidas, textura
// 4. Cambia tempo a 1.5   → melodía lenta, meditativa
// 5. Cambia octaves a 1   → todo dentro de una octava, muy tonal
// 6. En la versión extendida: cambia Pexprand a Pgauss para ritmo más regular
