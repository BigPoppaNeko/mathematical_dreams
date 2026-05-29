// ═══════════════════════════════════════════════════════════════════
// Mathematical Dreams — Experimento 012
// SISTEMAS PLANETARIOS: "Las Esferas de Kepler"
// ═══════════════════════════════════════════════════════════════════
//
// Johannes Kepler (1619) descubrió que los planetas siguen tres leyes:
//
//   1ª Ley: Las órbitas son elipses, con el Sol en un foco.
//   2ª Ley: El radio vector barre áreas iguales en tiempos iguales.
//   3ª Ley: T² ∝ a³  →  el cuadrado del período es proporcional
//              al cubo del semieje mayor.
//
// Kepler creía que estas razones formaban una "Armonía de las Esferas" —
// música inaudible pero matemáticamente perfecta.
//
// Este experimento hace esa música audible:
//
// PERÍODOS ORBITALES (en días terrestres):
//   Mercurio:  87.97   Venus:  224.70   Tierra: 365.25
//   Marte:    686.97   Júpiter: 4332.59  Saturno: 10759.22
//
// SONIFICACIÓN:
//   Período orbital → duración de cada "latido" (inversamente: velocidad orbital → tempo)
//   Velocidad orbital → frecuencia de sonido (más rápido = más agudo)
//   Distancia al Sol → amplitud (más lejano = más suave)
//
// QUÉ ESCUCHAR:
//   Mercurio: rápido y agudo — late 12 veces por cada latido de Saturno
//   Saturno: lento y grave — el pulso que todo lo contiene
//   Las RESONANCIAS: cuando dos planetas se "encuentran" → acento rítmico
//   Los lunas de Júpiter (Io:Europa:Ganímedes) resuenan en 1:2:4
//
// MATEMÁTICA:
//   Tercera ley de Kepler: a³/T² = constante = GM/4π²
//   Velocidad orbital:     v = √(GM/a) = 2πa/T
//   Las resonancias orbitales son exactamente como razones musicales
// ═══════════════════════════════════════════════════════════════════

// Datos de los planetas del Sistema Solar
// [nombre, período_días, distancia_UA, velocidad_km/s]
~planetas = [
    [\mercurio, 87.97,    0.387,  47.36],
    [\venus,    224.70,   0.723,  35.02],
    [\tierra,   365.25,   1.000,  29.78],
    [\marte,    686.97,   1.524,  24.07],
    [\jupiter,  4332.59,  5.203,  13.07],
    [\saturno,  10759.22, 9.537,   9.69],
];

// ── VERSIÓN BÁSICA — Ritmos planetarios ──────────────────────────
(
s.waitForBoot({

    // PARÁMETROS
    var timeScale  = 0.003;    // segundos por día simulado (prueba: 0.005, 0.001)
    var duration   = 60;       // segundos de simulación
    var refPlanet  = 2;        // índice del planeta de referencia (Tierra=2)

    // Normalizar períodos respecto a la Tierra
    var periodos   = ~planetas.collect({ |p| p[1] * timeScale });

    SynthDef(\planeta_hit, {
        arg freq = 440, amp = 0.3, decay = 0.4, pan = 0;
        var sig, env;
        env = EnvGen.kr(Env.perc(0.005, decay, amp, -4), doneAction: 2);
        sig = SinOsc.ar(freq)
            + (SinOsc.ar(freq * 2) * 0.15)
            + (SinOsc.ar(freq * 3) * 0.06);
        sig = Pan2.ar(sig * env, pan);
        Out.ar(0, sig);
    }).add;

    s.sync;

    "Las Esferas de Kepler".postln;
    "═══════════════════════════".postln;
    ~planetas.do({ |p, i|
        var dias = p[1];
        var bpm  = 60 / (dias * timeScale);
        (p[0].asString.toUpperCase.padRight(10)
            ++ dias.asString.padRight(10)
            ++ " días  →  "
            ++ bpm.round(0.01) ++ " BPM").postln;
    });

    // Lanzar un hilo por planeta
    ~planetas.do({ |p, i|
        var periodo = p[1] * timeScale;
        var veloc   = p[3];
        var dist    = p[2];
        var freq    = veloc.linexp(9, 50, 80, 1200);   // vel → freq
        var amp     = dist.linexp(0.3, 10, 0.35, 0.06); // dist → amp
        var pan     = i.linlin(0, ~planetas.size-1, -0.85, 0.85);

        Task({
            inf.do({
                Synth(\planeta_hit, [
                    \freq,   freq,
                    \amp,    amp,
                    \decay,  periodo * 0.4,
                    \pan,    pan
                ]);
                periodo.wait;
            });
        }).play;
    });
});
)

