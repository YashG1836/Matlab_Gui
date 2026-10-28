function y = shapeWave(shape, freq)
%SHAPEWAVE  A sine, square or triangle wave, chosen by text.
    t = linspace(0, 1, 400);
    switch shape
        case 'sine'
            y = sin(2 * pi * freq * t);
        case 'square'
            y = sign(sin(2 * pi * freq * t));
        case 'triangle'
            y = 2 * abs(2 * mod(freq * t, 1) - 1) - 1;
        otherwise
            error('Unknown shape "%s".', shape);
    end
end
