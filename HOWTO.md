# How to use the Parameter Explorer

Needs MATLAB R2020b or newer (tested on R2026a). No toolboxes.

## 1. Start the app

1. Open MATLAB and set the **Current Folder** to this project folder (the one containing `paramExplorer.m`).
2. In the Command Window, type `paramExplorer` and press Enter.

## 2. Use the window

| Part | What it does |
|---|---|
| **Function** dropdown | Choose which function to explore. |
| Sliders and number boxes | Drag a slider or type an exact value. The plot updates straight away. |
| Option lists | Pick a text option or true/false. |
| Grey lines | Fixed inputs (data, settings, objects), shown with their size, type and where they came from (workspace, file or fixed). |
| **Pin** | Keeps a copy of the current plot below the live one, labelled with its values. Pinned plots use the same axis scale as the live plot, so they are easy to compare. Up to 10. |
| **Clear** | Removes all pinned plots. |
| **Run** | Reloads data files and workspace variables, then plots again. For slow functions this is the only way to update. |

Messages appear under the buttons. When your own code fails, the full MATLAB error is also printed in the Command Window.

## 3. Add your own function, step by step

### Step 1: Check your files

You need two MATLAB **functions** (not scripts). You do **not** change them to use this app.

| File | What it must do | Example |
|---|---|---|
| Simulate function | Take inputs, return results. | `function [est, gt] = noisy_data(raw_data, SNR, CFO)` |
| Plot function | Take the results and draw **one figure**. Any number of subplots, legends, colorbars. | `function plot_noisy_data(est, gt)` |

Only have one function that computes *and* plots? That works too, see recipe 4.8. Only have a script? See recipe 4.11. Before adding a function, check section 6 (Limitations) for things that need installing or a small change.

### Step 2: Know where the files are

They can stay in your own project folder, anywhere on your computer, together with their data files and helper functions. You will point the app at that folder.

### Step 3: Add a block to `functionRegistry.m`

Open `functionRegistry.m`, copy one of the existing blocks (from `e = struct();` to `registry{end+1} = e;`), paste it right after the last `registry{end+1} = e;` line, and edit it:

```matlab
    e = struct();
    e.name     = 'Noisy constellation';                % name shown in the dropdown
    e.folder   = 'C:\Users\kartik\research\cfo';       % folder that holds your files
    e.simulate = 'noisy_data';                         % simulate function name (no .m)
    e.plot     = 'plot_noisy_data';                    % plot function name (no .m)
    e.inputs   = {                                     % one line per input, in order
        fromWorkspace('raw_data')                      % input 1: raw_data, fixed
        slider('SNR',      0,    30, 15,  1, 'dB')     % input 2: SNR
        slider('CFO', -10000, 10000,  0, 10, 'Hz')     % input 3: CFO
    };
    registry{end+1} = e;
```

`e.folder` can be a full path (`'C:\...'` on Windows, `'/Users/...'` on Mac) or a path relative to this project folder (`'functions/noisy_data'`).

### Step 4: Describe each input

`e.inputs` has **one line per input of the simulate function, in the same order** as in its `function` line. Choose a type for each:

| Your input is... | Write | Example |
|---|---|---|
| A number to tune | `slider(label, min, max, default, step, unit)` | `slider('SNR', 0, 30, 15, 1, 'dB')` |
| One of a few options (text, numbers, true/false) | `choice(label, {options}, default)` | `choice('Mode', {'fast', 'exact'})` <br> `choice('Use filter', {true, false})` |
| Any variable you have in the MATLAB workspace: a string, a struct, an array, an object of your own class | `fromWorkspace('variable')` <br> `fromWorkspace('variable', 'file.mat')` | `fromWorkspace('raw_data')` <br> `fromWorkspace('modem')` |
| Data saved in a `.mat` file | `fromFile('file.mat')` <br> `fromFile('file.mat', 'variable')` | `fromFile('raw_data.mat')` |
| A fixed number, text or struct written in the registry | `constant(value, label)` | `constant(1e4, 'fs')` <br> `constant(struct('duration', 10), 'settings')` |

