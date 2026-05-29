(
SynthDef(\dreamTone, {

    |freq = 440, amp = 0.1|

    var sig;

    sig = SinOsc.ar(freq);

    sig = sig * amp;

    Out.ar(0, sig ! 2);

}).add;
)

(
OSCdef(
    \dreamToneReceiver,

    {|msg|

        Synth(
            \dreamTone,
            [
                \freq, msg[1],
                \amp, msg[2]
            ]
        );

    },

    '/md/test'
);
)