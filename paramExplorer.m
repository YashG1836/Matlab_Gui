function varargout = paramExplorer(registry)
%PARAMEXPLORER  Interactive explorer for MATLAB simulation functions.
%   paramExplorer opens a window listing the functions registered in
%   functionRegistry.m. Changing an input re-runs the selected function and
%   redraws its plot. Pin keeps a copy of the current plot for comparison.
%   See HOWTO.md.
%
%   paramExplorer(registry) lists the given entries instead of those in
%   functionRegistry.m (used by the tests in tests/). fig = paramExplorer(...)
%   also returns the window.

    appDir = fileparts(mfilename('fullpath'));
    appPaths = addFolders({appDir});
    entryPaths = {};

    if nargin < 1
        try
            registry = functionRegistry();
        catch err
            removeFolders(appPaths);
            error('paramExplorer:registry', 'Could not read functionRegistry.m:\n%s', err.message);
        end
    end
    if ~iscell(registry)
        registry = num2cell(registry);
    end
    if isempty(registry)
        removeFolders(appPaths);
        error('paramExplorer:registry', 'functionRegistry.m does not list any functions.');
    end
    names = cell(1, numel(registry));
    for entryNo = 1:numel(registry)
        names{entryNo} = sprintf('Function %d', entryNo);
        item = registry{entryNo};
        if isstruct(item) && isfield(item, 'name') && ~isempty(item.name)
            names{entryNo} = char(item.name);
        end
    end

    maxPins     = 10;
    entry       = [];
    controls    = struct('kind', {}, 'widget', {}, 'edit', {}, 'spec', {}, 'input', {});
    tuned       = {};
    fixedVals   = {};
    fixedLabels = {};
    pins        = {};
    pinCount    = 0;
    busy        = false;
    pending     = false;
    lastRunOk   = false;
    loopTimer   = [];

    % ------------------------------------------------------------ window
    fig = uifigure('Name', 'Parameter Explorer', 'Position', [60 60 1280 780], 'Visible', 'off');
    fig.DeleteFcn = @(~, ~) onDeleted();

    mainGrid = uigridlayout(fig, [1 2]);
    mainGrid.ColumnWidth = {320, '1x'};
    mainGrid.Padding = [10 10 10 10];
    mainGrid.ColumnSpacing = 12;

    side = uigridlayout(mainGrid, [5 1]);
    side.RowHeight = {18, 26, '1x', 30, 80};
    side.RowSpacing = 8;
    side.Padding = [0 0 0 0];

    uilabel(side, 'Text', 'Function', 'FontWeight', 'bold');
    dropdown = uidropdown(side, 'Items', names, 'ItemsData', 1:numel(names), ...
        'ValueChangedFcn', @(src, ~) selectEntry(src.Value), 'Tag', 'functionList');
    paramHost = uipanel(side, 'BorderType', 'none');

    buttons = uigridlayout(side, [1 3]);
    buttons.Padding = [0 0 0 0];
    buttons.ColumnSpacing = 6;
    runButton = uibutton(buttons, 'Text', 'Run', 'ButtonPushedFcn', @(~, ~) onRun(), 'Tag', 'runButton');
    uibutton(buttons, 'Text', 'Pin', 'ButtonPushedFcn', @(~, ~) onPin(), 'Tag', 'pinButton');
    uibutton(buttons, 'Text', 'Clear', 'ButtonPushedFcn', @(~, ~) onClear(), 'Tag', 'clearButton');

    status = uilabel(side, 'Text', '', 'WordWrap', 'on', 'VerticalAlignment', 'top', 'Tag', 'status');

    plotPanel = uipanel(mainGrid, 'BorderType', 'none');
    plotGrid = uigridlayout(plotPanel, [1 1]);
    plotGrid.ColumnWidth = {'1x'};
    plotGrid.RowHeight = {'1x'};
    plotGrid.Padding = [0 0 0 0];
    plotGrid.RowSpacing = 10;
    plotGrid.Scrollable = 'on';
    live = newRow(plotGrid);
    live.panel.Tag = 'livePlot';
    plotPanel.AutoResizeChildren = 'off';
    plotPanel.SizeChangedFcn = @(~, ~) layoutRows();

    fig.Visible = 'on';
    drawnow;
    selectEntry(1);
    if nargout > 0
        varargout{1} = fig;
    end

    % ========================================================= callbacks
    function selectEntry(idx)
        stopLoop();
        clearPins();
        resetLive();
        entry = [];
        setStatus('');
        removeFolders(entryPaths);
        entryPaths = {};
        try
            e = normalizeEntry(registry{idx}, idx, appDir);
            entryPaths = addFolders(e.folders);
            entry = resolveFunctions(e);
        catch err
            buildControls();
            showError(err);
            return;
        end
        buildControls();
        if strcmp(entry.runMode, 'live')
            runButton.Text = 'Start';
        else
            runButton.Text = 'Run';
        end
        if ~loadFixedInputs()
            return;
        end
        switch entry.runMode
            case 'slider'
                compute();
            case 'button'
                setStatus('Press Run to plot.');
            case 'live'
                setStatus('Press Start to begin the live run.');
        end
    end

    function onRun()
        if isempty(entry)
            selectEntry(dropdown.Value);
            return;
        end
        if strcmp(entry.runMode, 'live')
            if isLooping()
                stopLoop();
                setStatus('Live run stopped.');
            else
                startLoop();
            end
            return;
        end
        if loadFixedInputs()
            compute();
        end
    end

    % Live run: re-run the function every e.interval seconds until Stop.
    function startLoop()
        if ~loadFixedInputs()
            return;
        end
        compute();
        if ~lastRunOk
            return;
        end
        loopTimer = timer('ExecutionMode', 'fixedSpacing', 'Period', entry.interval, ...
            'BusyMode', 'drop', 'TimerFcn', @(~, ~) onTick(), 'StopFcn', @(t, ~) deleteTimer(t));
        runButton.Text = 'Stop';
        start(loopTimer);
        showRunning();
    end

    function onTick()
        if ~isvalid(fig) || isempty(entry)
            stopLoop();
            return;
        end
        try
            ok = loadFixedInputs();
            if ok
                compute();
                ok = lastRunOk;
            end
        catch err
            showError(err);
            ok = false;
        end
        if ok
            showRunning();
        else
            stopLoop();
            status.Text = [status.Text ' Live run stopped.'];
        end
    end

    function stopLoop()
        if ~isempty(loopTimer) && isvalid(loopTimer)
            stop(loopTimer);
        end
        loopTimer = [];
        if isvalid(runButton) && ~isempty(entry) && strcmp(entry.runMode, 'live')
            runButton.Text = 'Start';
        end
    end

    function tf = isLooping()
        tf = ~isempty(loopTimer) && isvalid(loopTimer) && strcmp(loopTimer.Running, 'on');
    end

    function showRunning()
        setStatus(sprintf('Live run: updated at %s, every %g s. Press Stop to end.', ...
            char(datetime('now', 'Format', 'HH:mm:ss')), entry.interval));
    end

    function onSliding(k, v)
        v = snapValue(v, controls(k).spec);
        tuned{controls(k).input} = v;
        controls(k).edit.Value = v;
        valueChanged();
    end

    function onSliderSet(k, v)
        v = snapValue(v, controls(k).spec);
        tuned{controls(k).input} = v;
        controls(k).widget.Value = v;
        controls(k).edit.Value = v;
        valueChanged();
    end

    function onTyped(k, v)
        v = typedValue(v, controls(k).spec);
        tuned{controls(k).input} = v;
        controls(k).widget.Value = v;
        controls(k).edit.Value = v;
        valueChanged();
    end

    function onChosen(k, optionNo)
        tuned{controls(k).input} = controls(k).spec.options{optionNo};
        valueChanged();
    end

    function valueChanged()
        if isempty(entry)
            return;
        end
        switch entry.runMode
            case 'slider'
                compute();
            case 'button'
                setStatus('Press Run to update the plot.');
            case 'live'
                if ~isLooping()
                    setStatus('Press Start to begin the live run.');
                end
        end
    end

    function onPin()
        if isempty(entry) || ~live.ok
            setStatus('Nothing to pin yet.');
            return;
        end
        if numel(pins) >= maxPins
            setStatus(sprintf('At most %d pinned plots. Press Clear to start again.', maxPins));
            return;
        end
        pinCount = pinCount + 1;
        row = newRow(plotGrid);
        row.panel.Tag = 'pinnedPlot';
        row.label = live.label;
        row.header.Text = headerText(sprintf('Pinned %d', pinCount), live.label);
        copyGraphics(get(live.holder, 'Children'), row.holder);
        copyAnnotations(live.holder, row.holder);
        row.axes = sortedAxes(row.holder);
        row.lims = live.lims;
        row.ok = true;
        pins = [{row}, pins];
        layoutRows();
        matchLimits();
        setStatus('');
    end

    function onClear()
        clearPins();
        matchLimits();
        setStatus('');
    end

    function onDeleted()
        % Runs whenever the window is deleted, however it is closed.
        if ~isempty(loopTimer) && isvalid(loopTimer)
            stop(loopTimer);
        end
        removeFolders(entryPaths);
        removeFolders(appPaths);
    end

    % ============================================================ helpers
    function buildControls()
        delete(get(paramHost, 'Children'));
        controls = struct('kind', {}, 'widget', {}, 'edit', {}, 'spec', {}, 'input', {});
        tuned = {};
        fixedVals = {};
        fixedLabels = {};
        if isempty(entry)
            return;
        end

        inputs = entry.inputs;
        heights = {};
        for i = 1:numel(inputs)
            if strcmp(inputs{i}.kind, 'slider')
                heights = [heights, {22, 40}]; %#ok<AGROW>
            elseif strcmp(inputs{i}.kind, 'choice')
                heights = [heights, {24}]; %#ok<AGROW>
            else
                heights = [heights, {22}]; %#ok<AGROW>
            end
        end
        g = uigridlayout(paramHost, [max(numel(heights), 1) 2]);
        g.ColumnWidth = {'1x', 120};
        if ~isempty(heights)
            g.RowHeight = heights;
        end
        g.RowSpacing = 4;
        g.Padding = [0 0 6 0];
        g.Scrollable = 'on';

        tuned = cell(1, numel(inputs));
        fixedLabels = cell(1, numel(inputs));
        r = 0;
        for i = 1:numel(inputs)
            s = inputs{i};
            r = r + 1;
            switch s.kind
                case 'slider'
                    k = numel(controls) + 1;
                    lbl = uilabel(g, 'Text', sliderTitle(s), 'FontWeight', 'bold');
                    lbl.Layout.Row = r;
                    lbl.Layout.Column = 1;
                    ed = uieditfield(g, 'numeric', 'Limits', [s.min s.max], 'Value', s.default, ...
                        'ValueDisplayFormat', '%.6g');
                    ed.Layout.Row = r;
                    ed.Layout.Column = 2;
                    ed.ValueChangedFcn = @(src, ~) onTyped(k, src.Value);
                    ed.Tag = ['value:' s.label];
                    r = r + 1;
                    sl = uislider(g, 'Limits', [s.min s.max], 'Value', s.default, ...
                        'MajorTicks', [s.min s.max], ...
                        'MajorTickLabels', {formatNumber(s.min), formatNumber(s.max)}, ...
                        'MinorTicks', []);
                    sl.Layout.Row = r;
                    sl.Layout.Column = [1 2];
                    sl.ValueChangingFcn = @(~, evt) onSliding(k, evt.Value);
                    sl.ValueChangedFcn = @(src, ~) onSliderSet(k, src.Value);
                    sl.Tag = ['slider:' s.label];
                    controls(k) = struct('kind', 'slider', 'widget', sl, 'edit', ed, 'spec', s, 'input', i);
                    tuned{i} = s.default;
                case 'choice'
                    k = numel(controls) + 1;
                    lbl = uilabel(g, 'Text', s.label, 'FontWeight', 'bold');
                    lbl.Layout.Row = r;
                    lbl.Layout.Column = 1;
                    dd = uidropdown(g, 'Items', s.optionText, 'ItemsData', 1:numel(s.options), ...
                        'Value', s.defaultNo);
                    dd.Layout.Row = r;
                    dd.Layout.Column = 2;
                    dd.ValueChangedFcn = @(src, ~) onChosen(k, src.Value);
                    dd.Tag = ['choice:' s.label];
                    controls(k) = struct('kind', 'choice', 'widget', dd, 'edit', [], 'spec', s, 'input', i);
                    tuned{i} = s.options{s.defaultNo};
                otherwise
                    info = uilabel(g, 'Text', s.label, 'FontColor', [0.45 0.45 0.45], ...
                        'Tooltip', s.source, 'Tag', ['fixed:' s.label]);
                    info.Layout.Row = r;
                    info.Layout.Column = [1 2];
                    fixedLabels{i} = info;
            end
        end
    end

    function ok = loadFixedInputs()
        ok = true;
        fixedVals = cell(1, numel(entry.inputs));
        for i = 1:numel(entry.inputs)
            s = entry.inputs{i};
            if isTuned(s)
                continue;
            end
            try
                [fixedVals{i}, source] = fixedValue(s, entry.folders, appDir);
            catch err
                fixedLabels{i}.Text = sprintf('%s: not loaded', s.label);
                fixedLabels{i}.FontColor = [0.75 0.1 0.1];
                showError(err);
                ok = false;
                return;
            end
            fixedLabels{i}.Text = sprintf('%s: %s (%s)', s.label, describeValue(fixedVals{i}), source);
            fixedLabels{i}.FontColor = [0.45 0.45 0.45];
        end
    end

    function compute()
        if isempty(entry)
            return;
        end
        if busy
            pending = true;
            return;
        end
        busy = true;
        pending = true;
        while pending && isvalid(fig)
            pending = false;
            try
                renderLive();
            catch err
                showError(err);
            end
        end
        busy = false;
    end

    function renderLive()
        lastRunOk = false;
        e = entry;
        args = fixedVals;
        for i = e.tunedIdx
            args{i} = tuned{i};
        end
        label = runLabel();
        runFolder = '';
        if ~isempty(e.folders)
            runFolder = e.folders{1};
        end
        try
            nFigures = captureInto(@() drawEntry(e, args), runFolder, live.holder);
        catch err
            if contains(err.message, 'Not enough input arguments')
                err = MException(err.identifier, '%s Check that e.inputs lists every input of %s, in order.', ...
                    err.message, func2str(e.simFcn));
            end
            showError(err, e.name);
            return;
        end
        live.axes = sortedAxes(live.holder);
        live.lims = axesLimits(live.axes);
        live.label = label;
        live.ok = true;
        live.header.Text = headerText('Live', label);
        matchLimits();
        setStatus('');
        if e.isScript
            setStatus(sprintf('%s is a script: it runs as written, with no inputs to tune.', func2str(e.simFcn)));
        elseif nFigures > 1
            setStatus(sprintf('The plot function opened %d figures; only the last one is shown.', nFigures));
        end
        lastRunOk = true;
        drawnow limitrate;
    end

    function txt = runLabel()
        parts = {};
        for i = entry.tunedIdx
            s = entry.inputs{i};
            if strcmp(s.kind, 'slider')
                parts{end + 1} = strtrim(sprintf('%s = %s %s', s.label, formatNumber(tuned{i}), s.unit)); %#ok<AGROW>
            else
                parts{end + 1} = sprintf('%s = %s', s.label, optionText(tuned{i})); %#ok<AGROW>
            end
        end
        txt = strjoin(parts, ',   ');
    end

    function matchLimits()
        rows = pins;
        if live.ok
            rows = [{live}, rows];
        end
        if isempty(rows)
            return;
        end
        counts = cellfun(@(r) numel(r.axes), rows);
        if counts(1) == 0 || any(counts ~= counts(1))
            return;
        end
        for a = 1:counts(1)
            xl = [Inf -Inf];
            yl = [Inf -Inf];
            usable = true;
            for r = 1:numel(rows)
                if numel(rows{r}.lims) < a || isempty(rows{r}.lims{a})
                    usable = false;
                    break;
                end
                L = rows{r}.lims{a};
                xl = [min(xl(1), L.x(1)), max(xl(2), L.x(2))];
                yl = [min(yl(1), L.y(1)), max(yl(2), L.y(2))];
            end
            if ~usable || xl(1) >= xl(2) || yl(1) >= yl(2)
                continue;
            end
            for r = 1:numel(rows)
                try
                    set(rows{r}.axes(a), 'XLim', xl, 'YLim', yl);
                catch
                end
            end
        end
    end

    function layoutRows()
        n = 1 + numel(pins);
        if n == 1
            plotGrid.RowHeight = {'1x'};
        else
            h = plotPanel.Position(4);
            rowHeight = max(300, floor((h - plotGrid.RowSpacing) / 2));
            plotGrid.RowHeight = repmat({rowHeight}, 1, n);
        end
        live.panel.Layout.Row = 1;
        for i = 1:numel(pins)
            pins{i}.panel.Layout.Row = i + 1;
        end
    end

    function clearPins()
        for i = 1:numel(pins)
            if ishghandle(pins{i}.panel)
                delete(pins{i}.panel);
            end
        end
        pins = {};
        pinCount = 0;
        layoutRows();
    end

    function resetLive()
        delete([get(live.holder, 'Children'); annotationPanes(live.holder)]);
        live.header.Text = '';
        live.axes = [];
        live.lims = {};
        live.label = '';
        live.ok = false;
    end

    function setStatus(msg)
        if ~isvalid(status)
            return;
        end
        status.Text = msg;
        status.FontColor = [0.4 0.4 0.4];
    end

    function showError(err, context)
        if isa(err, 'MException')
            msg = err.message;
            if ~startsWith(err.identifier, 'paramExplorer:')
                fprintf(2, '%s\n', err.getReport('extended', 'hyperlinks', 'off'));
            end
        else
            msg = err;
        end
        if nargin > 1 && ~isempty(context)
            msg = sprintf('%s: %s', context, msg);
        end
        if ~isvalid(status)
            return;
        end
        status.Text = msg;
        status.FontColor = [0.85 0.2 0.2];
    end
