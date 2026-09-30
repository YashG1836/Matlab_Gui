function plotOFDMRangingResults(rangingErrors, snr_dB, bandwidthMHz)
    % PLOTTING FUNCTION: Generates the CDF and histogram for OFDM ranging errors.
    % Inputs:
    %   rangingErrors - Output array from simulateOFDMRanging
    %   snr_dB        - Signal-to-Noise Ratio used in simulation
    %   bandwidthMHz  - Receive bandwidth used in the simulation

    figure('Name', 'OFDM Ranging Error Analysis', 'Color', 'w', 'Position', [100, 100, 900, 400]);

    % Plot 1: Empirical CDF of Ranging Error
    % (computed manually + stairs() here instead of cdfplot(), which needs
    % the Statistics and Machine Learning Toolbox -- same stairstep curve,
    % no toolbox required)
    subplot(1, 2, 1);
    sortedAbsErr = sort(abs(rangingErrors));
    empiricalCdf = (1:numel(sortedAbsErr)) / numel(sortedAbsErr);
    stairs(sortedAbsErr, empiricalCdf);
    title(sprintf('CDF (BW = %d MHz, SNR = %d dB)', bandwidthMHz, snr_dB));
    xlabel('Ranging Error (meters)');
    ylabel('Cumulative Probability');
    grid on;
    xlim([0,10]);
    ylim([0,1]);

    % Plot 2: Histogram of Ranging Error
    subplot(1, 2, 2);
    histogram(abs(rangingErrors), 'Normalization', 'pdf', 'FaceColor', '#0072BD', 'FaceAlpha', 0.6);
    title(sprintf('Error Distribution (BW = %d MHz, SNR = %d dB)', bandwidthMHz, snr_dB));
    xlabel('Ranging Error (meters)');
    ylabel('Probability Density');
    grid on;
    xlim([0,50]);

end
