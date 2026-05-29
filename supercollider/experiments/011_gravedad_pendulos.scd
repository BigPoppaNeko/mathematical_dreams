// ═══════════════════════════════════════════════════════════════════
// Mathematical Dreams — Experimento 011
// GRAVEDAD: "La Ola de los Péndulos"
// ═══════════════════════════════════════════════════════════════════
//
// El experimento de la ola de péndulos (Harvard Natural Sciences):
// N péndulos con longitudes cuidadosamente elegidas para que,
// durante un período T, el péndulo k completa exactamente k oscilaciones.
//
// Longitud del péndulo k:  L_k = g · T² / (4π² · k²)
// Frecuencia:              f_k = k / T
//
// Al inicio (t=0): todos los péndulos están en fase (apuntando juntos).
// Con el tiempo: los péndulos se desincronizar creando patrones viajeros.
// En t=T/2: estado de máxima complejidad (patrón giratorio).
// En t=T: todos vuelven a la sincronía perfecta.
//
// SONIFICACIÓN:
//   Cada péndulo k oscila a frecuencia f_k.
//   Cuando el péndulo k está en el extremo derecho → nota aguda.
//   Cuando está en el extremo izquierdo → nota grave.
//   Panning = posición angular del péndulo.
//
// QUÉ ESCUCHAR:
//   0–10 s:  todos los péndulos suenan juntos (sincronía)
//   10–20 s: los ritmos se disocian (polirritmos emergentes)
//   20–30 s: patterns ondulantes (la "ola" sonora)
//   En t=T:  retorno a la sincronía inicial
//
// MATEMÁTICA:
//   L(k) = g/(4π²) · (T/k)²    →  L ∝ 1/k²
//   f(k) = k/T                  →  f ∝ k
//   El período de retorno T es el mcm de todos los períodos individuales
//   (cuando T/k son todos enteros ← T elegido para esto)
// ═══════════════════════════════════════════════════════════════════

// ── VERSIÓN BÁSICA ────────────────────────────────────────────────
(
s.waitForBoot({

    // PARÁMETROS
    var numPendulums = 12;     // cuántos péndulos (prueba: 6, 16, 20)
    var cycleTime    = 30;     // T en segundos: tiempo de retorno (prueba: 20, 60)
    var loNote       = 48;     // MIDI más grave (prueba: 36, 55)
    var noteRange    = 24;     // rango en semitonos (prueba: 12, 36)
    var trigFreq     = 20;     // Hz de actualización del motor

    // El péndulo k completa k oscilaciones en cycleTime segundos
    // Frecuencia de oscilación: f_k = k / cycleTime
    var pendulumFreqs = Array.series(numPendulums, 1, 1)
        .collect({ |k| k / cycleTime });

    SynthDef(\pendulum_tone, {
        arg freq = 440, amp = 0.15, pan = 0, decay = 0.12;
        var sig, env;
        env = EnvGen.kr(Env.perc(0.003, decay, amp, -5), doneAction: 2);
        sig = SinOsc.ar(freq) + (SinOsc.ar(freq * 2) * 0.15);
        sig = Pan2.ar(sig * env, pan);
        Out.ar(0, sig);
    }).add;

    s.sync;

    ("Ola de Péndulos — " ++ numPendulums ++ " péndulos").postln;
    ("Período de retorno: " ++ cycleTime ++ " segundos").postln;

    Routine({
        var phases  = Array.fill(numPendulums, 0.0);
        var prevPos = Array.fill(numPendulums, 1.0);   // posición anterior
        var dt      = 1 / trigFreq;

        (cycleTime * trigFreq).asInteger.do({ |step|
            var t = step * dt;

            numPendulums.do({ |k|
                var freq   = pendulumFreqs[k];
                var pos    = sin(2pi * freq * t);  // posición del péndulo
                var prevP  = prevPos[k];

                // Detectar cruce por el extremo derecho (máximo positivo)
                if(pos > 0.9 and: { prevP <= 0.9 }) {
                    var noteOffset = k.linlin(0, numPendulums-1, 0, noteRange).round;
                    var pan        = pos * 0.85;
                    Synth(\pendulum_tone, [
                        \freq,  (loNote + noteOffset).midicps,
                        \amp,   0.18,
                        \pan,   pan,
                        \decay, 0.1
                    ]);
                };

                // Detectar cruce por el extremo izquierdo (mínimo)
                if(pos < -0.9 and: { prevP >= -0.9 }) {
                    var noteOffset = k.linlin(0, numPendulums-1, 0, noteRange).round;
                    Synth(\pendulum_tone, [
                        \freq,  (loNote + noteOffset - 5).midicps,
                        \amp,   0.12,
                        \pan,   pos * 0.85,
                        \decay, 0.1
                    ]);
                };

                prevPos[k] = pos;
            });

            dt.wait;
        });

        "Ciclo completo — los péndulos han vuelto al inicio.".postln;
    }).play;
});
)

