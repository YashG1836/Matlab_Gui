function results = runTestPhase(phase)
%RUNTESTPHASE  Run the tests of Test Phase 1 or Test Phase 2 and save the results.
%   runTestPhase(1)  every feature, for many kinds of function (Phase1Tests)
%   runTestPhase(2)  correctness, live runs in depth, clean-up, speed, stress
%                    and code quality (Phase2Tests), then all Phase 1 tests
%                    again as a regression run, with code coverage of
%                    paramExplorer.m
%
%   Results are saved in tests/results/phase1 or tests/results/phase2:
%     results.csv    one row per test: what it proves, expected, observed, result
%     summary.csv    tests, passed and failed per area
%     console.txt    everything printed while the tests ran
%     screens/       pictures of the window taken during the tests
%     coverage/      (Phase 2) code coverage report, open index.html
%     code_analyzer_*.txt  (Phase 2) MATLAB Code Analyzer messages
%
%   The tests open and use the window, so leave MATLAB alone while they
%   run (about 5 minutes for Phase 1, 10 for Phase 2).

    import matlab.unittest.TestSuite
    import matlab.unittest.TestRunner
    import matlab.unittest.plugins.DiagnosticsRecordingPlugin
    import matlab.unittest.plugins.CodeCoveragePlugin
    import matlab.unittest.plugins.codecoverage.CoverageReport
    import matlab.unittest.plugins.codecoverage.CoberturaFormat

    if nargin < 1
        phase = 1;
    end
    testsDir = fileparts(mfilename('fullpath'));
    root = fileparts(testsDir);
    addpath(root, testsDir);
    out = fullfile(testsDir, 'results', sprintf('phase%d', phase));
    if isfolder(out)
        rmdir(out, 's');
    end
    mkdir(out);
    testLog('reset');
    testLog('folder', out);

    diary(fullfile(out, 'console.txt'));
    stopDiary = onCleanup(@() diary('off'));

    fprintf('Parameter Explorer, Test Phase %d\n', phase);
    fprintf('MATLAB %s on %s, %s\n\n', version, computer, char(datetime('now')));

    switch phase
        case 1
            suite = TestSuite.fromClass(?Phase1Tests);
        case 2
            suite = [TestSuite.fromClass(?Phase2Tests), TestSuite.fromClass(?Phase1Tests)];
        otherwise
            error('runTestPhase: the phase must be 1 or 2.');
    end
    runner = TestRunner.withTextOutput;
    runner.addPlugin(DiagnosticsRecordingPlugin);
    if phase == 2
        engine = fullfile(root, 'paramExplorer.m');
        try
            formats = [CoverageReport(fullfile(out, 'coverage')), CoberturaFormat(fullfile(out, 'coverage.xml'))];
        catch
            formats = CoverageReport(fullfile(out, 'coverage'));
        end
        runner.addPlugin(CodeCoveragePlugin.forFile(engine, 'Producing', formats));
    end
    results = runner.run(suite);

    % ------------------------------------------------ results table
    catalogue = testCatalogue();
    records = testLog('rows');
    rows = cell(numel(results), 9);
    for i = 1:numel(results)
        parts = split(string(results(i).Name), '/');
        className = char(parts(1));
        id = char(extractBefore(parts(end), '_'));
        suiteName = 'Phase 1';
        if strcmp(className, 'Phase2Tests')
            suiteName = 'Phase 2';
        elseif phase == 2
            suiteName = 'Phase 1 (re-run)';
        end
        info = {'', '', '', ''};
        k = find(strcmp(catalogue(:, 1), id), 1);
        if ~isempty(k)
            info = catalogue(k, 2:5);
        end
        observed = '';
        r = find(strcmp(records(:, 1), id), 1, 'last');
        if ~isempty(r)
            observed = records{r, 2};
        end
        if isempty(observed) || ~results(i).Passed
            problem = firstProblem(results(i));
            if isempty(observed)
                observed = problem;
            elseif isempty(r) || records{r, 3}
                observed = [observed ' | ' problem];
            end
        end
        if results(i).Passed
            outcome = 'Passed';
        elseif results(i).Failed
            outcome = 'Failed';
        else
            outcome = 'Not run';
        end
        rows(i, :) = [{suiteName, id}, info, {observed, outcome, round(results(i).Duration, 2)}];
    end
    T = cell2table(rows, 'VariableNames', ...
        {'Suite', 'ID', 'Area', 'Requirement', 'Purpose', 'Expected', 'Observed', 'Result', 'Seconds'});
    writetable(T, fullfile(out, 'results.csv'));
    save(fullfile(out, 'results.mat'), 'results', 'T');

    % ------------------------------------------------ summary per area
    keys = strcat(T.Suite, ' | ', T.Area);
    [groups, ~, j] = unique(keys, 'stable');
    S = cell(numel(groups) + 1, 5);
    for g = 1:numel(groups)
        sel = j == g;
        first = find(sel, 1);
        S(g, :) = {T.Suite{first}, T.Area{first}, sum(sel), ...
            sum(strcmp(T.Result(sel), 'Passed')), sum(~strcmp(T.Result(sel), 'Passed'))};
    end
    S(end, :) = {'All', 'All', height(T), sum(strcmp(T.Result, 'Passed')), sum(~strcmp(T.Result, 'Passed'))};
    S = cell2table(S, 'VariableNames', {'Suite', 'Area', 'Tests', 'Passed', 'Failed'});
    writetable(S, fullfile(out, 'summary.csv'));

    fprintf('\n================ Summary ================\n');
    disp(S);
    bad = T(~strcmp(T.Result, 'Passed'), {'ID', 'Purpose', 'Observed'});
    if height(bad) > 0
        fprintf('Tests that did not pass:\n');
        for i = 1:height(bad)
            fprintf('  %s  %s\n       observed: %s\n', bad.ID{i}, bad.Purpose{i}, bad.Observed{i});
        end
    end

    % ------------------------------------------------ coverage (Phase 2)
    xmlFile = fullfile(out, 'coverage.xml');
    if isfile(xmlFile)
        try
            doc = xmlread(xmlFile);
            rate = str2double(char(doc.getDocumentElement.getAttribute('line-rate')));
            msg = sprintf('Statement coverage of paramExplorer.m: %.1f %%', 100 * rate);
            fprintf('\n%s\n', msg);
            fid = fopen(fullfile(out, 'coverage_summary.txt'), 'w');
            fprintf(fid, '%s\n', msg);
            fclose(fid);
        catch
        end
    end
    fprintf('\nResults saved in %s\n', out);
end

function txt = firstProblem(result)
% First failure or error message of a test, on one line.
    txt = '';
    try
        list = result.Details.DiagnosticRecord;
        for i = 1:numel(list)
            if any(strcmp(char(list(i).Event), {'ExceptionThrown', 'VerificationFailed', 'AssertionFailed', ...
                    'AssumptionFailed', 'FatalAssertionFailed'}))
                txt = strtrim(regexprep(char(list(i).Report), '\s+', ' '));
                break;
            end
        end
    catch
    end
    if numel(txt) > 300
        txt = [txt(1:300) '...'];
    end
end
