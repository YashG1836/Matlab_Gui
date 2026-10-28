function drawSpiral(turns, growth)
%DRAWSPIRAL  Computes and plots in one function (no separate plot function).
    theta = linspace(0, 2 * pi * turns, 500);
    r = growth * theta;
    figure;
    plot(r .* cos(theta), r .* sin(theta), 'LineWidth', 1.2);
    axis equal;
    grid on;
    title(sprintf('Spiral, %g turns', turns));
end