Details:

- **slider:** `default`, `step` and `unit` can be left out (default = middle, step = 1/100 of the range). If `min` and `step` are whole numbers, the value is always a whole number. The number box accepts any value inside the range.
- **choice:** `default` can be left out (the first option is used).
- **fromFile:** the file is looked for in `e.folder` first. Without a variable name, the file's only variable is used, or the one named like the file.
- **fromWorkspace:** create or load the variable first, any way you like (e.g. `modem = MyModem('qpsk');`, or double-click a `.mat` file), then choose the function or press **Run**. It is passed to your function as it is. If you change it later, press **Run** to use the new value. With a file name as well, `fromWorkspace('raw_data', 'raw_data.mat')`, the file is used whenever the variable is not in the workspace.
- **constant:** the value is created when the app starts, before your folders are on the path, so it cannot create objects of your own classes. Use `fromWorkspace` for those.

### Step 5: Save and restart

Save `functionRegistry.m`, close the Parameter Explorer window, and run `paramExplorer` again. Your function is now in the dropdown. If something is wrong, the message under the buttons says which line to fix (see section 7).

## 4. Recipes for different kinds of function

**4.1 One output, plot takes only that output.** Nothing extra to do.
`function y = sim(a, b)` and `function draw(y)`.

**4.2 The plot also needs parameter values**, e.g. for its title. Nothing extra to do: if the plot function has more inputs than the simulate function has outputs, the extra ones are filled with the slider and option values, in order.
`plotOFDMRangingResults(rangingErrors, snr_dB, bandwidthMHz)` gets the SNR and Bandwidth values automatically.

**4.3 The plot needs different or reordered parameter values.** List the input numbers it needs: `e.plotArgs = [3 2];` passes input 3, then input 2, after the outputs.

**4.4 Several outputs.** Nothing extra to do. All outputs are passed to the plot function in order: `[t, x, v] = sim(...)` → `draw(t, x, v)`.

**4.5 Data from a file.** Put the `.mat` file in `e.folder` and use `fromFile('data.mat')`. If your function loads the file itself (e.g. `load('data/x.mat')`), nothing extra is needed: your functions run with `e.folder` as the current folder.

**4.6 An object, string or struct that does not change** (e.g. a modem object, a configuration struct, a mode name). Create it in the workspace and use `fromWorkspace('name')`; this works for any type, including your own classes. For a simple value you prefer to keep in the registry, use `constant(...)`.

**4.7 Optional inputs you do not need to set.** Leave the trailing ones out of `e.inputs`; your function receives fewer inputs, exactly as if called by hand.

**4.8 One function that computes and plots.** Put it in `e.simulate` and set `e.plot = '';`.

**4.9 A slow function.** Add `e.liveUpdate = false;`. Sliders then only update the values, and the plot is made when you press **Run**.

**4.10 Helper functions in other folders.**
- Several folders: `e.folder = {'C:\work\cfo', 'C:\work\common'};` (the first one is the current folder while your code runs).
- A folder and all its subfolders: `e.folder = genpath('C:\work\cfo');`
- Folders are added to the MATLAB path only while that function is selected, and removed when you switch or close the app.

**4.11 You have a script, not a function.** Turn it into a function: add a `function` line at the top, and turn the values you want to tune into inputs.

```matlab
% Before: myScript.m              % After: myScript.m
snr = 10;                         function myScript(snr, bw)
bw  = 20;                             data = simulateSomething(snr, bw);
data = simulateSomething(snr, bw);    figure; plot(data);
figure; plot(data);               end
```

Then use it as in 4.8 (`e.simulate = 'myScript'; e.plot = '';`).

**4.12 Subplots, `tiledlayout`, legends, colorbars.** Nothing to do. Subplots are laid out in the same grid as in your figure, each with its own space, so titles and labels do not overlap. Axes placed on top of each other on purpose (e.g. an inset) keep their original layout.

