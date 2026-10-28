function y = failingGain(gain)
%FAILINGGAIN  Fails with its own error message when gain is above 5.
    if gain > 5
        error('testcase:gain', 'Gain above 5 is not supported.');
    end
    y = gain * sin(2 * pi * linspace(0, 1, 200));
end
