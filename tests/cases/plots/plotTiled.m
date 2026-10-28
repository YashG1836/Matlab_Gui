function plotTiled(x, y)
%PLOTTILED  Four tiles made with tiledlayout and nexttile.
    figure;
    tiledlayout(2, 2);
    nexttile;
    plot(x, y);
    title('Tile 1');
    nexttile;
    plot(x, abs(y));
    title('Tile 2');
    nexttile;
    plot(x, cumsum(y));
    title('Tile 3');
    nexttile;
    histogram(y, 20);
    title('Tile 4');
end