end

% ======================================================================
% Local functions
% ======================================================================

function e = normalizeEntry(raw, idx, appDir)
% Check one registry entry and fill in optional fields.
    if ~isstruct(raw) || ~isscalar(raw)
        configError('Entry %d in functionRegistry.m must be a struct (start it with e = struct();).', idx);
    end
    e.name = sprintf('Function %d', idx);
    if isfield(raw, 'name') && ~isempty(raw.name)
        e.name = char(raw.name);
    end
    e.folders = resolveFolders(fieldOr(raw, 'folder', {}), appDir, e.name);

    e.simulate = fieldOr(raw, 'simulate', []);
    if isempty(e.simulate)
        configError('"%s": e.simulate is missing (the name of the function that computes the results).', e.name);
    end
    e.plot = fieldOr(raw, 'plot', []);

    inputs = fieldOr(raw, 'inputs', {});
    if isstruct(inputs)
        inputs = num2cell(inputs);
    end
    if ~iscell(inputs)
        configError('"%s": e.inputs must be a list such as { slider(...), fromFile(...) }.', e.name);
    end
    inputs = inputs(:)';
    for i = 1:numel(inputs)
        inputs{i} = checkInput(inputs{i}, i, e.name);
    end
    e.inputs = inputs;

    % How the function is run. e.liveUpdate (true/false) is the older way of
    % choosing between 'slider' and 'button', and still works.
    mode = fieldOr(raw, 'runMode', '');
    if isempty(mode)
        if logical(fieldOr(raw, 'liveUpdate', true))
            mode = 'slider';
        else
            mode = 'button';
        end
    end
    if ~(ischar(mode) || isstring(mode)) || ~any(strcmpi(mode, {'slider', 'button', 'live'}))
        configError('"%s": e.runMode must be ''slider'', ''button'' or ''live''.', e.name);
    end
    e.runMode = lower(char(mode));
    e.interval = fieldOr(raw, 'interval', 0.5);
    if ~(isnumeric(e.interval) && isscalar(e.interval) && isfinite(e.interval) && e.interval >= 0.001)
        configError('"%s": e.interval must be a number of seconds, at least 0.001.', e.name);
    end
    e.interval = round(double(e.interval) * 1000) / 1000;

    e.plotArgs = fieldOr(raw, 'plotArgs', []);
    e.numOutputs = fieldOr(raw, 'numOutputs', []);
