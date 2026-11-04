function runDemo()
%RUNDEMO  Plays the 1-minute presentation demo by itself in the MATLAB desktop.
%   Start a screen recording of the MATLAB window first (Mac: Cmd+Shift+5),
%   then type runDemo. Commands are typed into the Command Window one letter
%   at a time and then run, so the recording looks like someone using MATLAB:
%     1. without the GUI: enter the project folder, run the OFDM functions
%        by hand twice (two figure windows)
%     2. open functionRegistry.m at the OFDM entry
%     3. paramExplorer: change SNR and Bandwidth, Pin, Run-button mode, live mode
%   Trim the first seconds of the recording (where runDemo is typed) in
%   PowerPoint: click the video, Playback > Trim Video.

    root   = fileparts(fileparts(mfilename('fullpath')));
    parent = fileparts(root);
    [~, projectName] = fileparts(root);

    close all force;
    cd(parent);
    clc;
    focus();
    wait(2);

    % ---- 1. Without the GUI ----------------------------------------------
    say(sprintf('cd %s', projectName));             cd(root);
    wait(0.6);
    say('cd functions/ofdm_ranging');               cd(fullfile(root, 'functions', 'ofdm_ranging'));
    say('ls');                                      ls;
    wait(1.2);
    say('e = simulateOFDMRanging(15, 100, 500);');  e = simulateOFDMRanging(15, 100, 500);
    say('plotOFDMRangingResults(e, 15, 100)');      plotOFDMRangingResults(e, 15, 100);
    place(gcf, [80 380 820 400]);
    wait(2.5);
    focus();
    say('e = simulateOFDMRanging(25, 100, 500);');  e = simulateOFDMRanging(25, 100, 500);
    say('plotOFDMRangingResults(e, 25, 100)');      plotOFDMRangingResults(e, 25, 100);
    place(gcf, [260 260 820 400]);
    wait(3);

    % ---- 2. The registry: the only file we edit ------------------------------
    focus();
    say('close all');                               close all;
    say('cd ../..');                                cd(root);
    say('edit functionRegistry.m');
    try
        doc = matlab.desktop.editor.openDocument(fullfile(root, 'functionRegistry.m'));
        line = find(contains(splitlines(doc.Text), "e.name     = 'OFDM ranging'"), 1);
        if ~isempty(line)
            doc.goToLine(line + 10);    % scroll so the whole entry is in view
            doc.goToLine(line - 1);
        end
    catch
        try
            edit(fullfile(root, 'functionRegistry.m'));
        catch
        end
    end
    wait(3);

    % ---- 3. The GUI -------------------------------------------------------
    focus();
    say('paramExplorer');
    fig = paramExplorer();
    fig.Position = [120 90 1180 700];
    drawnow; wait(1.5);
    tc   = matlab.uitest.TestCase.forInteractiveUse;
    list = findall(fig, 'Tag', 'functionList');
    run  = findall(fig, 'Tag', 'runButton');
    pin  = findall(fig, 'Tag', 'pinButton');
    slider = @(label) control(fig, ['slider:' label]);
    value  = @(label) control(fig, ['value:' label]);

    slide(tc, slider('SNR'), 15, 6, 3);             % drag SNR down slowly
    wait(1);
    typeIn(tc, value('Bandwidth'), 250);               % type an exact value
    wait(1.5);

    pressBtn(tc, pin);                                  % keep this run
    wait(1);
    slide(tc, slider('SNR'), 6, 20, 3);
    wait(1);
    pressBtn(tc, pin);                                  % and this one
    wait(2);

    pick(tc, list, 'Damped oscillator (Run button)');
    wait(1.5);
    slide(tc, slider('Damping ratio'), 0.1, 0.6, 3);  % nothing runs yet
    wait(1.5);
    pressBtn(tc, run);                                  % now it plots
    wait(2);

    pick(tc, list, 'Live sensor');
    wait(1.5);
    pressBtn(tc, run);                                  % Start
    wait(2.5);
    slide(tc, slider('Noise level'), 0.2, 0.7, 2);  % used in the next run
    wait(2.5);
    pressBtn(tc, run);                                  % Stop
    wait(1.5);

    delete(fig);
    evalin('base', 'clear e');
end

function say(cmd)
    % Type a command into the Command Window, one letter at a time.
    fprintf('>> ');
    for c = cmd
        fprintf('%s', c);
        drawnow;
        wait(0.03);
    end
    fprintf('\n');
    drawnow;
    wait(0.3);
end

function slide(tc, sl, from, to, steps)
    % Move a slider in a few steps, so the change can be seen.
    if isempty(sl) || ~isvalid(sl)
        return;
    end
    vals = linspace(from, to, steps + 1);
    for v = vals(2:end)
        try
            tc.drag(sl, sl.Value, v);
        catch
            sl.Value = v;                 % same effect as letting go of the slider
            f = sl.ValueChangedFcn;
            f(sl, []);
        end
        wait(0.4);
    end
end

function place(fig, pos)
    if ~isempty(fig) && isvalid(fig)
        fig.Position = pos;
        drawnow;
    end
end

function focus()
    % Bring the Command Window to the front (only in the MATLAB desktop).
    try
        commandwindow;
    catch
    end
end

function c = control(fig, tag)
    % Find a control by its tag, waiting up to 5 s for it to appear.
    c = [];
    for i = 1:50
        c = findall(fig, 'Tag', tag);
        if ~isempty(c)
            c = c(1);
            return;
        end
        drawnow;
        wait(0.1);
    end
    c = [];
end

function pick(tc, list, name)
    % Choose a function in the list. If the gesture did not take effect,
    % set the choice directly, the same way the list's own callback does.
    try
        tc.choose(list, name);
    catch
    end
    drawnow;
    wait(0.3);
    target = list.ItemsData(strcmp(list.Items, name));
    if ~isequal(list.Value, target)
        list.Value = target;
        f = list.ValueChangedFcn;
        f(list, []);
        drawnow;
    end
end

function typeIn(tc, box, v)
    if isempty(box), return; end
    try
        tc.type(box, v);
    catch
        box.Value = v;
        f = box.ValueChangedFcn;
        f(box, []);
    end
end

function wait(t)
    % pause, but ignore errors from MATLAB's own background tasks. In live
    % mode the plot is replaced every 0.5 s, and MATLAB can still be setting
    % up zoom and pan for a plot that was already replaced.
    t0 = tic;
    while toc(t0) < t
        try
            pause(min(0.05, max(t - toc(t0), 0)));
        catch
        end
    end
end

function pressBtn(tc, b)
    % Press a button; if the gesture is interrupted, do what the button does.
    try
        tc.press(b);
    catch
        try
            f = b.ButtonPushedFcn;
            f(b, []);
        catch
        end
    end
end