**4.13 An anonymous function** as `e.simulate` (e.g. `@(a, b) myFun(a, b, 3)`): add `e.numOutputs = 2;` if it returns more than one output.

## 5. Included examples

| Function | Folder | Shows |
|---|---|---|
| OFDM ranging | `functions/ofdm_ranging` | Three sliders; plot gets the SNR and Bandwidth values for its titles; two subplots. |
| Noisy constellation | `functions/noisy_data` | A fixed input (`raw_data`) taken from the workspace, before two sliders. |
| Damped oscillator | `functions/damped_oscillator` | A fixed settings struct, three sliders and an option list; three outputs; three subplots, one spanning the full width, with a legend. |

`plotOFDMRangingResults.m` has one change from the original: `cdfplot` is replaced with the same calculation using `stairs`, so it runs without the Statistics and Machine Learning Toolbox.

The noisy constellation uses `fromWorkspace('raw_data', 'raw_data.mat')`: if a variable `raw_data` exists in your workspace, that is used; otherwise it is loaded from `raw_data.mat`. The grey line under **Function** shows which one was used.

## 6. Limitations

The app runs your code exactly as written. So it works whenever your code would work if you typed the same calls in the Command Window on that computer, and fails where that would fail.

### 6.1 Code that depends on the computer it runs on

These are like the `cdfplot` case: the code is correct and runs on one computer, but fails on another because of what is installed or set up there. The app cannot fix these; install what is missing, or change the code.

| Cause | Typical error | What to do |
|---|---|---|
| **Toolbox not installed.** Your code calls a function from a MATLAB toolbox, e.g. `cdfplot`, `normpdf` (Statistics and Machine Learning), `awgn`, `qammod` (Communications), `butter`, `pwelch` (Signal Processing), `tf`, `lsim` (Control System). The app itself needs no toolbox. | `Undefined function 'cdfplot' for input arguments of type 'double'.` | Type `ver` to see installed toolboxes and `which cdfplot` to see where a function comes from. Install the toolbox (Home → Add-Ons), or replace the call with core MATLAB code. This is the one change made to the OFDM example (section 5). With the toolbox installed, the original file works unchanged. |
| **Toolbox installed, but no free licence** (shared network licences). | `License checkout failed.` | Try again later, or ask for a licence. |
| **Older MATLAB.** Your code uses a function added in a newer release than the one running. The app needs R2020b or newer. | `Undefined function ...` | Use a newer MATLAB, or replace the call. The function's documentation page says when it was introduced. |
| **Helper function in a folder not in `e.folder`**. | `Undefined function 'myHelper' ...` | Add that folder to `e.folder` (recipe 4.10). |
| **Absolute file paths** in your code, e.g. `load('C:\Users\kartik\data.mat')`. Works only on the computer where that path exists. | `Unable to find file or directory ...` | Use paths relative to `e.folder` (e.g. `load('data.mat')`), or pass the data in with `fromFile`. |
| **Data file missing.** A `.mat` or data file was not copied with the code. | `Data file not found ...` or `Unable to find file ...` | Copy it into `e.folder`. |
| **Relative paths that expect another current folder**, e.g. `load('../data/x.mat')` written for running from a different folder. | `Unable to find file ...` | Make that folder the first entry of `e.folder`; your code runs with it as the current folder. |
| **Compiled MEX files** built for another operating system (`.mexw64` is Windows only, `.mexmaca64` Mac only). | `Undefined function ...` or `Invalid MEX-file ...` | Rebuild the MEX file for this computer, or use the `.m` version. |
| **Upper/lower case in names.** Mac and Linux treat `noisyData` and `noisydata` as different names; Windows may not. | `cannot find noisydata.m` | Write names exactly as the file name. |
| **Same name as another function.** Your function or helper is named like a MATLAB function or like a file in another project (e.g. `filter.m`, `plot.m`), so the wrong one runs. | Wrong results, or errors from inside a MATLAB function | Rename your file (and its `function` line). |
| **Setup done elsewhere.** Your code expects variables or globals created by a startup script, or by running something first. | `Unrecognized function or variable ...` | Run that setup first, or pass the value in with `fromWorkspace` / `fromFile`. |
| **External programs or other languages** (`system(...)`, `py.*`, Excel via `actxserver`). | Varies | Install and set them up on this computer too. |