end

function s = checkInput(s, i, name)
    if ~isstruct(s) || ~isfield(s, 'kind')
        configError(['"%s": input %d is not recognised. Use slider(...), choice(...), fromFile(...), ' ...
            'fromWorkspace(...) or constant(...).'], name, i);
    end
    switch s.kind
        case 'slider'
            nums = {s.min, s.max, s.default, s.step};
            if ~all(cellfun(@(v) isnumeric(v) && isscalar(v) && isreal(v) && isfinite(v), nums))
                configError('"%s": slider "%s" needs numeric min, max, default and step.', name, s.label);
            end
            if s.min >= s.max
                configError('"%s": slider "%s" has min (%g) not smaller than max (%g).', name, s.label, s.min, s.max);
            end
            if s.step <= 0
                configError('"%s": slider "%s" needs a step greater than 0.', name, s.label);
            end
            if s.default < s.min || s.default > s.max
                configError('"%s": slider "%s" has default %g outside [%g, %g].', ...
                    name, s.label, s.default, s.min, s.max);
            end
            s.isInteger = all(mod([s.min, s.step], 1) == 0);
            s.default = snapValue(s.default, s);
        case 'choice'
            opts = s.options;
            if isstring(opts)
                opts = cellstr(opts);
            elseif ~iscell(opts)
                opts = num2cell(opts);
            end
            if isempty(opts)
                configError('"%s": choice "%s" has no options.', name, s.label);
            end
            s.options = opts(:)';
            s.optionText = cellfun(@optionText, s.options, 'UniformOutput', false);
            if isempty(s.default)
                s.defaultNo = 1;
            else
                s.defaultNo = find(cellfun(@(o) isequal(o, s.default), s.options), 1);
                if isempty(s.defaultNo)
                    configError('"%s": choice "%s" has a default that is not one of its options.', name, s.label);
                end
            end
    end