// ── VERSIÓN EXTENDIDA — Las Resonancias de Júpiter ────────────────
// Las lunas de Júpiter: Io, Europa, Ganímedes resuenan en 1:2:4
// Calisto casi en 8 — una de las resonancias más precisas del sistema solar.
//
// También: la resonancia de Neptuno-Plutón es 3:2
// Y la resonancia entre Júpiter y Saturno es 5:2
//
// Este experimento enfoca en las resonancias como armonía musical.
(
s.waitForBoot({

    // Lunas galileanas de Júpiter (períodos en días)
    // La resonancia de Laplace: Io:Europa:Ganímedes = 1:2:4
    var lunas = [
        [\io,        1.769, 0.35],   // 1 × período base
        [\europa,    3.551, 0.30],   // ≈ 2 × Io
        [\ganimedes, 7.155, 0.25],   // ≈ 4 × Io
        [\calisto,  16.689, 0.18],   // ≈ 9.4 × Io (casi fuera de resonancia)
    ];

    // Planetas exteriores en resonancia
    var exteriores = [
        [\jupiter,  11.86, 200, 0.28, -0.5],   // [nombre, T_años, freq, amp, pan]
        [\saturno,  29.46, 130, 0.22, 0.0],
        [\neptuno,  164.8,  90, 0.15, 0.5],
        [\pluton,   248.1,  70, 0.10, 0.8],
    ];

    var lunaScale = 0.18;     // segundos por día lunar

    SynthDef(\luna_tone, {
        arg freq = 440, amp = 0.2, pan = 0, decay = 0.3;
        var sig, env;
        env = EnvGen.kr(Env.perc(0.004, decay, amp, -5), doneAction: 2);
        sig = SinOsc.ar(freq) + (SinOsc.ar(freq * 3) * 0.2);
        sig = Pan2.ar(sig * env, pan);
        Out.ar(0, sig);
    }).add;

    SynthDef(\planeta_deep, {
        arg freq = 100, amp = 0.25, pan = 0, decay = 1.5;
        var sig, env;
        env = EnvGen.kr(Env.perc(0.02, decay, amp, -3), doneAction: 2);
        sig = SinOsc.ar(freq)
            + (SinOsc.ar(freq * 0.5) * 0.4)
            + (SinOsc.ar(freq * 1.5) * 0.15);
        sig = Pan2.ar(sig * env, pan);
        Out.ar(0, sig);
    }).add;

    s.sync;

    "Resonancias de Júpiter".postln;
    "Io : Europa : Ganímedes ≈ 1 : 2 : 4".postln;
    "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━".postln;

    // Lunas galileanas
    lunas.do({ |luna, i|
        var periodo = luna[1] * lunaScale;
        var freqMid = [500, 350, 250, 160][i];
        var pan     = i.linlin(0, lunas.size-1, -0.7, 0.7);
        (luna[0].asString ++ ": período = " ++ (luna[1] * lunaScale).round(0.01) ++ " s").postln;

        Task({
            inf.do({
                Synth(\luna_tone, [\freq, freqMid, \amp, luna[2], \pan, pan, \decay, periodo * 0.5]);
                periodo.wait;
            });
        }).play;
    });

    // Pulso de Júpiter como bajo
    Task({
        inf.do({
            Synth(\planeta_deep, [\freq, 55, \amp, 0.20, \pan, -0.3, \decay, 2.5]);
            (lunas[0][1] * lunaScale * 4).wait;   // cada 4 Ios = 1 "Ganímedes"
        });
    }).play;

    // Neptuno y Plutón en resonancia 3:2
    var neptunoT = 7.5;
    var plutonT  = neptunoT * 1.508;  // razón real Neptuno:Plutón ≈ 3:2

    Task({
        inf.do({
            Synth(\luna_tone, [\freq, 90, \amp, 0.12, \pan, 0.7, \decay, 2.0]);
            neptunoT.wait;
        });
    }).play;

    Task({
        inf.do({
            Synth(\luna_tone, [\freq, 60, \amp, 0.09, \pan, 0.9, \decay, 3.0]);
            plutonT.wait;
        });
    }).play;
});
)

// ── MODIFICACIONES ────────────────────────────────────────────────
// 1. timeScale = 0.001 → todo más rápido, Mercurio late 3× por segundo
// 2. Cambia freq de Mercurio a 1760 → muy agudo, como una flauta
// 3. Agrega Urano (período: 84 años ≈ 7 veces Saturno)
// 4. La resonancia Jupiter:Saturno es 5:2 → prueba períodos en esa razón
// 5. Cambia decay de los planetas exteriores a 4.0 → sonido más reverberante
