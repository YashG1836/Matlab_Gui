classdef ExplorerTestCase < matlab.uitest.TestCase
%EXPLORERTESTCASE  Helpers shared by Phase1Tests and Phase2Tests.
%   Tests open the real Parameter Explorer window, act on it the way a user
%   does (drag, type, choose, press), and check what it shows. Every check
%   is recorded with what was observed, for the results table.

    methods (TestClassSetup)
        function addFolders(tc)
            root = ExplorerTestCase.projectFolder();
            saved = path;
            tc.addTeardown(@() path(saved));
            addpath(root, fullfile(root, 'tests'));
        end
    end

    methods
        function app = openApp(tc, entries)
            % Open the window with test cases (IDs such as 'S01') or a list
            % of registry entries. It is closed again after the test.
            if ischar(entries) || isstring(entries)
                entries = testRegistry(entries);
            end
            fig = paramExplorer(entries);
            tc.addTeardown(@() ExplorerTestCase.closeWindow(fig));
            app = ExplorerTestCase.handlesOf(fig);
        end

        function app = openExample(tc, name)
            % Open the window with one of the real examples in functionRegistry.m.
            reg = functionRegistry();
            keep = cellfun(@(e) strcmp(e.name, name), reg);
            app = tc.openApp(reg(keep));
        end

        function app = openAllExamples(tc)
            app = tc.openApp(functionRegistry());
        end

        function record(tc, id, observed, ok)
            % Record what was observed, and pass or fail the test on ok.
            ok = ~isempty(ok) && all(logical(ok(:)));
            observed = char(string(observed));
            testLog('add', id, observed, ok);
            tc.verifyTrue(ok, sprintf('%s: %s', id, observed));
        end

        function shot(~, app, id)
            % Save a picture of the window as evidence for the report.
            folder = testLog('folder');
            if isempty(folder)
                folder = fullfile(ExplorerTestCase.projectFolder(), 'tests', 'results', 'manual');
            end
            folder = fullfile(folder, 'screens');
            if ~isfolder(folder)
                mkdir(folder);
            end
            try
                drawnow;
                exportapp(app.fig, fullfile(folder, [id '.png']));
            catch
            end
        end

        function setBase(tc, name, value)
            % Put a variable in the MATLAB workspace for this test only.
            assignin('base', name, value);
            tc.addTeardown(@() evalin('base', sprintf('clear(''%s'')', name)));
        end

        function usePath(tc, folder)
            % Put a folder on the path for this test only (for example to
            % create an object of a class defined there).
            if ~tc.onPath(folder)
                addpath(folder);
                tc.addTeardown(@() rmpath(folder));
            end
        end

        function setValue(~, app, label, value)
            % Change a slider's value through its number box, the same way
            % the box's own callback does, without the typing gesture
            % (used where timing matters).
            ed = ExplorerTestCase.control(app, 'value', label);
            ed.Value = value;
            f = ed.ValueChangedFcn;
            f(ed, []);
            drawnow;
        end

        function expectPlot(tc, id, nAxes)
            % Open a test case and check it plots with nAxes axes, no error.
            app = tc.openApp(id);
            tc.shot(app, id);
            s = ExplorerTestCase.state(app);
            tc.record(id, s.text, s.ok && s.axes == nAxes);
        end

        function expectMessage(tc, id, fragment)
            % Open a test case that has a mistake and check the message.
            app = tc.openApp(id);
            tc.shot(app, id);
            s = ExplorerTestCase.state(app);
            tc.record(id, sprintf('status "%s"', s.status), s.error && contains(s.status, fragment));
        end
    end

    methods (Static)
        function p = projectFolder()
            p = fileparts(fileparts(mfilename('fullpath')));
        end

        function closeWindow(fig)
            if ~isempty(fig) && isvalid(fig)
                delete(fig);
            end
            drawnow;
        end

        function app = handlesOf(fig)
            app.fig = fig;
            app.functionList = findall(fig, 'Tag', 'functionList');
            app.run = findall(fig, 'Tag', 'runButton');
            app.pin = findall(fig, 'Tag', 'pinButton');
            app.clear = findall(fig, 'Tag', 'clearButton');
            app.status = findall(fig, 'Tag', 'status');
            app.live = findall(fig, 'Tag', 'livePlot');
        end

        function c = control(app, kind, label)
            % kind is 'slider', 'value' (number box), 'choice' or 'fixed'.
            c = findall(app.fig, 'Tag', [kind ':' label]);
        end

        function txt = fixedText(app, label)
            % Text of the grey line of a fixed input.
            c = ExplorerTestCase.control(app, 'fixed', label);
            txt = '';
            if ~isempty(c)
                txt = char(c.Text);
            end
        end

        function v = valueOf(app, label)
            % Value in a slider's number box.
            c = ExplorerTestCase.control(app, 'value', label);
            v = NaN;
            if ~isempty(c)
                v = c.Value;
            end
        end

        function t = titleOf(app)
            % Title of the first (top-left) plot in the live panel.
            ax = ExplorerTestCase.axesOf(app.live);
            t = '';
            if ~isempty(ax)
                t = char(strjoin(string(ax(1).Title.String), ' '));
            end
        end

        function found = hasText(panel, text)
            % True if any object in the panel shows exactly this text.
            found = false;
            objs = findall(panel, '-property', 'String');
            for i = 1:numel(objs)
                str = get(objs(i), 'String');
                if any(strcmp(cellstr(string(str)), text))
                    found = true;
                    return;
                end
            end
        end

        function txt = statusText(app)
            txt = strjoin(cellstr(app.status.Text), ' ');
        end

        function txt = headerOf(panel)
            h = findall(panel, 'Tag', 'header');
            txt = '';
            if ~isempty(h)
                txt = char(h(1).Text);
            end
        end

        function s = state(app)
            s.axes = numel(findall(app.live, 'Type', 'axes'));
            s.status = ExplorerTestCase.statusText(app);
            s.error = isequal(app.status.FontColor, [0.85 0.2 0.2]) && ~isempty(s.status);
            s.header = ExplorerTestCase.headerOf(app.live);
            s.ok = ~s.error && startsWith(s.header, 'Live');
            s.text = sprintf('%d axes, header "%s", status "%s"', s.axes, s.header, s.status);
        end

        function p = pinned(app)
            % Pinned panels, oldest first.
            p = findall(app.fig, 'Tag', 'pinnedPlot');
            if numel(p) > 1
                h = arrayfun(@(x) ExplorerTestCase.headerOf(x), p, 'UniformOutput', false);
                n = cellfun(@(t) sscanf(t, 'Pinned %d'), h);
                [~, order] = sort(n);
                p = p(order);
            end
        end

        function ax = axesOf(panel)
            % Axes in a panel, top to bottom, then left to right.
            ax = findall(panel, 'Type', 'axes');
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

        function ax = firstAxes(app)
            ax = findall(app.live, 'Type', 'axes');
            if ~isempty(ax)
                ax = ax(1);
            end
        end

        function y = lineData(panel)
            % YData of the first line drawn in a panel.
            ln = findall(panel, 'Type', 'line');
            y = [];
            if ~isempty(ln)
                y = get(ln(end), 'YData');
            end
        end

        function [count, times] = countRedraws(app, seconds)
            % Watch the live plot for some seconds and count how often it is
            % redrawn (each redraw replaces the axes with new ones).
            last = ExplorerTestCase.firstAxes(app);
            count = 0;
            times = [];
            start = tic;
            while toc(start) < seconds
                pause(0.02);
                ax = ExplorerTestCase.firstAxes(app);
                if ~isempty(ax) && (isempty(last) || ~isvalid(last) || ax ~= last)
                    count = count + 1;
                    times(end + 1) = toc(start); %#ok<AGROW>
                    last = ax;
                end
            end
        end

        function tf = onPath(folder)
            tf = any(strcmp(strsplit(path, pathsep), folder));
        end

        function n = runningTimers()
            t = timerfindall;
            n = 0;
            for i = 1:numel(t)
                n = n + strcmp(t(i).Running, 'on');
            end
        end
    end
end
