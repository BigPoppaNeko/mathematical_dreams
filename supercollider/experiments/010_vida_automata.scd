// ═══════════════════════════════════════════════════════════════════
// Mathematical Dreams — Experimento 010
// VIDA ARTIFICIAL: "El Oráculo de Wolfram"
// ═══════════════════════════════════════════════════════════════════
//
// Los autómatas celulares elementales de Stephen Wolfram (1983):
// reglas extremadamente simples que generan comportamiento complejo.
//
// Una fila de celdas binarias: 0 (muerta) o 1 (viva).
// En cada paso, el estado de cada celda depende de sí misma
// y sus dos vecinas: 3 celdas → 8 combinaciones → 256 reglas posibles.
//
// Regla 30:   [0,0,0,1,1,1,1,0]  → caos aparente (Wolfram la usa para RNG)
// Regla 110:  [0,1,1,0,1,1,1,0]  → Turing-completo (¡puede computar todo!)
// Regla 90:   [0,1,0,1,1,0,1,0]  → triángulo de Sierpinski
// Regla 184:  [0,1,1,1,0,0,0,1]  → modela tráfico vehicular
//
// SONIFICACIÓN:
//   Cada columna del autómata = un instrumento (marimba de 16 notas)
//   Cada fila = un beat en el tiempo
//   Celda viva = golpe en ese instrumento
//
// QUÉ ESCUCHAR:
//   Regla 30: ritmo aparentemente aleatorio pero determinista
//   Regla 90: patrón periódico con simetría fractal
//   Regla 110: comportamiento complejo, estructuras emergentes
//
// MATEMÁTICA:
//   Clasificación de Wolfram:
//     Clase I   → todo muere (Regla 0, 255)
//     Clase II  → patrones periódicos (Regla 4, 108)
//     Clase III → caos (Regla 30, 45)
//     Clase IV  → complejidad emergente (Regla 110, 124) — borde del caos
// ═══════════════════════════════════════════════════════════════════

// ── Función: aplica una regla al estado actual ─────────────────────
~applyRule = { |state, ruleNum|
    var n    = state.size;
    var rule = ruleNum.asBinaryDigits(8).reverse;  // 8 bits de la regla
    state.collect({ |cell, i|
        var left   = state[(i - 1 + n) % n];
        var center = cell;
        var right  = state[(i + 1) % n];
        var idx    = (left * 4) + (center * 2) + right;
        rule[idx]
    })
};

// Genera n pasos del autómata
~runCA = { |ruleNum, width, steps|
    var state  = Array.fill(width, 0);
    var result = [];
    state[width / 2] = 1;   // célula inicial en el centro
    steps.do({
        result = result.add(state.copy);
        state  = ~applyRule.(state, ruleNum);
    });
    result
};

// Preview en el Post Window (usa * y espacio como visualización)
~printCA = { |grid|
    grid.do({ |row|
        row.collect({ |c| if(c==1){"█"}{"·"} }).join("").postln;
    });
};

// Ver la Regla 30 antes de escucharla:
~printCA.(~runCA.(30, 24, 12));

