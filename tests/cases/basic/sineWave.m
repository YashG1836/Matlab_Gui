function y = sineWave(freq, amp)
%SINEWAVE  One second of a sine wave (200 samples). One output.
    t = linspace(0, 1, 200);
    y = amp * sin(2 * pi * freq * t);
end
