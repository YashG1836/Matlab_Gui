function y = liveLevel(level, freq)
%LIVELEVEL  A signal around a level that is read from the workspace.
    t = linspace(0, 1, 200);
    y = level + 0.1 * sin(2 * pi * freq * t + 2 * pi * rand);
end
