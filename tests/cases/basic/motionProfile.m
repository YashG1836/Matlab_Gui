function [t, x, v] = motionProfile(accel, duration)
%MOTIONPROFILE  Constant acceleration from rest. Three outputs.
    t = linspace(0, duration, 200)';
    v = accel * t;
    x = 0.5 * accel * t.^2;
end
