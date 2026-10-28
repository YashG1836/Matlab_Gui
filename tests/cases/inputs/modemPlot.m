function modemPlot(modem, snr)
%MODEMPLOT  Noisy symbols from a TestModem object, plotted directly.
    p = points(modem);
    symbols = p(randi(numel(p), 300, 1));
    noise = sqrt(mean(abs(p).^2) / 10^(snr / 10) / 2) * (randn(300, 1) + 1i * randn(300, 1));
    rx = symbols + noise;
    figure;
    scatter(real(rx), imag(rx), 12, 'filled');
    axis equal;
    grid on;
    title(sprintf('%d-point constellation', modem.Order));
end