end

function tf = isTuned(s)
    tf = any(strcmp(s.kind, {'slider', 'choice'}));
end

function e = resolveFunctions(e)
% Turn function names into handles (after the folders are on the path) and
% work out how the simulate outputs are passed to the plot function.
    e.simFcn = toFunction(e.simulate, 'simulate', e.name);
    hasPlot = ~isempty(e.plot);
    e.isScript = isScriptFile(e.simFcn);
    if e.isScript && (~isempty(e.inputs) || hasPlot)
        configError(['"%s": %s is a script, so it cannot take inputs or pass results to e.plot. ' ...
            'Turn it into a function (HOWTO.md, recipe 4.11), or list no inputs and set e.plot = ''''.'], ...
            e.name, func2str(e.simFcn));
    end
    e.plotFcn = [];
    if hasPlot
        e.plotFcn = toFunction(e.plot, 'plot', e.name);
    end

    nSpec = numel(e.inputs);
    simName = func2str(e.simFcn);
    nIn = safeNargin(e.simFcn);
    if nIn >= 0 && nSpec > nIn
        configError('"%s": %s takes %d input(s), but e.inputs lists %d. List one item per input, in order.', ...
            e.name, simName, nIn, nSpec);
    end
    e.tunedIdx = find(cellfun(@isTuned, e.inputs));

    e.nOut = 0;
    e.nPass = 0;
    e.extraIdx = [];
    if ~hasPlot
        return;
    end

    if ~isempty(e.numOutputs)
        nOut = e.numOutputs;
    else
        nOut = safeNargout(e.simFcn);
        if nOut < 0
            nOut = max(1, -nOut - 1);
        end
    end
    if nOut < 1
        configError(['"%s": %s returns no outputs, so there is nothing to pass to the plot function. ' ...
            'If %s draws the figure itself, set e.plot = ''''.'], e.name, simName, simName);
    end

    pIn = safeNargin(e.plotFcn);
    if pIn >= 0
        named = pIn;
        nPass = min(nOut, pIn);
    else
        named = -pIn - 1;
        nPass = nOut;
    end
    if ~isempty(e.plotArgs)
        extraIdx = e.plotArgs(:)';
        if any(extraIdx < 1 | extraIdx > nSpec | mod(extraIdx, 1) ~= 0)
            configError('"%s": e.plotArgs must list input numbers between 1 and %d.', e.name, nSpec);
        end
    else
        extra = max(0, named - nOut);
        extraIdx = e.tunedIdx(1:min(extra, numel(e.tunedIdx)));
    end
    e.nOut = nOut;
    e.nPass = nPass;
    e.extraIdx = extraIdx;
