function reg = testRegistry(ids)
%TESTREGISTRY  The sample functions used by the tests, as registry entries.
%   paramExplorer(testRegistry) opens every test case in the window, to try
%   them by hand. testRegistry('S01') returns only the entry whose name
%   starts with S01, and testRegistry({'S01', 'S02'}) several of them.
%   Entries are written exactly like those in functionRegistry.m.

    here = fileparts(mfilename('fullpath'));
    c = @(varargin) fullfile(here, 'cases', varargin{:});

    freq  = slider('Frequency', 1, 10, 3, 1, 'Hz');
    amp   = slider('Amplitude', 0.5, 5, 1.5, 0.5);
    gain  = slider('Gain', 0.5, 3, 1, 0.5);
    noise = slider('Noise', 0, 1, 0.2, 0.1);
    inputs = {c('inputs'), c('basic')};      % input cases use plotSignal from basic/
    errors = {c('errors'), c('basic')};
    reg = {};

    % ---- S: kinds of function ---------------------------------------------
    reg{end+1} = entry('S01 One output, plot takes only it', c('basic'), 'sineWave', 'plotSignal', {freq, amp});
    reg{end+1} = entry('S02 Plot also gets the tuned values', c('basic'), 'sineWave', 'plotSignalTitled', {freq, amp});
    reg{end+1} = entry('S03 Several outputs', c('basic'), 'motionProfile', 'plotMotion', ...
        {slider('Acceleration', 0.5, 5, 1, 0.5, 'm/s^2'), slider('Duration', 1, 10, 5, 1, 's')});
    reg{end+1} = entry('S04 One function computes and plots', c('basic'), 'drawSpiral', '', ...
        {slider('Turns', 1, 10, 3, 1), slider('Growth', 0.1, 2, 0.5, 0.1)});
    reg{end+1} = entry('S05 Plot drawn without figure()', c('basic'), 'sineWave', 'plotNoFigure', {freq, amp});

    % ---- I: input types ---------------------------------------------------
    reg{end+1} = entry('I01 Option list, text', inputs, 'shapeWave', 'plotSignal', ...
        {choice('Shape', {'sine', 'square', 'triangle'}, 'square'), freq});
    reg{end+1} = entry('I02 Option list, true/false', inputs, 'smoothNoise', 'plotSignal', ...
        {choice('Smooth', {true, false}), slider('Level', 0.1, 2, 1, 0.1)});
    reg{end+1} = entry('I03 Option list of preset vectors', inputs, 'sumOfTones', 'plotSignal', ...
        {choice('Tones', {[1 2], [1 3 5], [2 4 6 8]})});
    reg{end+1} = entry('I04 Workspace: string', c('inputs'), 'titledSignal', '', {fromWorkspace('tcTitle'), freq});
    reg{end+1} = entry('I05 Workspace: struct', c('inputs'), 'configuredSignal', '', {fromWorkspace('tcConfig'), freq});
    reg{end+1} = entry('I06 Workspace: custom class object', c('inputs'), 'modemPlot', '', ...
        {fromWorkspace('tcModem'), slider('SNR', 0, 30, 20, 1, 'dB')});
    reg{end+1} = entry('I07 Workspace, or file if not there', inputs, 'scaleSamples', 'plotSignal', ...
        {fromWorkspace('tcBaseline', 'baseline.mat'), gain});
    reg{end+1} = entry('I08 Fixed value written in the registry', inputs, 'applySettings', 'plotSignal', ...
        {constant(struct('gain', 2, 'offset', 1), 'settings'), freq});

    % ---- G: kinds of plot -------------------------------------------------
    reg{end+1} = entry('G01 Subplot grid with a spanning subplot', c('plots'), 'testData', 'plotGridLayout', {freq, noise});
    reg{end+1} = entry('G02 tiledlayout', c('plots'), 'testData', 'plotTiled', {freq, noise});
    reg{end+1} = entry('G03 Legend and colorbar', c('plots'), 'testData', 'plotLegendColorbar', {freq, noise});
    reg{end+1} = entry('G04 Logarithmic axis', c('plots'), 'berCurves', 'plotBer', ...
        {slider('Max SNR', 4, 12, 10, 1, 'dB')});
    reg{end+1} = entry('G05 Polar axes', c('plots'), 'testData', 'plotPolar', {freq, noise});
    reg{end+1} = entry('G06 Inset axes on top of the main axes', c('plots'), 'testData', 'plotInset', {freq, noise});

    % ---- D: folders ------------------------------------------------------
    reg{end+1} = entry('D01 Folder with subfolders (genpath)', genpath(c('external', 'myProject')), ...
        'runModel', 'plotModel', {gain});
    reg{end+1} = entry('D03 Several folders', {c('external', 'myProject'), c('external', 'myProject', 'helpers'), ...
        c('external', 'otherProject')}, 'runModel', 'plotModelBars', {gain});

    % ---- E: mistakes and failing code ------------------------------------
    reg{end+1} = entry('E01 More inputs listed than the function has', c('basic'), 'sineWave', 'plotSignal', ...
        {freq, amp, gain});
    reg{end+1} = entry('E02 Folder not found', c('doesNotExist'), 'sineWave', 'plotSignal', {freq, amp});
    reg{end+1} = entry('E03 Function not found', c('basic'), 'noSuchFunction', 'plotSignal', {freq, amp});
    e = entry('E04 Unknown run mode', c('basic'), 'sineWave', 'plotSignal', {freq, amp});
    e.runMode = 'loop';
    reg{end+1} = e;
    reg{end+1} = entry('E05 Workspace variable missing', inputs, 'scaleSamples', 'plotSignal', ...
        {fromWorkspace('tcMissingVariable'), gain});
    reg{end+1} = entry('E06 Fewer inputs listed than needed', c('basic'), 'sineWave', 'plotSignal', {freq});
    reg{end+1} = entry('E07 Function fails at some values', errors, 'failingGain', 'plotSignal', ...
        {slider('Gain', 0, 10, 8, 1)});
    reg{end+1} = entry('E08 Script instead of a function', c('errors'), 'scriptNotFunction', '', {});

    % ---- L: known limitations --------------------------------------------
    reg{end+1} = entry('L01 Plot opens two figures', {c('plots'), c('limits')}, 'testData', 'plotTwoFigures', {freq, noise});
    reg{end+1} = entry('L02 Figure title (sgtitle)', {c('plots'), c('limits')}, 'testData', 'plotSuperTitle', {freq, noise});
    reg{end+1} = entry('L03 Annotation text box', {c('plots'), c('limits')}, 'testData', 'plotTextBox', {freq, noise});
    reg{end+1} = entry('L04 Function from a toolbox (cdfplot)', {c('plots'), c('limits')}, 'testData', 'plotCdf', {freq, noise});

    % ---- T: cases used by several tests ----------------------------------
    reg{end+1} = entry('T01 Workspace: numeric array', inputs, 'scaleSamples', 'plotSignal', ...
        {fromWorkspace('tcSamples'), gain});
    reg{end+1} = entry('T02 Workspace: handle object', inputs, 'countedSignal', 'plotSignal', ...
        {fromWorkspace('tcCounter'), freq});
    e = entry('T03 Live, level read from the workspace', {c('runmodes'), c('basic')}, 'liveLevel', 'plotSignal', ...
        {fromWorkspace('tcLevel'), freq});
    e.runMode = 'live';
    e.interval = 0.3;
    reg{end+1} = e;
    e = entry('T04 Live, measurement that fails', {c('runmodes'), c('basic')}, 'liveFailing', 'plotSignal', ...
        {fromWorkspace('tcFail'), slider('Scale', 1, 5, 1, 1)});
    e.runMode = 'live';
    e.interval = 0.3;
    reg{end+1} = e;

    if nargin > 0
        ids = cellstr(ids);
        prefixes = cellfun(@(s) [s ' '], ids, 'UniformOutput', false);
        keep = cellfun(@(r) any(startsWith(r.name, prefixes)), reg);
        reg = reg(keep);
        if isempty(reg)
            error('testRegistry: no test case named %s.', strjoin(ids, ', '));
        end
    end
