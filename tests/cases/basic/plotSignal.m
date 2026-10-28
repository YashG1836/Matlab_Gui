function plotSignal(y)
%PLOTSIGNAL  Plot a signal. Takes only the simulate output.
    figure;
    plot(y, 'LineWidth', 1.2);
    grid on;
    xlabel('Sample');
    ylabel('Value');
    title('Signal');
end
