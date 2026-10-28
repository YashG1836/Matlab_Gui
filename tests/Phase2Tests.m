classdef Phase2Tests < ExplorerTestCase
%PHASE2TESTS  Test Phase 2: is it correct, reliable, clean and fast?
%   Compares the GUI with running the functions by hand, tests live runs in
%   depth, checks that nothing is left behind (termination), measures speed,
%   stresses the window and runs the MATLAB Code Analyzer. What each test
%   proves is listed in testCatalogue.m. Run with runTestPhase(2).

    % ============================== C: correctness (GUI vs running by hand)
    methods (Test)
        function C01_dampedMatchesDirect(tc)
            app = tc.openExample('Damped oscillator');
            settings = struct('duration', 10, 'sampleRate', 200);
            [~, x, v] = simulateOscillator(settings, 0.1, 1, 1, 'release');
            dx = tc.bestLineMatch(app.live, x);
            dv = tc.bestLineMatch(app.live, v / (2 * pi));
            tc.record('C01', sprintf('largest difference from the direct run: displacement %.3g, velocity %.3g', dx, dv), ...
                dx < 1e-12 && dv < 1e-12);
        end

        function C02_noisyMatchesDirect(tc)
            app = tc.openExample('Noisy constellation');
            raw = tc.rawData();
            rng(7);
            tc.setValue(app, 'SNR', 20);
            rng(7);
            [est, gt] = noisy_data(raw, 20, 0); %#ok<ASGLU>
            d = tc.bestScatterMatch(app.live, est);
            tc.record('C02', sprintf('same random seed: largest difference of the %d points %.3g', numel(est), d), d < 1e-12);
        end

        function C03_ofdmMatchesDirect(tc)
            app = tc.openExample('OFDM ranging');
            rng(7);
            tc.setValue(app, 'SNR', 20);
            rng(7);
            err = simulateOFDMRanging(20, 100, 500);
            h = findall(app.live, 'Type', 'histogram');
            d = Inf;
            if ~isempty(h)
                d = max(abs(h(1).Data(:) - abs(err(:))));
            end
            titles = sort(tc.titlesIn(app.live));
            want = sort({'CDF (BW = 100 MHz, SNR = 20 dB)', 'Error Distribution (BW = 100 MHz, SNR = 20 dB)'});
            tc.record('C03', sprintf('histogram data difference %.3g; titles "%s"', d, strjoin(titles, '", "')), ...
                d < 1e-12 && isequal(titles, want));
        end

        function C04_pinnedLabelTruthful(tc)
            app = tc.openExample('Damped oscillator');
            tc.type(tc.control(app, 'value', 'Damping ratio'), 0.3);
            tc.press(app.pin);
            tc.type(tc.control(app, 'value', 'Damping ratio'), 0.8);
            p = tc.pinned(app);
            hdr = tc.headerOf(p(1));
            [~, x] = simulateOscillator(struct('duration', 10, 'sampleRate', 200), 0.3, 1, 1, 'release');
            d = tc.bestLineMatch(p(1), x);
            tc.record('C04', sprintf('pinned label "%s"; difference from a direct run at 0.3: %.3g', hdr, d), ...
                contains(hdr, 'Damping ratio = 0.3') && d < 1e-12);
        end
    end

    % =================================================== R: live runs in depth
    methods (Test)
        function R01_valueChangedDuringLive(tc)
            app = tc.openExample('Live sensor');
            tc.press(app.run);
            tc.countRedraws(app, 0.6);
            tc.type(tc.control(app, 'value', 'Noise level'), 0);
            n = tc.countRedraws(app, 1.2);
            hdr = tc.headerOf(app.live);
            y = tc.lineData(app.live);
            step = max(abs(diff(y)));
            tc.press(app.run);
            tc.record('R01', sprintf('%d redraws after typing 0; header "%s"; largest step %.3g (noise-free)', n, hdr, step), ...
                n >= 1 && contains(hdr, 'Noise level = 0') && step < 0.05);
        end

        function R02_workspaceChangedDuringLive(tc)
            tc.setBase('tcLevel', 0);
            app = tc.openApp('T03');
            tc.press(app.run);
            tc.countRedraws(app, 0.7);
            m1 = mean(tc.lineData(app.live));
            assignin('base', 'tcLevel', 5);
            tc.countRedraws(app, 1.0);
            m2 = mean(tc.lineData(app.live));
            tc.press(app.run);
            tc.record('R02', sprintf('signal level %.2f, then %.2f after setting tcLevel = 5 during the run', m1, m2), ...
                abs(m1) < 0.2 && abs(m2 - 5) < 0.2);
        end

        function R03_errorStopsLive(tc)
            tc.setBase('tcFail', false);
            app = tc.openApp('T04');
            running0 = tc.runningTimers();
            tc.press(app.run);
            tc.countRedraws(app, 0.8);
            assignin('base', 'tcFail', true);
            pause(1.2);
            s = tc.state(app);
            extra = tc.runningTimers() - running0;
            tc.shot(app, 'R03');
            tc.record('R03', sprintf('button "%s", status "%s", %d timers still running', app.run.Text, s.status, extra), ...
                strcmp(app.run.Text, 'Start') && contains(s.status, 'Simulated measurement failure') && ...
                contains(s.status, 'Live run stopped.') && extra == 0);
        end

        function R04_switchOrCloseStopsLive(tc)
            app = tc.openAllExamples();
            tc.choose(app.functionList, 'Live sensor');
            running0 = tc.runningTimers();
            tc.press(app.run);
            pause(1);
            during = tc.runningTimers() - running0;
            tc.choose(app.functionList, 'OFDM ranging');
            pause(0.5);
            afterSwitch = tc.runningTimers() - running0;
            timers0 = numel(timerfindall);
            tc.choose(app.functionList, 'Live sensor');
            tc.press(app.run);
            pause(1);
            tc.closeWindow(app.fig);
            pause(0.8);
            afterClose = numel(timerfindall) - timers0;
            tc.record('R04', sprintf('timers running: %d during the run, %d after switching; %d timers left after closing', ...
                during, afterSwitch, afterClose), during == 1 && afterSwitch == 0 && afterClose == 0);
        end

        function R05_intervalTiming(tc)
            app = tc.openExample('Live sensor');
            tc.press(app.run);
            [n, times] = tc.countRedraws(app, 5);
            tc.press(app.run);
            gaps = diff(times);
            g = mean(gaps);
            tc.record('R05', sprintf('%d redraws in 5 s; gap between runs mean %.2f s, min %.2f, max %.2f (e.interval 0.5 s)', ...
                n, g, min(gaps), max(gaps)), n >= 5 && g >= 0.45 && g <= 1.0);
        end

        function R06_pinDuringLive(tc)
            app = tc.openExample('Live sensor');
            tc.press(app.run);
            tc.countRedraws(app, 0.7);
            tc.press(app.pin);
            p = tc.pinned(app);
            hdr = '';
            if ~isempty(p)
                hdr = tc.headerOf(p(1));
            end
            n = tc.countRedraws(app, 1.0);
            tc.shot(app, 'R06');
            tc.press(app.run);
            tc.record('R06', sprintf('%d pinned "%s"; live run went on (%d redraws)', numel(p), hdr, n), ...
                numel(p) == 1 && contains(hdr, 'Frequency = 0.5 Hz') && n >= 1);
        end
    end

    % ================================== K: clean-up and termination (PoC)
    methods (Test)
        function K01_pathRestored(tc)
            root = tc.projectFolder();
            ofdm = fullfile(root, 'functions', 'ofdm_ranging');
            damped = fullfile(root, 'functions', 'damped_oscillator');
            p0 = path;
            app = tc.openAllExamples();
            a = tc.onPath(ofdm);
            tc.choose(app.functionList, 'Damped oscillator');
            b = tc.onPath(ofdm);
            c = tc.onPath(damped);
            tc.choose(app.functionList, 'Noisy constellation');
            tc.closeWindow(app.fig);
            same = isequal(path, p0);
            tc.record('K01', sprintf('OFDM folder on path %d, after switching %d; damped folder %d; path as before after closing %d', ...
                a, b, c, same), a && ~b && c && same);
        end

        function K02_currentFolderKept(tc)
            here = pwd;
            app = tc.openExample('Damped oscillator');
            for v = [0.2 0.4 0.6 0.8 1.0]
                tc.setValue(app, 'Damping ratio', v);
            end
            during = pwd;
            tc.closeWindow(app.fig);
            tc.record('K02', sprintf('current folder kept while open %d, after closing %d', ...
                strcmp(during, here), strcmp(pwd, here)), strcmp(during, here) && strcmp(pwd, here));
        end

        function K03_noFiguresLeft(tc)
            visible0 = char(string(get(groot, 'DefaultFigureVisible')));
            n0 = numel(findall(groot, 'Type', 'figure'));
            app = tc.openExample('Damped oscillator');
            nOpen = numel(findall(groot, 'Type', 'figure'));
            for i = 1:50
                tc.setValue(app, 'Damping ratio', mod(i, 15) / 10);
            end
            nAfter = numel(findall(groot, 'Type', 'figure'));
            tc.closeWindow(app.fig);
            nClosed = numel(findall(groot, 'Type', 'figure'));
            visible1 = char(string(get(groot, 'DefaultFigureVisible')));
            tc.record('K03', sprintf('figures: %d before, %d open, %d after 50 updates, %d after closing; figure default "%s" -> "%s"', ...
                n0, nOpen, nAfter, nClosed, visible0, visible1), ...
                nOpen == n0 + 1 && nAfter == nOpen && nClosed == n0 && strcmp(visible0, visible1));
        end

        function K04_noTimersLeft(tc)
            t0 = numel(timerfindall);
            app = tc.openExample('Live sensor');
            tc.press(app.run);
            pause(1);
            tc.press(app.run);
            tc.press(app.run);
            pause(0.6);
            tc.closeWindow(app.fig);
            pause(0.6);
            t1 = numel(timerfindall);
            tc.record('K04', sprintf('timers: %d before, %d after two live runs and closing', t0, t1), t1 == t0);
        end

        function K05_workspaceUntouched(tc)
            samples = randn(1, 200);
            tc.setBase('tcSamples', samples);
            vars0 = sort(evalin('base', 'who'));
            app = tc.openApp('T01');
            tc.press(app.run);
            tc.type(tc.control(app, 'value', 'Gain'), 2);
            tc.closeWindow(app.fig);
            vars1 = sort(evalin('base', 'who'));
            value1 = evalin('base', 'tcSamples');
            tc.record('K05', sprintf('workspace variables same %d (%d variables), tcSamples unchanged %d', ...
                isequal(vars0, vars1), numel(vars1), isequal(value1, samples)), ...
                isequal(vars0, vars1) && isequal(value1, samples));
        end

        function K06_handleObjectChanges(tc)
            tc.usePath(fullfile(tc.projectFolder(), 'tests', 'cases', 'inputs'));
            tc.setBase('tcCounter', RunCounter());
            app = tc.openApp('T02');
            c1 = evalin('base', 'tcCounter.Count');
            tc.press(app.run);
            c2 = evalin('base', 'tcCounter.Count');
            tc.closeWindow(app.fig);
            stillThere = evalin('base', 'exist(''tcCounter'', ''var'')') == 1;
            tc.record('K06', sprintf('counter changed by the function: %d after opening, %d after Run; still in the workspace after closing %d', ...
                c1, c2, stillThere), c1 == 1 && c2 == 2 && stillThere);
        end
    end

    % ======================================================= F: performance
    methods (Test)
        function F01_startupTime(tc)
            start = tic;
            fig = paramExplorer();
            drawnow;
            t = toc(start);
            tc.addTeardown(@() ExplorerTestCase.closeWindow(fig));
            tc.record('F01', sprintf('window open with the first plot in %.2f s (target under 3 s)', t), t < 3);
        end

        function F02_updateOfdm(tc)
            app = tc.openExample('OFDM ranging');
            t = tc.updateTimes(app, 'SNR', 10:19);
            tc.record('F02', sprintf('update time: median %.3f s, max %.3f s over 10 values (target under 1 s)', ...
                median(t), max(t)), median(t) < 1);
        end

        function F03_updateNoisy(tc)
            app = tc.openExample('Noisy constellation');
            t = tc.updateTimes(app, 'SNR', 10:19);
            tc.record('F03', sprintf('update time: median %.3f s, max %.3f s over 10 values (target under 0.5 s)', ...
                median(t), max(t)), median(t) < 0.5);
        end

        function F04_updateDamped(tc)
            app = tc.openExample('Damped oscillator');
            t = tc.updateTimes(app, 'Damping ratio', 0.2:0.1:1.1);
            tc.record('F04', sprintf('update time: median %.3f s, max %.3f s over 10 values (target under 0.5 s)', ...
                median(t), max(t)), median(t) < 0.5);
        end

    end

    % ============================================= X: stress and robustness
    methods (Test)
        function X01_fastDrag(tc)
            app = tc.openExample('Damped oscillator');
            sl = tc.control(app, 'slider', 'Damping ratio');
            ed = tc.control(app, 'value', 'Damping ratio');
            tc.drag(sl, 0.1, 1.5);
            drawnow;
            s = tc.state(app);
            want = sprintf('Damping ratio = %.6g', sl.Value);
            tc.record('X01', sprintf('after a full-range drag: slider %.3g, box %.3g, header "%s"', sl.Value, ed.Value, s.header), ...
                s.ok && abs(ed.Value - sl.Value) < 1e-9 && contains(s.header, want));
        end

        function X02_longLiveRun(tc)
            app = tc.openExample('Live sensor');
            tc.press(app.run);
            tc.countRedraws(app, 1);
            objects1 = numel(findall(groot));
            n = tc.countRedraws(app, 10);
            objects2 = numel(findall(groot));
            tc.press(app.run);
            tc.record('X02', sprintf('%d redraws in 10 s; graphics objects %d -> %d', n, objects1, objects2), ...
                n >= 12 && abs(objects2 - objects1) <= 5);
        end
    end

    % =================================================== Q: code quality
    methods (Test)
        function Q01_codeAnalyzer(tc)
            root = tc.projectFolder();
            files = [fullfile(root, {'paramExplorer.m', 'functionRegistry.m', 'compare_plots.m'}), ...
                fullfile(root, 'functions', 'damped_oscillator', {'simulateOscillator.m', 'plotOscillator.m'}), ...
                fullfile(root, 'functions', 'live_sensor', {'readSensor.m', 'plotSensor.m'})];
            [n, list] = tc.analyse(files, 'code_analyzer.txt');
            tc.record('Q01', sprintf('%d Code Analyzer warnings in %d files of our code%s', n, numel(files), list), n == 0);
        end

    end

    % ============================================================ helpers
    methods
        function t = updateTimes(tc, app, label, values)
            t = zeros(1, numel(values));
            for i = 1:numel(values)
                start = tic;
                tc.setValue(app, label, values(i));
                t(i) = toc(start);
            end
        end
    end

    methods (Static)
        function d = bestLineMatch(panel, ref)
            % Smallest difference between ref and the data of any line.
            d = Inf;
            ln = findall(panel, 'Type', 'line');
            for i = 1:numel(ln)
                y = get(ln(i), 'YData');
                if numel(y) == numel(ref)
                    d = min(d, max(abs(y(:) - ref(:))));
                end
            end
        end

        function d = bestScatterMatch(panel, points)
            d = Inf;
            sc = findall(panel, 'Type', 'scatter');
            for i = 1:numel(sc)
                x = get(sc(i), 'XData');
                y = get(sc(i), 'YData');
                if numel(x) == numel(points)
                    d = min(d, max([abs(x(:) - real(points(:))); abs(y(:) - imag(points(:)))]));
                end
            end
        end

        function raw = rawData()
            % The raw_data the GUI uses: the workspace variable, else the file.
            if evalin('base', 'exist(''raw_data'', ''var'')')
                raw = evalin('base', 'raw_data');
            else
                data = load(fullfile(ExplorerTestCase.projectFolder(), 'functions', 'noisy_data', 'raw_data.mat'));
                raw = data.raw_data;
            end
        end

        function t = titlesIn(panel)
            ax = findall(panel, 'Type', 'axes');
            t = cell(1, numel(ax));
            for i = 1:numel(ax)
                t{i} = char(strjoin(string(ax(i).Title.String), ' '));
            end
        end

        function [n, list] = analyse(files, reportName)
            % Run the MATLAB Code Analyzer and save its messages.
            info = checkcode(files, '-struct');
            if ~iscell(info)
                info = {info};
            end
            lines = {};
            for k = 1:numel(files)
                [~, name, ext] = fileparts(files{k});
                for j = 1:numel(info{k})
                    lines{end + 1} = sprintf('%s%s line %d: %s', name, ext, info{k}(j).line, info{k}(j).message); %#ok<AGROW>
                end
            end
            n = numel(lines);
            folder = testLog('folder');
            if ~isempty(folder)
                fid = fopen(fullfile(folder, reportName), 'w');
                fprintf(fid, 'MATLAB Code Analyzer (checkcode), %s\n\n', char(datetime('now')));
                fprintf(fid, '%s\n', files{:});
                fprintf(fid, '\n%d messages\n', n);
                fprintf(fid, '%s\n', lines{:});
                fclose(fid);
            end
            list = '';
            if n > 0
                list = [': ' strjoin(lines(1:min(n, 3)), '; ')];
            end
        end
    end
end
