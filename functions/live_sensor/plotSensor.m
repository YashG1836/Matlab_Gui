function plotSensor(t, y)
%PLOTSENSOR  Latest sensor readings over time, and how they are spread.

    figure('Name', 'Live sensor');

    subplot(2, 1, 1);
    plot(t, y, 'LineWidth', 1);
    grid on;
    xlabel('Time before now (s)');
    ylabel('Reading');
    title(sprintf('Sensor readings (latest %.2f)', y(end)));

    subplot(2, 1, 2);
    histogram(y, 30);
    grid on;
    xlabel('Reading');
    ylabel('Count');
    title('Spread of the readings');
end