end

function e = entry(name, folder, simulate, plotFcn, inputs)
    e = struct();
    e.name = name;
    e.folder = folder;
    e.simulate = simulate;
    e.plot = plotFcn;
    e.inputs = inputs;
end

% ======================================================================
% Input types, the same as at the bottom of functionRegistry.m
% ======================================================================

function s = slider(label, minValue, maxValue, defaultValue, step, unit)
    if nargin < 4 || isempty(defaultValue)
        defaultValue = (minValue + maxValue) / 2;
    end
    if nargin < 5 || isempty(step)
        step = (maxValue - minValue) / 100;
    end
    if nargin < 6
        unit = '';
    end
    s.kind = 'slider';
    s.label = char(label);
    s.min = minValue;
    s.max = maxValue;
    s.default = defaultValue;
    s.step = step;
    s.unit = char(unit);
    s.source = '';
end

function s = choice(label, options, default)
    if nargin < 3
        default = [];
    end
    s.kind = 'choice';
    s.label = char(label);
    s.options = options;
    s.default = default;
    s.source = '';
end

function s = fromFile(file, variable)
    if nargin < 2
        variable = '';
    end
    [~, base] = fileparts(char(file));
    s.kind = 'file';
    s.file = char(file);
    s.variable = char(variable);
    s.label = base;
    if ~isempty(s.variable)
        s.label = s.variable;
    end
    s.source = sprintf('Loaded from %s', s.file);
end

function s = fromWorkspace(variable, file)
    if ~isvarname(variable)
        error('fromWorkspace: "%s" is not a valid variable name.', variable);
    end
    if nargin < 2
        file = '';
    end
    s.kind = 'workspace';
    s.variable = char(variable);
    s.file = char(file);
    s.label = s.variable;
    s.source = 'Taken from the MATLAB workspace';
    if ~isempty(s.file)
        s.source = sprintf('Taken from the MATLAB workspace, or loaded from %s if not there', s.file);
    end
end

function s = constant(value, label)
    if nargin < 2
        label = 'constant';
    end
    s.kind = 'constant';
    s.value = value;
    s.label = char(label);
    s.source = 'Fixed value from functionRegistry.m';
end
