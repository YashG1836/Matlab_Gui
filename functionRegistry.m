function registry = functionRegistry()
%FUNCTIONREGISTRY  The functions listed in the Parameter Explorer.
%
%   To add a function, copy one block below, fill it in, save, and run
%   paramExplorer again. Your own .m files are never edited.
%   HOWTO.md explains every field with examples.
%
%   e.name       Name shown in the dropdown.
%   e.folder     Folder with your files, data and helper functions. Full
%                path, or relative to this file. It is added to the MATLAB
%                path and your functions run with it as the current folder.
%                Several folders: {'C:\work\proj', 'C:\work\helpers'}.
%                With all subfolders: genpath('C:\work\proj').
%   e.simulate   Function that computes the results.
%   e.plot       Function that plots them. It receives the outputs of
%                e.simulate. Use '' if e.simulate draws the figure itself.
%   e.inputs     One item per input of e.simulate, in the same order:
%                  slider(label, min, max, default, step, unit)
%                  choice(label, {option1, option2, ...}, default)
%                  fromFile('data.mat')           value loaded from a file
%                  fromFile('data.mat', 'name')   one variable from a file
%                  fromWorkspace('name')          any variable in the workspace:
%                                                 string, struct, object...
%                  fromWorkspace('name', 'data.mat')   same, or from the
%                                                 file when not in the workspace
%                  constant(value)                a fixed value written here
%
%   Optional:
%   e.runMode    = 'slider'   How the plot is updated (default 'slider'):
%                  'slider'   updates while a slider moves
%                  'button'   updates only when Run is pressed (slow functions)
%                  'live'     re-runs repeatedly between Start and Stop, even
%                             without slider changes (e.g. live measurements)
%   e.interval   = 0.5     Seconds between re-runs in 'live' mode.
%   e.plotArgs   = [2 3]   Inputs also passed to e.plot after the outputs.
%                          Normally worked out automatically.
%   e.numOutputs = 2       Outputs of e.simulate. Only needed when
%                          e.simulate is an anonymous function.

    registry = {};

    % ---- OFDM ranging ---------------------------------------------------
    e = struct();
    e.name     = 'OFDM ranging';
    e.folder   = 'functions/ofdm_ranging';
    e.simulate = 'simulateOFDMRanging';
    e.plot     = 'plotOFDMRangingResults';
    e.inputs   = {
        slider('SNR',        0,   30,  15,  1, 'dB')
        slider('Bandwidth',  1,  500, 100,  1, 'MHz')
        slider('Trials',    50, 3000, 500, 50)
    };
    registry{end+1} = e;

    % ---- Noisy constellation --------------------------------------------
    e = struct();
    e.name     = 'Noisy constellation';
    e.folder   = 'functions/noisy_data';
    e.simulate = 'noisy_data';
    e.plot     = 'plot_noisy_data';
    e.inputs   = {
        fromWorkspace('raw_data', 'raw_data.mat')    % workspace first, else the file
        slider('SNR',      0,    30, 15,  1, 'dB')
        slider('CFO', -10000, 10000,  0, 10, 'Hz')
    };
    registry{end+1} = e;

    % ---- Damped oscillator ----------------------------------------------
    e = struct();
    e.name     = 'Damped oscillator';
    e.folder   = 'functions/damped_oscillator';
    e.simulate = 'simulateOscillator';
    e.plot     = 'plotOscillator';
    e.inputs   = {
        constant(struct('duration', 10, 'sampleRate', 200), 'settings')
        slider('Damping ratio',       0, 1.5, 0.1, 0.01)
        slider('Natural frequency', 0.2,   5,   1,  0.1, 'Hz')
        slider('Amplitude',         0.5,   5,   1,  0.1)
        choice('Excitation', {'release', 'impulse', 'step'})
    };
    registry{end+1} = e;

    % ---- Damped oscillator, Run button ----------------------------------
    % The same block as above with one change: it plots only when Run is
    % pressed, as for a slow function.
    e.name     = 'Damped oscillator (Run button)';
    e.runMode  = 'button';
    registry{end+1} = e;

    % ---- Live sensor ----------------------------------------------------
    % Re-runs every 0.5 s between Start and Stop. Each run reads the newest
    % samples, so the plot moves on without any slider changes.
    e = struct();
    e.name     = 'Live sensor';
    e.folder   = 'functions/live_sensor';
    e.simulate = 'readSensor';
    e.plot     = 'plotSensor';
    e.runMode  = 'live';
    e.interval = 0.5;
    e.inputs   = {
        slider('Frequency',   0.1,  2, 0.5,  0.1, 'Hz')
        slider('Noise level',   0,  1, 0.2, 0.05)
        slider('Window',        2, 20,  10,    1, 's')
    };
    registry{end+1} = e;
end

% ======================================================================
% Input types used in e.inputs (no need to edit below this line)
% ======================================================================

function s = slider(label, minValue, maxValue, defaultValue, step, unit)
%SLIDER  A tunable number. default, step and unit are optional.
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
%CHOICE  A value picked from a list: text, numbers or true/false.
%   choice('Mode', {'fast', 'exact'})   choice('Use filter', {true, false})
%   default is optional (the first option otherwise).
    if nargin < 3
        default = [];
    end
    s.kind = 'choice';
    s.label = char(label);
    s.options = options;
    s.default = default;
    s.source = '';
end

function s = fromFile(file, variable) %#ok<DEFNU>
%FROMFILE  A fixed input loaded from a .mat file (searched in e.folder).
%   Without a variable name, the file's only variable is used, or the one
%   with the same name as the file.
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
%FROMWORKSPACE  A fixed input taken from the MATLAB workspace: any variable,
%   e.g. a string, a struct or an object of your own class.
%   fromWorkspace('name', 'data.mat') loads it from data.mat instead when
%   it is not in the workspace.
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
%CONSTANT  A fixed input given directly: a number, text, struct or object.
%   The optional label is the name shown in the window.
    if nargin < 2
        label = 'constant';
    end
    s.kind = 'constant';
    s.value = value;
    s.label = char(label);
    s.source = 'Fixed value from functionRegistry.m';
end