// ── VERSIÓN EXTENDIDA — Motor de péndulos continuo ────────────────
// Péndulos tocando continuamente.
// La fase de cada péndulo modula también el timbre (filtro).
// El sonido tiene textura cambiante: cuando los péndulos se alinean
// escuchas un "golpe" de energía; cuando están dispersos, textura.
(
s.waitForBoot({
    var numPendulums = 16;
    var cycleTime    = 45;
    var trigFreq     = 30;
    var pendulumFreqs = Array.series(numPendulums, 1, 1)
        .collect({ |k| k / cycleTime });

    SynthDef(\pendulum_rich, {
        arg freq = 440, amp = 0.12, pan = 0, bright = 0.5;
        var sig, env, cutoff;
        env    = EnvGen.kr(Env.perc(0.002, 0.15, amp, -5), doneAction: 2);
        cutoff = freq * (1 + (bright * 8));  // timbre cambia con bright
        sig    = SinOsc.ar(freq)
               + (Saw.ar(freq * 2) * 0.1 * bright)
               + (SinOsc.ar(freq * 3) * 0.05);
        sig    = LPF.ar(sig, cutoff);
        sig    = Pan2.ar(sig * env, pan);
        Out.ar(0, sig);
    }).add;

    s.sync;

    Routine({
        var prevPos  = Array.fill(numPendulums, 1.0);
        var dt       = 1 / trigFreq;
        var running  = true;

        ("Péndulos continuos — " ++ numPendulums ++ " péndulos").postln;
        ("Ciclo: " ++ cycleTime ++ " s → escucha el retorno a la sincronía").postln;

        (cycleTime * 2 * trigFreq).asInteger.do({ |step|
            var t = step * dt;

            numPendulums.do({ |k|
                var f     = pendulumFreqs[k];
                var pos   = sin(2pi * f * t);
                var prevP = prevPos[k];

                if(pos > 0.85 and: { prevP <= 0.85 }) {
                    var bright = k / (numPendulums - 1);
                    Synth(\pendulum_rich, [
                        \freq,   (48 + (k * 2)).midicps,
                        \amp,    0.15 - (k * 0.005),
                        \pan,    k.linlin(0, numPendulums-1, -0.9, 0.9),
                        \bright, bright
                    ]);
                };

                prevPos[k] = pos;
            });

            dt.wait;
        });
    }).play;
});
)

// ── MODIFICACIONES ────────────────────────────────────────────────
// 1. numPendulums = 6  → escuchas cada péndulo individualmente
// 2. cycleTime = 20    → más rápido, el retorno ocurre antes
// 3. noteRange = 36    → 3 octavas de rango
// 4. trigFreq = 10     → actualizaciones menos frecuentes
// 5. Cambia el umbral 0.9 → 0.7 para escuchar más eventos por ciclo
