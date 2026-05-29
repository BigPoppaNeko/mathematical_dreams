(
OSCdef(
    \dreamTest,
    {|msg, time, addr, recvPort|

        "MENSAJE RECIBIDO".postln;
        msg.postln;

    },
    '/md/test'
);
)

NetAddr.langPort.postln;