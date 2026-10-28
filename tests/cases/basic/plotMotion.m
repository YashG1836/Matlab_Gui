function plotMotion(t, x, v)
%PLOTMOTION  Position and velocity, two subplots. Takes three outputs.
    figure;
    subplot(2, 1, 1);
    plot(t, x, 'LineWidth', 1.2);
    grid on;
    title('Position');
    subplot(2, 1, 2);
    plot(t, v, 'LineWidth', 1.2);
    grid on;
    title('Velocity');
end
