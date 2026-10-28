function y = countedSignal(counter, freq)
%COUNTEDSIGNAL  Increments the counter (a handle object) on every call.
    counter.Count = counter.Count + 1;
    y = sin(2 * pi * freq * linspace(0, 1, 200));
end
