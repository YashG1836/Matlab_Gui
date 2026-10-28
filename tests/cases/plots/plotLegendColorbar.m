function plotLegendColorbar(x, y)
%PLOTLEGENDCOLORBAR  A plot with a legend, and an image with a colorbar.
    figure;
    subplot(1, 2, 1);
    plot(x, y);
    hold on;
    plot(x, -y);
    hold off;
    legend('y', '-y');
    title('Legend');
    subplot(1, 2, 2);
    imagesc(peaks(40));
    colorbar;
    title('Colorbar');
end
