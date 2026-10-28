function plotGridLayout(x, y)
%PLOTGRIDLAYOUT  Three subplots, the top one spanning the full width.
    figure;
    subplot(2, 2, [1 2]);
    plot(x, y);
    grid on;
    title('Signal (spans two cells)');
    subplot(2, 2, 3);
    histogram(y, 20);
    title('Histogram');
    subplot(2, 2, 4);
    plot(x(2:end), diff(y));
    grid on;
    title('Difference');
end
