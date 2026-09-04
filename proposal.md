# Interactive Parameter GUI for MATLAB Simulations

Project proposal / first submission. A 2-page PDF version of this document is at [`docs/Project_Proposal.pdf`](docs/Project_Proposal.pdf).

## 1. Problem Statement

A user may have many independent MATLAB functions or scripts, where each function takes multiple parameters such as x, y, z, time, distance, temperature, or other domain-specific inputs and generates one or more plots.

Currently, to study how the output changes with different parameter values, the user has to manually edit the code, change the parameters, run the function again, and save or compare the resulting plots. Repeating this process for multiple combinations of parameters is time-consuming and makes experimentation and comparison difficult, especially during live demonstrations or lectures.

The goal is to develop a common GUI that can work with multiple MATLAB functions, allowing users to select a function, provide or modify its parameters, run it, and easily visualize and compare the results for different parameter values without repeatedly editing the underlying code.

## 2. What We Understood

From the discussion with the professor:

- He wants a **GUI inside MATLAB itself**, not a separate web app — sliders/controls next to the plot.
- Moving a slider should **re-run the underlying function and update the plot in real time**, without touching the code.
- He needs to **compare multiple parameter settings on the same plot**, each with its own clear, consistent legend entry — so he can tell at a glance which curve came from which parameter set.
- **The function itself is not fixed.** He has, and will keep writing, many different MATLAB functions of his own. The tool must work with *any* function he plugs in, not one hardcoded simulation.
- The tool is primarily for **exploration and teaching/evaluation demos** — find the best-looking parameter set quickly, and justify it visually.

## 3. Proposed Solution

A lightweight, generic **MATLAB GUI app** (built with `uifigure`/App Designer, not a separate framework) that:

1. Lets the professor **register any MATLAB function** by describing its parameters once (name, min, max, default, step) in a simple config.
2. **Auto-generates sliders** for that function's parameters from the config — no GUI coding needed per function.
3. **Re-runs the function and updates the plot live** as sliders move.
4. Has a **"Pin / Compare" button** that freezes the current curve on the axes with a legend label (function name + parameter values) and starts a fresh live curve — so old and new runs sit on the same plot for direct comparison.
5. Has a **"Clear"** button to reset and start a new comparison set.

### Input / Output

| | Description |
|---|---|
| **Input** | A MATLAB function handle + a small parameter spec (name, range, default, step) per parameter |
| **User interaction** | Sliders / numeric fields for each parameter, dropdown to pick which registered function to run, Pin and Clear buttons |
| **Output** | A live-updating plot; pinned curves with consistent, auto-labeled legends for comparison across runs |

## 4. Methodology

- **Config-driven, not code-parsing.** We will not attempt to automatically read arbitrary `.m` files and guess their parameters — that is fragile and out of scope. Instead, adding a new function means writing a few lines describing its parameters. This keeps the tool simple and reliable, matching the "keep it simple" goal.
- **Plain script/function-based `uifigure` app** (not a compiled `.mlapp` visual file) so the whole GUI is plain, readable MATLAB code — easy to version-control, read, and hand-edit.
- **Smooth updates** via slider "value changing" callbacks that update existing plot data (`XData`/`YData`) instead of redrawing the whole figure.
- **Demo functions first**: we will build and test the GUI against 2–3 sample EE-style functions (e.g. a damped oscillator, an RC step response) before wiring in the professor's real functions, so the framework is proven independent of any one function.

## 5. Deliverables

- A MATLAB app (`.m` file(s)) — generic parameter GUI with live sliders, plot, and Pin/Compare/Clear.
- A simple registration template so new functions (including the professor's own) can be added without editing GUI code.
- 2–3 demo functions to validate the tool.
- Short usage instructions (how to launch the app, how to add a function).

## 6. Plan of Action

1. Build GUI skeleton: figure, axes, one dropdown, static demo sliders.
2. Make sliders generic/config-driven for any registered function.
3. Wire up live plot updates on slider movement.
4. Add Pin/Compare (legend) and Clear functionality.
5. Test with demo functions; fix rough edges.
6. Plug in professor's real functions; gather feedback and iterate.
7. Short usage documentation.