### 6.2 Code that needs a small change

The cases below do not fit how the app calls functions. The simplest change is a short **wrapper function** saved in your own folder, which calls your original function in the form the app expects. Your original files stay untouched:

```matlab
% myPlotForGui.m (new file in your folder)
function myPlotForGui(y, snr)
    myPlot(y, snr, 'Results');     % add the extra value the app cannot pass
end
```

Then use `e.plot = 'myPlotForGui';` in the registry. The same idea works for the simulate function.

| Does not work as is | What to do |
|---|---|
| A **script** (no `function` line) | Turn it into a function (recipe 4.11). |
| The plot function needs a value that is neither an output nor an input of the simulate function (e.g. a title text, a setting only the plot uses) | Wrapper that adds the value. |
| The plot function needs the outputs in a different order, or not the first ones | Wrapper that reorders them. |
| The plot function opens **more than one figure** | Only the last one is shown. Put everything in one figure with subplots, or register each figure as a separate function. |
| A tunable input that is a **vector or matrix** (e.g. a list of frequencies) | Sliders take single numbers. Use `choice` with a few preset vectors (shown by their size), or a wrapper that builds the vector from a number. |
| Code that **waits for the user**: `input`, `ginput`, `keyboard`, `pause` without a time, file or question dialogs | The app would stop and wait. Replace these with inputs. |
| An **animation** (a plot redrawn in a loop) | Only the last frame is shown. |
| Figure-level extras: `annotation` text boxes and arrows, `sgtitle`, two y-axes (`yyaxis`), custom click callbacks | May not appear or may look different. Put text in an axes `title` instead. Zoom and pan still work. |
| Fixed axis limits (`xlim`, `ylim`) in the plot function | Parts of the plot can fall outside the limits at some values. Remove them to let MATLAB choose. |

Also note: functions that use random numbers (`rand`, `randn`) give a new random result on every run, so the plot changes slightly even when the values stay the same.

## 7. If something goes wrong

| Message | What to do |
|---|---|
| `cannot find X.m (e.simulate)` | Check the function name (no `.m`) and that `e.folder` is the folder containing the file. |
| `folder not found` | Check the path in `e.folder`. On Windows it looks like `C:\...`. |
| `X takes 3 input(s), but e.inputs lists 4` | Give one line per input, in order. |
| `Not enough input arguments. Check that e.inputs lists every input...` | An input line is missing, or inputs are in the wrong order. |
| `Variable "x" is not in the MATLAB workspace` | Create or load it in the Command Window (or double-click its `.mat` file), then press **Run**. |
| `... contains several variables` | Name the one you want: `fromFile('data.mat', 'name')`. |
| `slider "X" has default ... outside [...]` | Make the default lie between min and max. |
| `Undefined function ...` inside your code | A helper folder is missing from `e.folder`, a toolbox is not installed (e.g. `cdfplot`), or the MATLAB release is too old. See section 6.1. Typing `which name` shows whether MATLAB can find a function. |
| `The plot function did not draw anything` | Check that the plot function actually plots. |
| `Could not read functionRegistry.m` | A typing mistake in `functionRegistry.m`, e.g. a missing bracket or quote. The rest of the message says where. |
| Plot looks empty at some values | The plot function may set fixed axis limits (`xlim`, `ylim`). |

## 8. See the plots without the GUI

To compare with the usual way of running the functions, type `compare_plots` in the Command Window (Current Folder = this project folder). It opens two ordinary figure windows, one OFDM ranging plot and one noisy constellation plot, using the same starting values as the GUI, and prints the commands it runs. Close them with `close all`.
