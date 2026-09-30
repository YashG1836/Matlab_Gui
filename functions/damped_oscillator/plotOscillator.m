function plotOscillator(t, x, v, dampingRatio, naturalFreqHz)
%PLOTOSCILLATOR  Response over time, phase portrait and spectrum.

    wn = 2 * pi * naturalFreqHz;
    figure('Name', 'Damped oscillator');

    subplot(2, 2, [1 2]);
    plot(t, x, 'LineWidth', 1.4);
    hold on;
    plot(t, v / wn, '--', 'LineWidth', 1);
    hold off;
    grid on;
    xlabel('Time (s)');
    ylabel('Displacement');
    title(sprintf('Response (\\zeta = %.2f, f_n = %.1f Hz)', dampingRatio, naturalFreqHz));
    legend('Displacement x', 'Velocity v / \omega_n', 'Location', 'northeast');

    subplot(2, 2, 3);
    plot(x, v / wn, 'LineWidth', 1.2);
    grid on;
    axis equal;
    xlabel('x');
    ylabel('v / \omega_n');
    title('Phase portrait');

    subplot(2, 2, 4);
    n = numel(x);
    fs = 1 / (t(2) - t(1));
    f = (0:n - 1)' * fs / n;
    X = abs(fft(x - mean(x))) / n;
    keep = f <= max(2, 3 * naturalFreqHz);
    plot(f(keep), X(keep), 'LineWidth', 1.2);
    grid on;
    xlabel('Frequency (Hz)');
    ylabel('|X(f)|');
    title('Spectrum');
end