end

function drawEntry(e, args)
% Run the simulate function, then the plot function, exactly as written.
    if isempty(e.plotFcn)
        feval(e.simFcn, args{:});
        return;
    end
    outs = cell(1, e.nOut);
    [outs{:}] = feval(e.simFcn, args{:});
    plotIn = [outs(1:e.nPass), args(e.extraIdx)];
    feval(e.plotFcn, plotIn{:});
end

function nFigures = captureInto(drawFn, runFolder, holder)
% Call drawFn with figures hidden and runFolder as the current folder, then
% copy the figure it drew into holder and delete every figure it created.
% nFigures is the number of figures the code drew in.
    root = groot;
    prevVisible = get(root, 'DefaultFigureVisible');
    prevCurrent = get(root, 'CurrentFigure');
    prevDir = pwd;
    before = findall(root, 'Type', 'figure');
    set(root, 'DefaultFigureVisible', 'off');
    scratch = figure('Visible', 'off');
    source = [];
    failure = [];
    try
        if ~isempty(runFolder)
            cd(runFolder);
        end
        drawFn();
        source = get(root, 'CurrentFigure');
    catch failure
    end
    cd(prevDir);
    set(root, 'DefaultFigureVisible', prevVisible);

    if isempty(failure)
        try
            if isempty(source) || ~ishghandle(source)
                source = scratch;
            end
            copyFigure(source, holder);
            copyAnnotations(source, holder);
        catch failure
        end
    end

    after = findall(root, 'Type', 'figure');
    created = after(~ismember(after, before));
    drawn = created(ishghandle(created) & created ~= scratch);
    nFigures = sum(arrayfun(@(f) ~isempty(get(f, 'Children')), drawn));
    delete(created(ishghandle(created)));
    if ~isempty(prevCurrent) && ishghandle(prevCurrent)
        set(root, 'CurrentFigure', prevCurrent);
    end
    if ~isempty(failure)
        rethrow(failure);
    end
