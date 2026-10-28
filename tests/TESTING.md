# Tests

Tests for the Parameter Explorer, written with MATLAB's unit and app testing frameworks. Each test opens the real window, uses it like a user (drag, type, choose, press) and checks what it shows.

The small functions in `cases/` are also useful examples for users; HOWTO.md, section 5.2, lists which one to look at for each kind of function.

## Run them

In MATLAB, with the Current Folder set to the project folder:

```matlab
addpath tests
runTestPhase(1)    % Test Phase 1, about 5 minutes
runTestPhase(2)    % Test Phase 2, about 10 minutes
```

Leave MATLAB alone while the tests run: windows open and close on their own.

## What is tested

| Phase | Areas | Tests |
|---|---|---|
| 1 | Window and controls, Pin and Clear, Run button and the three run modes, kinds of function, input types (fixed and tuned), kinds of plot, folders, error messages, known limitations | 50 |
| 2 | Correctness (GUI against running the functions by hand), live runs in depth, clean-up and termination, speed, stress, code quality. Then all Phase 1 tests again, with code coverage | 23 + 50 |

`testCatalogue.m` lists what each test proves, where the need came from (proposal, PoC feedback or our design), and the expected result. Tests of known limitations are kept even when they fail.

## Results

Saved in `tests/results/phase1` and `tests/results/phase2`. The results of the runs used in the Test Phase 1 and Test Phase 2 reports are kept in the repository:

| File | Contents |
|---|---|
| `results.csv` | One row per test: what it proves, expected, observed, result |
| `summary.csv` | Tests, passed and failed per area |
| `console.txt` | Everything printed while the tests ran |
| `screens/` | Pictures of the window taken during the tests |
| `coverage.xml`, `coverage_summary.txt` | Phase 2: code coverage of `paramExplorer.m`. The full HTML report (`coverage/index.html`) is created locally and not kept in the repository |
| `code_analyzer.txt` | Phase 2: MATLAB Code Analyzer messages |

## Files

| File | Purpose |
|---|---|
| `runTestPhase.m` | Runs a phase and saves the results |
| `Phase1Tests.m`, `Phase2Tests.m` | The tests |
| `ExplorerTestCase.m` | Helpers shared by the tests |
| `testCatalogue.m` | What each test proves |
| `testRegistry.m` | The test functions as registry entries. `paramExplorer(testRegistry)` opens them all to try by hand |
| `testLog.m` | Keeps what each test observed |
| `cases/` | Small sample functions, one folder per kind (basic, inputs, plots, external, errors, limits, runmodes) |