// ── VERSIÓN BÁSICA — Sonificar un autómata celular ────────────────
(
s.waitForBoot({

    // PARÁMETROS
    var ruleNum  = 30;    // regla (prueba: 90, 110, 184, 45, 18)
    var width    = 16;    // ancho del autómata (número de "instrumentos")
    var steps    = 64;    // cuántos pasos temporales (beats)
    var tempo    = 7.0;   // pasos por segundo (prueba: 3, 12)
    var loNote   = 48;    // MIDI más grave (Do₃)
    var hiNote   = 84;    // MIDI más agudo (Do₆)
    var scale    = [0, 2, 4, 7, 9];   // pentatónica mayor

    SynthDef(\ca_hit, {
        arg midinote = 60, amp = 0.25, pan = 0;
        var freq, sig, env;
        freq = midinote.midicps;
        env  = EnvGen.kr(Env.perc(0.002, 0.12, amp, -6), doneAction: 2);
        sig  = SinOsc.ar(freq) * 0.7
             + SinOsc.ar(freq * 2) * 0.2
             + SinOsc.ar(freq * 3) * 0.1;
        sig  = Pan2.ar(sig * env, pan);
        Out.ar(0, sig);
    }).add;

    s.sync;

    Routine({
        var grid  = ~runCA.(ruleNum, width, steps);
        var notes = Array.series(width, 0).collect({ |i|
            var oct  = (i / scale.size).floor.asInteger * 12;
            var step = scale[i % scale.size];
            loNote + oct + step
        });

        ("Regla " ++ ruleNum ++ " — " ++ width ++ " celdas × " ++ steps ++ " pasos").postln;

        grid.do({ |row, step|
            row.do({ |cell, col|
                if(cell == 1) {
                    var pan = col.linlin(0, width-1, -0.85, 0.85);
                    Synth(\ca_hit, [
                        \midinote, notes[col],
                        \amp,      0.22,
                        \pan,      pan
                    ]);
                };
            });
            (1 / tempo).wait;
        });

        "Autómata completo.".postln;
    }).play;
});
)

// ── VERSIÓN EXTENDIDA — Dos reglas simultáneas en contrapunto ─────
// Regla 90 (patrón de Sierpinski) + Regla 30 (caos)
// Sonificadas simultáneamente: una voz ordenada, otra caótica.
// Son el "orden y el caos" a dos voces.
(
s.waitForBoot({
    var width   = 12;
    var steps   = 80;
    var tempo   = 6.0;

    SynthDef(\ca_order, {   // Regla 90 — grave, tonal
        arg midinote = 48, amp = 0.22, pan = 0;
        var sig, env;
        env = EnvGen.kr(Env.perc(0.003, 0.16, amp, -5), doneAction: 2);
        sig = SinOsc.ar(midinote.midicps)
            + (SinOsc.ar(midinote.midicps * 2) * 0.25);
        sig = Pan2.ar(sig * env, pan);
        Out.ar(0, sig);
    }).add;

    SynthDef(\ca_chaos, {   // Regla 30 — agudo, percusivo
        arg midinote = 72, amp = 0.18, pan = 0;
        var sig, env;
        env = EnvGen.kr(Env.perc(0.001, 0.07, amp, -7), doneAction: 2);
        sig = SinOsc.ar(midinote.midicps) * 0.5
            + WhiteNoise.ar(0.5);
        sig = Pan2.ar(sig * env, pan);
        Out.ar(0, sig);
    }).add;

    s.sync;

    var grid90 = ~runCA.(90, width, steps);
    var grid30 = ~runCA.(30, width, steps);

    Routine({
        steps.do({ |step|
            // Regla 90 — izquierda del campo estéreo, notas graves
            grid90[step].do({ |cell, col|
                if(cell == 1) {
                    Synth(\ca_order, [
                        \midinote, 48 + (col * 2),
                        \pan,      col.linlin(0, width-1, -0.85, -0.1),
                        \amp,      0.20
                    ]);
                };
            });

            // Regla 30 — derecha del campo estéreo, notas agudas
            grid30[step].do({ |cell, col|
                if(cell == 1) {
                    Synth(\ca_chaos, [
                        \midinote, 72 + (col * 2),
                        \pan,      col.linlin(0, width-1, 0.1, 0.85),
                        \amp,      0.16
                    ]);
                };
            });

            (1 / tempo).wait;
        });
    }).play;

    "Regla 90 (izquierda) vs Regla 30 (derecha)".postln;
    "Orden vs Caos — misma lógica, comportamiento opuesto".postln;
});
)

// ── MODIFICACIONES ────────────────────────────────────────────────
// 1. ruleNum = 90  → triángulo de Sierpinski, patrón simétrico
// 2. ruleNum = 110 → comportamiento en el borde del caos
// 3. ruleNum = 184 → modela flujo de tráfico vehicular
// 4. tempo = 15    → muy rápido, el patrón se vuelve textura
// 5. width = 32    → más celdas = más polifonía
// 6. Cambia la condición inicial: state[0] = 1 en lugar de state[width/2]