end

function copyFigure(source, holder)
% Copy the figure's plots into holder. Subplots are placed in a grid that
% matches the original figure, each in its own cell with its title and
% labels, so nothing overlaps.
    kids = get(source, 'Children');
    types = {};
    if ~isempty(kids)
        types = arrayfun(@(h) lower(get(h, 'Type')), kids, 'UniformOutput', false);
        keep = ~ismember(types, {'uimenu', 'uicontextmenu', 'uitoolbar', 'uicontrol', 'uitable'});
        kids = kids(keep);
        types = types(keep);
    end
    if isempty(kids)
        error('paramExplorer:emptyPlot', 'The plot function did not draw anything.');
    end
    isAx = ismember(types, {'axes', 'polaraxes'});
    srcAx = kids(isAx);
    cells = gridCells(normalizedPositions(srcAx));

    old = [get(holder, 'Children'); annotationPanes(holder)];
    try
        copies = copyobj(kids, holder);
        newAx = copies(isAx);
    catch firstError
        if isempty(srcAx)
            rethrow(firstError);
        end
        newAx = copyobj(srcAx, holder);
    end
    delete(old);

    if isempty(cells)
        return;
    end
    holderWidth = holderPixelWidth(holder);
    for i = 1:numel(newAx)
        try
            set(newAx(i), 'Units', 'normalized', 'OuterPosition', cells(i, :));
            set(newAx(i), 'PositionConstraint', 'outerposition');
        catch
        end
        if holderWidth > 0
            fitFont = max(8, floor(cells(i, 3) * holderWidth / 45));
            if get(newAx(i), 'FontSize') > fitFont
                set(newAx(i), 'FontSize', fitFont);
            end
        end
    end
end

function P = normalizedPositions(ax)
    P = zeros(numel(ax), 4);
    for i = 1:numel(ax)
        units = get(ax(i), 'Units');
        set(ax(i), 'Units', 'normalized');
        P(i, :) = get(ax(i), 'Position');
        set(ax(i), 'Units', units);
    end
end

function cells = gridCells(P)
% Grid cell [x y w h] (normalized) for each subplot, from the subplots'
% positions in the original figure. Subplots spanning several cells keep
% their span. Returns [] when axes overlap (e.g. an inset), so the
% original layout is kept.
    n = size(P, 1);
    cells = [];
    if n == 0
        return;
    end
    pad = [0.004 0.008];
    if n == 1
        cells = [pad, 1 - 2 * pad];
        return;
    end
    area = P(:, 3) .* P(:, 4);
    for i = 1:n - 1
        for j = i + 1:n
            ow = min(P(i, 1) + P(i, 3), P(j, 1) + P(j, 3)) - max(P(i, 1), P(j, 1));
            oh = min(P(i, 2) + P(i, 4), P(j, 2) + P(j, 4)) - max(P(i, 2), P(j, 2));
            if ow > 0 && oh > 0 && ow * oh > 0.05 * min(area(i), area(j))
                return;
            end
        end
    end
    tol = 0.02;
    lefts = clusterValues(P(:, 1), tol);
    tops = sort(clusterValues(P(:, 2) + P(:, 4), tol), 'descend');
    nc = numel(lefts);
    nr = numel(tops);
    cells = zeros(n, 4);
    for i = 1:n
        c1 = find(abs(lefts - P(i, 1)) <= tol, 1);
        c2 = max(c1, sum(lefts < P(i, 1) + P(i, 3) - tol));
        r1 = find(abs(tops - (P(i, 2) + P(i, 4))) <= tol, 1);
        r2 = max(r1, sum(tops > P(i, 2) + tol));
        cells(i, :) = [(c1 - 1) / nc, 1 - r2 / nr, (c2 - c1 + 1) / nc, (r2 - r1 + 1) / nr];
    end
    cells = [cells(:, 1:2) + pad, cells(:, 3:4) - 2 * pad];
