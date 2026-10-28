function plotPolar(x, y)
%PLOTPOLAR  A polar plot (polaraxes instead of normal axes).
    figure;
    polarplot(2 * pi * x, 1.5 + 0.5 * y);
    title('Polar');
end
