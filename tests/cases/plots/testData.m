function [x, y] = testData(freq, noise)
%TESTDATA  A noisy sine, shared by the plot-type tests. Two outputs.
    x = linspace(0, 1, 300);
    y = sin(2 * pi * freq * x) + noise * randn(size(x));
end