end

function v = clusterValues(x, tol)
    x = sort(x(:))';
    v = x(1);
    for i = 2:numel(x)
        if x(i) - v(end) > tol
            v(end + 1) = x(i); %#ok<AGROW>
        end
    end
end

function w = holderPixelWidth(holder)
    w = 0;
    try
        pos = get(holder, 'Position');
        if strcmp(get(holder, 'Units'), 'pixels')
            w = pos(3);
        end
    catch
    end
end

function panes = annotationPanes(parent)
% Figure-level annotations (text boxes, arrows) live in a hidden layer.
    kids = allchild(parent);
    panes = kids(arrayfun(@(h) isa(h, 'matlab.graphics.shape.internal.AnnotationPane'), kids));
end

function copyAnnotations(source, target)
% Copy figure-level annotations too, where this MATLAB release allows it.
    panes = annotationPanes(source);
    for i = 1:numel(panes)
        if ~isempty(allchild(panes(i)))
            try
                copyobj(panes(i), target);
            catch
            end
        end
    end
end

function copyGraphics(kids, target)
% Copy axes together with their legends and colorbars; fall back to the
% axes alone if some object cannot be copied.
    try
        copyobj(kids, target);
    catch firstError
        ax = findobj(kids, 'flat', 'Type', 'axes');
        if isempty(ax)
            rethrow(firstError);
        end
        copyobj(ax, target);
    end
end

function row = newRow(parent)
    row.panel = uipanel(parent, 'BorderType', 'line');
    row.panel.Layout.Row = 1;
    row.panel.Layout.Column = 1;
    g = uigridlayout(row.panel, [2 1]);
    g.RowHeight = {20, '1x'};
    g.RowSpacing = 2;
    g.Padding = [8 4 8 4];
    row.header = uilabel(g, 'Text', '', 'FontWeight', 'bold', 'Tag', 'header');
    row.holder = uipanel(g, 'BorderType', 'none');
    row.axes = [];
    row.lims = {};
    row.label = '';
    row.ok = false;
end

function ax = sortedAxes(holder)
% Axes ordered top-to-bottom, then left-to-right, so the same subplot lines
% up across the live and pinned plots.
    ax = findobj(holder, 'Type', 'axes');
    if numel(ax) < 2
        return;
    end
    key = zeros(numel(ax), 2);
    for i = 1:numel(ax)
        p = get(ax(i), 'Position');
        key(i, :) = [-round(p(2) * 100), p(1)];
    end
    [~, order] = sortrows(key);
    ax = ax(order);
end

function lims = axesLimits(ax)
    lims = cell(1, numel(ax));
    for i = 1:numel(ax)
        try
            x = double(get(ax(i), 'XLim'));
            y = double(get(ax(i), 'YLim'));
            if all(isfinite([x y]))
                lims{i} = struct('x', x, 'y', y);
            end
        catch
        end
    end
end

function [v, source] = fixedValue(s, folders, appDir)
% Value of a fixed input, and a short note of where it came from.
    switch s.kind
        case 'constant'
            v = s.value;
            source = 'fixed';
        case 'workspace'
            if evalin('base', sprintf('exist(''%s'', ''var'')', s.variable))
                v = evalin('base', s.variable);
                source = 'workspace';
            elseif ~isempty(s.file)
                v = loadFromFile(findDataFile(s.file, folders, appDir), s.variable, s.file);
                [~, name, ext] = fileparts(s.file);
                source = [name ext];
            else
                configError(['Variable "%s" is not in the MATLAB workspace. Create or load it first ' ...
                    '(for example, double-click its .mat file), then press Run.'], s.variable);
            end
        case 'file'
            v = loadFromFile(findDataFile(s.file, folders, appDir), s.variable, s.file);
            [~, name, ext] = fileparts(s.file);
            source = [name ext];
        otherwise
            configError('Unknown input type "%s".', s.kind);
    end
end

function v = loadFromFile(file, variable, shownName)
    data = load(file);
    if ~isstruct(data)
        v = data;
        return;
    end
    vars = fieldnames(data);
    [~, base] = fileparts(file);
    if ~isempty(variable)
        if ~isfield(data, variable)
            configError('%s has no variable "%s". It contains: %s.', file, variable, strjoin(vars, ', '));
        end
        v = data.(variable);
    elseif isscalar(vars)
        v = data.(vars{1});
    elseif isfield(data, base)
        v = data.(base);
    else
        configError('%s contains several variables (%s). Choose one: fromFile(''%s'', ''name'').', ...
            file, strjoin(vars, ', '), shownName);
    end
end

