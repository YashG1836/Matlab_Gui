function compare_plots()
%COMPARE_PLOTS  Run two example functions the usual way, without the GUI.
%   compare_plots opens one OFDM ranging plot and one noisy constellation
%   plot, each in its own figure window, using the same starting values as
%   paramExplorer. Each run is what you would otherwise type by hand:
%   choose values, call the simulate function, call the plot function.

    root = fileparts(mfilename('fullpath'));
    folders = fullfile(root, 'functions', {'ofdm_ranging', 'noisy_data'});
    addpath(folders{:});
    restorePath = onCleanup(@() rmpath(folders{:}));

    fprintf('\nOFDM ranging:\n');
    fprintf('  rangingErrors = simulateOFDMRanging(15, 100, 500);\n');
    fprintf('  plotOFDMRangingResults(rangingErrors, 15, 100);\n');
    rangingErrors = simulateOFDMRanging(15, 100, 500);
    plotOFDMRangingResults(rangingErrors, 15, 100);

    fprintf('\nNoisy constellation:\n');
    fprintf('  load(''raw_data.mat'')\n');
    fprintf('  [est, gt] = noisy_data(raw_data, 15, 0);\n');
    fprintf('  plot_noisy_data(est, gt);\n\n');
    data = load(fullfile(root, 'functions', 'noisy_data', 'raw_data.mat'));
    [est, gt] = noisy_data(data.raw_data, 15, 0);
    plot_noisy_data(est, gt);
end
