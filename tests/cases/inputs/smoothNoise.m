function y = smoothNoise(useSmoothing, level)
%SMOOTHNOISE  Random noise, smoothed when useSmoothing is true.
    y = level * randn(1, 300);
    if useSmoothing
        y = movmean(y, 15);
    end
end
