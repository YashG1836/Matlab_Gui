function plotSuperTitle(x, y)
%PLOTSUPERTITLE  Two subplots with a figure-level title (sgtitle).
    figure;
    subplot(1, 2, 1);
    plot(x, y);
    subplot(1, 2, 2);
    plot(x, -y);
    sgtitle('Overall title');
end
