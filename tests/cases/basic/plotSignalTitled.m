function plotSignalTitled(y, freq, amp)
%PLOTSIGNALTITLED  Plot a signal; the tuned values are used only in the title.
    figure;
    plot(y, 'LineWidth', 1.2);
    grid on;
    title(sprintf('f = %g Hz, A = %g', freq, amp));
end
