(
s.waitForBoot({

    {
        var freq;

        freq = SinOsc.kr(0.1)
            .range(220, 880);

        SinOsc.ar(freq, 0, 0.15)!2

    }.play;

});
)