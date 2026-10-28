function configuredSignal(cfg, freq)
%CONFIGUREDSIGNAL  Plots a sine; sample rate and duration come from a struct.
    t = 0:1 / cfg.fs:cfg.duration;
    figure;
    plot(t, sin(2 * pi * freq * t), 'LineWidth', 1.2);
    grid on;
    title(sprintf('fs = %g Hz, duration = %g s', cfg.fs, cfg.duration));
end
