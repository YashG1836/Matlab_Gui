function [x, y] = runModel(gain)
%RUNMODEL  Like code in a separate project: uses a helper in a subfolder
%   and loads data by a relative path, from its own folder.
    data = load(fullfile('data', 'baseline.mat'));
    x = data.x;
    y = scaleData(data.y, gain);
end
