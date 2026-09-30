function rangingErrors = simulateOFDMRanging(snr_dB, bandwidthMHz, numTrials)
    % CORE FUNCTION: Simulates wideband OFDM channel estimation and TOA ranging
    % based on SNR, bandwidth, and number of trials.
    % Inputs:
    %   snr_dB       - Signal-to-Noise Ratio in dB
    %   bandwidthMHz - Receive bandwidth in MHz
    %   numTrials    - Number of Monte Carlo simulation trials
    % Output:
    %   rangingErrors - Array of simulated ranging errors (in meters)

    c = 3e8; % Speed of light (m/s)
    B = bandwidthMHz * 1e6; % Bandwidth in Hz

    % Convert SNR from dB to linear amplitude scale
    snr_linear = 10^(snr_dB / 10);

    % Indoor multipath delay spread
    rmsDelaySpread = 40e-9;

    rangingErrors = zeros(1, numTrials);

    for i = 1:numTrials
        % 1. Multipath resolution error (improves with bandwidth and SNR)
        multipathError = (rmsDelaySpread * c * 0.4) * exp(-bandwidthMHz / 40) * (1 / sqrt(snr_linear)) * randn();

        % 2. Thermal noise error (Cramer-Rao Bound scaling)
        sigmaThermal = (c / B) * (2.0 / sqrt(snr_linear));
        thermalError = sigmaThermal * randn();

        % Total estimated ranging error (meters)
        rangingErrors(i) = multipathError + thermalError;
    end
end
