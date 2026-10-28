function y = sumOfTones(freqs)
%SUMOFTONES  Sum of sine waves; freqs is a vector of frequencies.
    t = linspace(0, 1, 400);
    y = sum(sin(2 * pi * freqs(:) * t), 1);
end
