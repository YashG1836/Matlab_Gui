classdef Phase1Tests < ExplorerTestCase
%PHASE1TESTS  Test Phase 1: does every feature work, for many kinds of function?
%   Each test opens the real window, uses it like a user (drag, type,
%   choose, press) and checks what it shows. What each test proves is listed
%   in testCatalogue.m. Run all tests with runTestPhase(1).

    % ================================================ W: window and controls
    methods (Test)
        function W01_dragSlider(tc)
            app = tc.openExample('Damped oscillator');
            sl = tc.control(app, 'slider', 'Damping ratio');
            ed = tc.control(app, 'value', 'Damping ratio');
            before = tc.firstAxes(app);
            tc.drag(sl, 0.1, 0.8);
            drawnow;
            hdr = tc.headerOf(app.live);
            redrawn = ~isvalid(before);
            tc.shot(app, 'W01');
            tc.record('W01', sprintf('slider %.3g, box %.3g, header "%s", redrawn %d', ...
                sl.Value, ed.Value, hdr, redrawn), ...
                abs(sl.Value - ed.Value) < 1e-9 && ed.Value > 0.5 && redrawn && ...
                contains(hdr, sprintf('Damping ratio = %.6g', ed.Value)));
        end

        function W02_typeValue(tc)
            app = tc.openExample('Damped oscillator');
            sl = tc.control(app, 'slider', 'Natural frequency');
            tc.type(tc.control(app, 'value', 'Natural frequency'), 2.5);
            hdr = tc.headerOf(app.live);
            tc.record('W02', sprintf('slider %.3g, header "%s"', sl.Value, hdr), ...
                abs(sl.Value - 2.5) < 1e-9 && contains(hdr, 'Natural frequency = 2.5 Hz'));
        end

        function W03_switchFunction(tc)
            app = tc.openAllExamples();
            tc.choose(app.functionList, 'Damped oscillator');
            hasNew = ~isempty(tc.control(app, 'slider', 'Damping ratio'));
            hasOld = ~isempty(tc.control(app, 'slider', 'Bandwidth'));
            hdr = tc.headerOf(app.live);
            tc.record('W03', sprintf('new sliders %d, old sliders left %d, header "%s"', hasNew, hasOld, hdr), ...
                hasNew && ~hasOld && contains(hdr, 'Damping ratio'));
        end

        function W04_pocSliders(tc)
            app = tc.openExample('OFDM ranging');
            want = {'SNR', [0 30], 15; 'Bandwidth', [1 500], 100; 'Trials', [50 3000], 500};
            ok = true;
            parts = {};
            for i = 1:size(want, 1)
                sl = tc.control(app, 'slider', want{i, 1});
                if isempty(sl)
                    ok = false;
                    parts{end + 1} = [want{i, 1} ' missing']; %#ok<AGROW>
                    continue;
                end
                ok = ok && isequal(sl.Limits, want{i, 2}) && sl.Value == want{i, 3};
                parts{end + 1} = sprintf('%s %g to %g, default %g', want{i, 1}, sl.Limits, sl.Value); %#ok<AGROW>
            end
            hdr = tc.headerOf(app.live);
            label = 'Live   |   SNR = 15 dB,   Bandwidth = 100 MHz,   Trials = 500';
            tc.shot(app, 'W04');
            tc.record('W04', sprintf('%s; header "%s"', strjoin(parts, '; '), hdr), ok && strcmp(hdr, label));
        end
    end

    % ===================================================== P: pin and clear
    methods (Test)
        function P01_pinCopy(tc)
            app = tc.openExample('Damped oscillator');
            tc.press(app.pin);
            p = tc.pinned(app);
            hdr = '';
            nAx = 0;
            nLeg = 0;
            if ~isempty(p)
                hdr = tc.headerOf(p(1));
                nAx = numel(findall(p(1), 'Type', 'axes'));
                nLeg = numel(findall(p(1), 'Type', 'legend'));
            end
            tc.record('P01', sprintf('%d pinned, header "%s", %d axes, %d legend', numel(p), hdr, nAx, nLeg), ...
                numel(p) == 1 && startsWith(hdr, 'Pinned 1') && contains(hdr, 'Damping ratio = 0.1') && ...
                nAx == 3 && nLeg == 1);
        end

        function P02_twoPinsSharedScale(tc)
            app = tc.openExample('Damped oscillator');
            tc.press(app.pin);
            tc.type(tc.control(app, 'value', 'Amplitude'), 4);
            tc.press(app.pin);
            p = tc.pinned(app);
            h = arrayfun(@(x) tc.headerOf(x), p, 'UniformOutput', false);
            limits = cell(1, numel(p) + 1);
            panels = [app.live; p(:)];
            for i = 1:numel(panels)
                ax = tc.axesOf(panels(i));
                limits{i} = [ax(1).XLim, ax(1).YLim];
            end
            same = all(cellfun(@(L) isequal(L, limits{1}), limits));
            tc.shot(app, 'P02');
            tc.record('P02', sprintf('%d pinned (%s); same axis limits on all %d plots %d, y up to %.3g', ...
                numel(p), strjoin(h, ' / '), numel(panels), same, limits{1}(4)), ...
                numel(p) == 2 && contains(h{1}, 'Amplitude = 1') && contains(h{2}, 'Amplitude = 4') && same);
        end

        function P03_pinUnchanged(tc)
            app = tc.openExample('Damped oscillator');
            tc.press(app.pin);
            p = tc.pinned(app);
            y0 = tc.lineData(p(1));
            tc.type(tc.control(app, 'value', 'Damping ratio'), 0.9);
            y1 = tc.lineData(p(1));
            yLive = tc.lineData(app.live);
            tc.record('P03', sprintf('pinned data unchanged %d, live data changed %d', ...
                isequal(y0, y1), ~isequal(yLive, y0)), isequal(y0, y1) && ~isequal(yLive, y0));
        end

        function P04_clear(tc)
            app = tc.openExample('Damped oscillator');
            tc.press(app.pin);
            tc.press(app.pin);
            n0 = numel(tc.pinned(app));
            tc.press(app.clear);
            n1 = numel(tc.pinned(app));
            s = tc.state(app);
            tc.record('P04', sprintf('pinned before %d, after Clear %d, live plot axes %d', n0, n1, s.axes), ...
                n0 == 2 && n1 == 0 && s.axes == 3);
        end

        function P05_pinLimit(tc)
            app = tc.openApp('S01');
            for i = 1:11
                tc.press(app.pin);
            end
            s = tc.state(app);
            n = numel(tc.pinned(app));
            tc.record('P05', sprintf('%d pinned after 11 presses, status "%s"', n, s.status), ...
                n == 10 && contains(s.status, 'At most 10 pinned plots'));
        end
    end

    % ======================================== M: Run button and run modes
    methods (Test)
        function M01_sliderMode(tc)
            app = tc.openExample('Damped oscillator');
            before = tc.firstAxes(app);
            tc.type(tc.control(app, 'value', 'Amplitude'), 2);
            hdr = tc.headerOf(app.live);
            tc.record('M01', sprintf('redrawn at once %d, header "%s"', ~isvalid(before), hdr), ...
                ~isvalid(before) && contains(hdr, 'Amplitude = 2'));
        end

        function M02_runReloadsWorkspace(tc)
            tc.setBase('tcSamples', sin(linspace(0, 4 * pi, 200)));
            app = tc.openApp('T01');
            assignin('base', 'tcSamples', cos(linspace(0, 2 * pi, 50)));
            tc.press(app.run);
            label = tc.fixedText(app, 'tcSamples');
            y = tc.lineData(app.live);
            tc.record('M02', sprintf('after changing tcSamples and pressing Run: "%s", %d points plotted', label, numel(y)), ...
                contains(label, '1x50 double (workspace)') && numel(y) == 50);
        end

        function M03_buttonModeWaits(tc)
            app = tc.openExample('Damped oscillator (Run button)');
            s0 = tc.state(app);
            tc.shot(app, 'M03');
            tc.press(app.run);
            before = tc.firstAxes(app);
            tc.type(tc.control(app, 'value', 'Damping ratio'), 0.7);
            s1 = tc.state(app);
            tc.record('M03', sprintf('on opening %d axes, "%s"; after a change redrawn %d, "%s"', ...
                s0.axes, s0.status, ~isvalid(before), s1.status), ...
                s0.axes == 0 && strcmp(s0.status, 'Press Run to plot.') && isvalid(before) && ...
                contains(s1.header, 'Damping ratio = 0.1') && strcmp(s1.status, 'Press Run to update the plot.'));
        end

        function M04_buttonModeRun(tc)
            app = tc.openExample('Damped oscillator (Run button)');
            tc.press(app.run);
            tc.type(tc.control(app, 'value', 'Damping ratio'), 0.7);
            tc.press(app.run);
            s = tc.state(app);
            tc.shot(app, 'M04');
            tc.record('M04', s.text, s.ok && s.axes == 3 && contains(s.header, 'Damping ratio = 0.7'));
        end

        function M05_liveRepeats(tc)
            app = tc.openExample('Live sensor');
            s = tc.state(app);
            label0 = app.run.Text;
            tc.press(app.run);
            label1 = app.run.Text;
            n = tc.countRedraws(app, 3);
            tc.shot(app, 'M05');
            tc.press(app.run);
            tc.record('M05', sprintf('button "%s", then "%s"; %d redraws in 3 s without changing any value', ...
                label0, label1, n), s.axes == 0 && strcmp(label0, 'Start') && strcmp(label1, 'Stop') && n >= 3);
        end

        function M06_liveNewData(tc)
            app = tc.openExample('Live sensor');
            tc.press(app.run);
            n1 = tc.countRedraws(app, 0.8);
            y1 = tc.lineData(app.live);
            n2 = tc.countRedraws(app, 0.8);
            y2 = tc.lineData(app.live);
            tc.press(app.run);
            tc.record('M06', sprintf('%d and %d redraws, readings differ %d (same inputs)', n1, n2, ~isequal(y1, y2)), ...
                n1 >= 1 && n2 >= 1 && ~isempty(y1) && ~isequal(y1, y2));
        end

        function M07_liveStop(tc)
            app = tc.openExample('Live sensor');
            running0 = tc.runningTimers();
            tc.press(app.run);
            pause(1.2);
            tc.press(app.run);
            s = tc.state(app);
            n = tc.countRedraws(app, 1.5);
            extra = tc.runningTimers() - running0;
            tc.record('M07', sprintf('button "%s", status "%s", %d redraws after Stop, %d timers still running', ...
                app.run.Text, s.status, n, extra), ...
                strcmp(app.run.Text, 'Start') && strcmp(s.status, 'Live run stopped.') && n == 0 && extra == 0);
        end
    end

    % ================================================ S: kinds of function
    methods (Test)
        function S01_oneOutput(tc)
            tc.expectPlot('S01', 1);
        end

        function S02_plotGetsTunedValues(tc)
            app = tc.openApp('S02');
            s = tc.state(app);
            t = tc.titleOf(app);
            tc.shot(app, 'S02');
            tc.record('S02', sprintf('title "%s"', t), s.ok && strcmp(t, 'f = 3 Hz, A = 1.5'));
        end

        function S03_severalOutputs(tc)
            app = tc.openApp('S03');
            s = tc.state(app);
            ax = tc.axesOf(app.live);
            t = arrayfun(@(a) char(a.Title.String), ax, 'UniformOutput', false);
            tc.record('S03', sprintf('%s; titles %s', s.text, strjoin(t, ', ')), ...
                s.ok && isequal(t(:)', {'Position', 'Velocity'}));
        end

        function S04_computeAndPlot(tc)
            tc.expectPlot('S04', 1);
        end

        function S05_noFigureCall(tc)
            tc.expectPlot('S05', 1);
        end
    end

    % ===================================================== I: input types
    methods (Test)
        function I01_choiceText(tc)
            app = tc.openApp('I01');
            h1 = tc.headerOf(app.live);
            y = tc.lineData(app.live);
            square = all(ismember(round(y * 1e6) / 1e6, [-1 0 1]));
            tc.choose(tc.control(app, 'choice', 'Shape'), 'triangle');
            h2 = tc.headerOf(app.live);
            tc.record('I01', sprintf('"%s" (square wave %d), then "%s"', h1, square, h2), ...
                contains(h1, 'Shape = square') && square && contains(h2, 'Shape = triangle'));
        end

        function I02_choiceTrueFalse(tc)
            app = tc.openApp('I02');
            h1 = tc.headerOf(app.live);
            tc.choose(tc.control(app, 'choice', 'Smooth'), 'false');
            h2 = tc.headerOf(app.live);
            tc.record('I02', sprintf('"%s", then "%s"', h1, h2), ...
                contains(h1, 'Smooth = true') && contains(h2, 'Smooth = false'));
        end

        function I03_choiceVectors(tc)
            app = tc.openApp('I03');
            h1 = tc.headerOf(app.live);
            tc.choose(tc.control(app, 'choice', 'Tones'), '1x3 double');
            h2 = tc.headerOf(app.live);
            s = tc.state(app);
            tc.record('I03', sprintf('"%s", then "%s"', h1, h2), ...
                s.ok && contains(h1, 'Tones = 1x2 double') && contains(h2, 'Tones = 1x3 double'));
        end

        function I04_workspaceString(tc)
            tc.setBase('tcTitle', "Measured run");
            app = tc.openApp('I04');
            label = tc.fixedText(app, 'tcTitle');
            t = tc.titleOf(app);
            tc.record('I04', sprintf('grey line "%s", title "%s"', label, t), ...
                contains(label, '1x1 string (workspace)') && strcmp(t, 'Measured run'));
        end

        function I05_workspaceStruct(tc)
            tc.setBase('tcConfig', struct('fs', 100, 'duration', 2));
            app = tc.openApp('I05');
            label = tc.fixedText(app, 'tcConfig');
            n = numel(tc.lineData(app.live));
            tc.record('I05', sprintf('grey line "%s", %d points (fs x duration + 1 = 201)', label, n), ...
                contains(label, '1x1 struct (workspace)') && n == 201);
        end

        function I06_workspaceObject(tc)
            tc.usePath(fullfile(tc.projectFolder(), 'tests', 'cases', 'inputs'));
            tc.setBase('tcModem', TestModem(16));
            app = tc.openApp('I06');
            label = tc.fixedText(app, 'tcModem');
            t = tc.titleOf(app);
            tc.shot(app, 'I06');
            tc.record('I06', sprintf('grey line "%s", title "%s"', label, t), ...
                contains(label, '1x1 TestModem (workspace)') && strcmp(t, '16-point constellation'));
        end

        function I07_workspaceOrFile(tc)
            evalin('base', 'clear(''tcBaseline'')');
            app = tc.openApp('I07');
            l1 = tc.fixedText(app, 'tcBaseline');
            tc.setBase('tcBaseline', ones(1, 30));
            tc.press(app.run);
            l2 = tc.fixedText(app, 'tcBaseline');
            tc.record('I07', sprintf('without the variable "%s"; with it "%s"', l1, l2), ...
                contains(l1, '(baseline.mat)') && contains(l2, '1x30 double (workspace)'));
        end

        function I08_constant(tc)
            app = tc.openApp('I08');
            label = tc.fixedText(app, 'settings');
            y = tc.lineData(app.live);
            tc.record('I08', sprintf('grey line "%s", mean %.3f (offset 1), peak %.3f (gain 2 + offset 1)', ...
                label, mean(y), max(y)), contains(label, 'settings: 1x1 struct (fixed)') && ...
                abs(mean(y) - 1) < 0.05 && abs(max(y) - 3) < 0.05);
        end
    end

    % ===================================================== G: kinds of plot
    methods (Test)
        function G01_subplotGrid(tc)
            app = tc.openApp('G01');
            s = tc.state(app);
            ax = findall(app.live, 'Type', 'axes');
            P = zeros(numel(ax), 4);
            for i = 1:numel(ax)
                P(i, :) = get(ax(i), 'OuterPosition');
            end
            overlap = false;
            for i = 1:size(P, 1) - 1
                for j = i + 1:size(P, 1)
                    ow = min(P(i, 1) + P(i, 3), P(j, 1) + P(j, 3)) - max(P(i, 1), P(j, 1));
                    oh = min(P(i, 2) + P(i, 4), P(j, 2) + P(j, 4)) - max(P(i, 2), P(j, 2));
                    overlap = overlap || (ow > 1e-6 && oh > 1e-6);
                end
            end
            spans = ~isempty(P) && max(P(:, 3)) > 1.5 * min(P(:, 3));
            tc.shot(app, 'G01');
            tc.record('G01', sprintf('%s; subplots overlap %d, top subplot spans the width %d', s.text, overlap, spans), ...
                s.ok && s.axes == 3 && ~overlap && spans);
        end

        function G02_tiledlayout(tc)
            app = tc.openApp('G02');
            tc.shot(app, 'G02');
            s = tc.state(app);
            tc.record('G02', s.text, s.ok && s.axes == 4);
        end

        function G03_legendColorbar(tc)
            app = tc.openApp('G03');
            s = tc.state(app);
            nLeg = numel(findall(app.live, 'Type', 'legend'));
            nBar = numel(findall(app.live, 'Type', 'colorbar'));
            tc.shot(app, 'G03');
            tc.record('G03', sprintf('%s; %d legend, %d colorbar', s.text, nLeg, nBar), s.ok && nLeg == 1 && nBar == 1);
        end

        function G04_logAxis(tc)
            app = tc.openApp('G04');
            s = tc.state(app);
            ax = tc.firstAxes(app);
            scale = '';
            if ~isempty(ax)
                scale = ax.YScale;
            end
            tc.shot(app, 'G04');
            tc.record('G04', sprintf('%s; y-axis scale "%s"', s.text, scale), s.ok && strcmp(scale, 'log'));
        end

        function G05_polar(tc)
            app = tc.openApp('G05');
            s = tc.state(app);
            n = numel(findall(app.live, 'Type', 'polaraxes'));
            tc.shot(app, 'G05');
            tc.record('G05', sprintf('%s; %d polar axes', s.text, n), s.ok && n == 1);
        end

        function G06_inset(tc)
            app = tc.openApp('G06');
            s = tc.state(app);
            ax = findall(app.live, 'Type', 'axes');
            inside = false;
            if numel(ax) == 2
                a = get(ax(1), 'Position');
                b = get(ax(2), 'Position');
                ow = min(a(1) + a(3), b(1) + b(3)) - max(a(1), b(1));
                oh = min(a(2) + a(4), b(2) + b(4)) - max(a(2), b(2));
                inside = ow > 0 && oh > 0;
            end
            tc.shot(app, 'G06');
            tc.record('G06', sprintf('%s; inset still drawn on top of the main axes %d', s.text, inside), ...
                s.ok && s.axes == 2 && inside);
        end
    end

    % ========================================================= D: folders
    methods (Test)
        function D01_genpathFolder(tc)
            app = tc.openApp('D01');
            s = tc.state(app);
            n = numel(tc.lineData(app.live));
            tc.record('D01', sprintf('%s; %d data points loaded by a relative path', s.text, n), s.ok && n == 50);
        end

        function D02_folderOutsideProject(tc)
            source = fullfile(tc.projectFolder(), 'tests', 'cases', 'external', 'myProject');
            outside = tempname;
            copyfile(source, outside);
            tc.addTeardown(@() rmdir(outside, 's'));
            e = testRegistry('D01');
            e = e{1};
            e.name = 'D02 Folder outside the project';
            e.folder = genpath(outside);
            app = tc.openApp({e});
            s = tc.state(app);
            n = numel(tc.lineData(app.live));
            tc.closeWindow(app.fig);
            left = tc.onPath(outside);
            tc.record('D02', sprintf('%s; %d data points; folder still on the path after closing %d', ...
                s.text, n, left), s.ok && n == 50 && ~left);
        end

        function D03_severalFolders(tc)
            app = tc.openApp('D03');
            s = tc.state(app);
            bars = ~isempty(findall(app.live, 'Type', 'bar'));
            tc.record('D03', sprintf('%s; bar plot from the second folder %d', s.text, bars), s.ok && bars);
        end
    end

    % ================================================== E: error messages
    methods (Test)
        function E01_tooManyInputs(tc)
            tc.expectMessage('E01', 'takes 2 input(s), but e.inputs lists 3');
        end

        function E02_folderNotFound(tc)
            tc.expectMessage('E02', 'folder not found');
        end

        function E03_functionNotFound(tc)
            tc.expectMessage('E03', 'cannot find noSuchFunction.m');
        end

        function E04_unknownRunMode(tc)
            tc.expectMessage('E04', 'e.runMode must be ''slider'', ''button'' or ''live''');
        end

        function E05_workspaceVariableMissing(tc)
            evalin('base', 'clear(''tcMissingVariable'')');
            tc.expectMessage('E05', 'Variable "tcMissingVariable" is not in the MATLAB workspace');
        end

        function E06_tooFewInputs(tc)
            tc.expectMessage('E06', 'Check that e.inputs lists every input');
        end

        function E07_functionFails(tc)
            app = tc.openApp('E07');
            tc.shot(app, 'E07');
            s1 = tc.state(app);
            tc.type(tc.control(app, 'value', 'Gain'), 2);
            s2 = tc.state(app);
            tc.record('E07', sprintf('at gain 8: "%s"; at gain 2: %s', s1.status, s2.text), ...
                s1.error && contains(s1.status, 'Gain above 5 is not supported') && s2.ok);
        end

        function E08_script(tc)
            % A script with no inputs runs as written; with inputs listed it
            % cannot work, and the message must say so.
            app = tc.openApp('E08');
            tc.shot(app, 'E08');
            s1 = tc.state(app);
            e = testRegistry('E08');
            e = e{1};
            e.inputs = {struct('kind', 'slider', 'label', 'Gain', 'min', 0, 'max', 1, 'default', 0.5, ...
                'step', 0.1, 'unit', '', 'source', '')};
            tc.closeWindow(app.fig);
            app = tc.openApp({e});
            s2 = tc.state(app);
            tc.record('E08', sprintf('no inputs: %s; with an input: "%s"', s1.text, s2.status), ...
                s1.ok && s1.axes == 1 && contains(s1.status, 'is a script') && ...
                s2.error && contains(s2.status, 'is a script, so it cannot take inputs'));
        end
    end

    % =============================================== L: known limitations
    methods (Test)
        function L01_twoFigures(tc)
            app = tc.openApp('L01');
            tc.shot(app, 'L01');
            s = tc.state(app);
            tc.record('L01', sprintf('%s (both figures would give 2 axes)', s.text), s.ok && s.axes == 2);
        end

        function L02_sgtitle(tc)
            app = tc.openApp('L02');
            tc.shot(app, 'L02');
            s = tc.state(app);
            found = tc.hasText(app.live, 'Overall title');
            tc.record('L02', sprintf('%s; figure title shown %d', s.text, found), s.ok && found);
        end

        function L03_annotation(tc)
            app = tc.openApp('L03');
            tc.shot(app, 'L03');
            s = tc.state(app);
            found = tc.hasText(app.live, 'Note box');
            tc.record('L03', sprintf('%s; text box shown %d', s.text, found), s.ok && found);
        end

        function L04_toolboxFunction(tc)
            app = tc.openApp('L04');
            tc.shot(app, 'L04');
            s = tc.state(app);
            installed = ~isempty(which('cdfplot'));
            tc.record('L04', sprintf('cdfplot installed %d; %s', installed, s.text), s.ok && s.axes == 1);
        end
    end
end
