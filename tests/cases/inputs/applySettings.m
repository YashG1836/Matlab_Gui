function y = applySettings(settings, freq)
%APPLYSETTINGS  Sine with gain and offset taken from a fixed struct.
    y = settings.gain * sin(2 * pi * freq * linspace(0, 1, 201)) + settings.offset;
end
