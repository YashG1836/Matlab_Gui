function plotTwoFigures(x, y)
%PLOTTWOFIGURES  Opens two figure windows.
    figure;
    plot(x, y);
    title('First figure');
    figure;
    bar(abs(y(1:10)));
    title('Second figure');
end
