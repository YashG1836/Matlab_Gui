function [t, y] = readSensor(frequencyHz, noiseLevel, windowSeconds)
%READSENSOR  Simulated live measurement: the last few seconds of a sensor.
%   frequencyHz    frequency of the measured signal (Hz)
%   noiseLevel     standard deviation of the measurement noise
%   windowSeconds  how many seconds of readings to return
%   Returns t, the time before now in seconds (-windowSeconds to 0), and
%   the readings y (column vectors). The readings depend on the clock, so
%   every call returns newer ones, even with the same inputs.

    sampleRate = 100;                                   % readings per second
    nowSeconds = posixtime(datetime('now'));
    t = (-windowSeconds:1 / sampleRate:0)';
    y = sin(2 * pi * frequencyHz * (nowSeconds + t)) + noiseLevel * randn(size(t));
end
