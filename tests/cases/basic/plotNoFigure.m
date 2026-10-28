function plotNoFigure(y)
%PLOTNOFIGURE  Plots without calling figure() first.
    plot(y, 'LineWidth', 1.2);
    grid on;
    title('Drawn without calling figure');
end
