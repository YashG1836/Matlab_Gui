function plotTextBox(x, y)
%PLOTTEXTBOX  A figure-level annotation text box.
    figure;
    plot(x, y);
    annotation('textbox', [0.6 0.75 0.25 0.1], 'String', 'Note box');
end
