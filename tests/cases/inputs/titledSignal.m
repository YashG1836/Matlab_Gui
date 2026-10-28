function titledSignal(titleText, freq)
%TITLEDSIGNAL  Plots a sine; the title is a fixed string input.
    t = linspace(0, 1, 200);
    figure;
    plot(t, sin(2 * pi * freq * t), 'LineWidth', 1.2);
    grid on;
    title(titleText);
end