function file = findDataFile(name, folders, appDir)
    name = expandHome(char(name));
    if isAbsolutePath(name)
        if isfile(name)
            file = name;
            return;
        end
    else
        candidates = [cellfun(@(f) fullfile(f, name), folders, 'UniformOutput', false), {fullfile(appDir, name)}];
        for i = 1:numel(candidates)
            if isfile(candidates{i})
                file = candidates{i};
                return;
            end
        end
        file = which(name);
        if ~isempty(file)
            return;
        end
    end
    configError('Data file not found: %s. Put it in e.folder or give its full path.', name);
end

function folders = resolveFolders(f, appDir, name)
    if isstring(f)
        f = cellstr(f);
    end
    if ischar(f)
        f = strsplit(f, pathsep);
    end
    if ~iscell(f)
        configError('"%s": e.folder must be a folder path, or a list of folder paths.', name);
    end
    folders = {};
    for i = 1:numel(f)
        p = expandHome(strtrim(char(f{i})));
        if isempty(p)
            continue;
        end
        if ispc
            p = strrep(p, '/', '\');
        end
        if ~isAbsolutePath(p)
            p = fullfile(appDir, p);
        end
        if numel(p) > 3
            p = regexprep(p, '[\\/]+$', '');
        end
        if ~isfolder(p)
            configError('"%s": folder not found: %s', name, p);
        end
        folders{end + 1} = p; %#ok<AGROW>
    end
end

function f = toFunction(spec, field, entryName)
    if isa(spec, 'function_handle')
        f = spec;
        return;
    end
    if isstring(spec)
        spec = char(spec);
    end
    if ~ischar(spec)
        configError('"%s": e.%s must be a function name such as ''myFunction''.', entryName, field);
    end
    fname = regexprep(strtrim(spec), '\.m$', '');
    if any(fname == '/' | fname == '\')
        [~, fname] = fileparts(fname);
    end
    if isempty(which(fname))
        configError(['"%s": cannot find %s.m (e.%s). Check the name, and that e.folder points to ' ...
            'the folder that contains it.'], entryName, fname, field);
    end
    f = str2func(fname);
end

function added = addFolders(folders)
% Add folders to the top of the MATLAB path; return only those that were
% not already on it, so they can be removed again later.
    added = {};
    current = strsplit(path, pathsep);
    for i = numel(folders):-1:1
        if ~isOnPath(folders{i}, current)
            addpath(folders{i});
            added{end + 1} = folders{i}; %#ok<AGROW>
        end
    end
end

function removeFolders(folders)
    for i = 1:numel(folders)
        try
            rmpath(folders{i});
        catch
        end
    end
end

function tf = isOnPath(folder, current)
    clean = @(p) regexprep(p, '[\\/]+$', '');
    current = cellfun(clean, current, 'UniformOutput', false);
    if ispc
        tf = any(strcmpi(current, clean(folder)));
    else
        tf = any(strcmp(current, clean(folder)));
    end
end

function tf = isAbsolutePath(p)
    tf = ~isempty(regexp(p, '^([A-Za-z]:[\\/]|[\\/])', 'once'));
end

function p = expandHome(p)
    if startsWith(p, '~')
        p = [char(getenv('HOME')), p(2:end)];
    end
end

function v = fieldOr(s, name, default)
    if isfield(s, name)
        v = s.(name);
    else
        v = default;
    end
end

function tf = isScriptFile(f)
% True if f is a script (a .m file without a function line).
    tf = false;
    try
        nargin(f);
    catch err
        tf = contains(err.message, 'script', 'IgnoreCase', true);
    end
end

function n = safeNargin(f)
    try
        n = nargin(f);
    catch
        n = -1;
    end
end

function n = safeNargout(f)
    try
        n = nargout(f);
    catch
        n = -1;
    end
end

function v = snapValue(v, s)
    v = s.min + round((v - s.min) / s.step) * s.step;
    v = min(max(v, s.min), s.max);
    if s.isInteger
        v = round(v);
    else
        v = round(v * 1e10) / 1e10;
    end
end

function v = typedValue(v, s)
    v = min(max(v, s.min), s.max);
    if s.isInteger
        v = round(v);
    end
end

function txt = sliderTitle(s)
    txt = s.label;
    if ~isempty(s.unit)
        txt = sprintf('%s (%s)', s.label, s.unit);
    end
end

function txt = headerText(tag, label)
    txt = tag;
    if ~isempty(label)
        txt = sprintf('%s   |   %s', tag, label);
    end
end

function txt = formatNumber(v)
    txt = sprintf('%.6g', v);
end

function txt = optionText(v)
    if ischar(v)
        txt = v;
    elseif isstring(v) && isscalar(v)
        txt = char(v);
    elseif islogical(v) && isscalar(v)
        names = {'false', 'true'};
        txt = names{v + 1};
    elseif isnumeric(v) && isscalar(v)
        txt = formatNumber(v);
    else
        txt = describeValue(v);
    end
end

function txt = describeValue(v)
    dims = strjoin(arrayfun(@num2str, size(v), 'UniformOutput', false), 'x');
    cls = class(v);
    if isnumeric(v) && ~isreal(v)
        cls = ['complex ' cls];
    end
    txt = sprintf('%s %s', dims, cls);
end

function deleteTimer(t)
    if isvalid(t)
        delete(t);
    end
end

function configError(fmt, varargin)
    error('paramExplorer:config', fmt, varargin{:});
end
