function [t, x, v] = simulateOscillator(settings, dampingRatio, naturalFreqHz, amplitude, excitation)
%SIMULATEOSCILLATOR  Mass-spring-damper response x'' + 2*z*wn*x' + wn^2*x = f.
%   settings      struct with fields duration (s) and sampleRate (Hz)
%   dampingRatio  z (0 = undamped, 1 = critically damped)
%   naturalFreqHz natural frequency fn (Hz)
%   amplitude     size of the excitation
%   excitation    'release' (start displaced), 'impulse' (start moving)
%                 or 'step' (constant force from t = 0)
%   Returns time t, displacement x and velocity v (column vectors).

    dt = 1 / settings.sampleRate;
    t = (0:dt:settings.duration)';
    wn = 2 * pi * naturalFreqHz;

    switch excitation
        case 'release'
            state = [amplitude; 0];
            force = 0;
        case 'impulse'
            state = [0; amplitude * wn];
            force = 0;
        case 'step'
            state = [0; 0];
            force = amplitude * wn^2;
        otherwise
            error('Unknown excitation "%s".', excitation);
    end

    deriv = @(s) [s(2); force - 2 * dampingRatio * wn * s(2) - wn^2 * s(1)];
    out = zeros(numel(t), 2);
    for k = 1:numel(t)
        out(k, :) = state';
        k1 = deriv(state);
        k2 = deriv(state + dt / 2 * k1);
        k3 = deriv(state + dt / 2 * k2);
        k4 = deriv(state + dt * k3);
        state = state + dt / 6 * (k1 + 2 * k2 + 2 * k3 + k4);
    end
    x = out(:, 1);
    v = out(:, 2);
end
