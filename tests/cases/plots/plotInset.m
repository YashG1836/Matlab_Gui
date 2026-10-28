function plotInset(x, y)
%PLOTINSET  A small inset axes placed on top of the main axes on purpose.
    figure;
    main = axes('Position', [0.1 0.1 0.85 0.8]);
    plot(main, x, y);
    title(main, 'Main');
    inset = axes('Position', [0.6 0.6 0.3 0.25]);
    plot(inset, x(1:50), y(1:50));
    title(inset, 'Zoom');
end
