function [est, gt] = noisy_data(raw_data, SNR, CFO)
    % CFO: 1-1000 Hz
    fs = 10e3;

    gt = unique(raw_data);
    SNR_lin = 10^(SNR/10);
    signalPower = mean(raw_data(:).^2);
    noisePower = signalPower / SNR_lin;
    noise = sqrt(noisePower) * (randn(size(raw_data)) + 1i*randn(size(raw_data)));
    est = raw_data.*exp(1i*2*pi*CFO*(0:length(noise)-1).'/fs) + noise;
end