# MATLAB-Based Interactive Plotter

## Project Details (Project Number 5)

| Role            | Name         | Email                                                       |
| --------------- | ------------ | ----------------------------------------------------------- |
| **Project PoC** | Kartik Patel | [kpatel@iitgn.ac.in](mailto:kpatel@iitgn.ac.in)             |
| **TA**          | Kushal Mehta | [kushal.mehta@iitgn.ac.in](mailto:kushal.mehta@iitgn.ac.in) |

## Description

We generally optimize many parameters and flags to improve performance using MATLAB. For each instance of the parameters, we run simulations and generate figures.

The goal of this project is to develop a tool that:

1. Provides a GUI-based interface where the user can adjust parameters and view the relevant plots.
2. Allows the plots to smoothly update/change as parameter values are modified.
3. Maintains a consistent legend for each test across different plots, making it easier to compare results across simulations.

Please contact the Project PoC for more details.

## Additional Resources

* [YouTube Resource](https://www.youtube.com/watch?v=EyNOE9icNVc)

## Implementation

A MATLAB GUI (`paramExplorer.m`) that works with any registered function:
pick a function, drag its sliders to see the plot update live, and use
**Pin** to keep runs for side-by-side comparison, each labelled with its
parameter values.

A function is added by pointing `functionRegistry.m` at its folder and
listing its inputs (sliders, or fixed values from a `.mat` file, the
workspace, or the registry itself). The user's simulate and plot files are
never edited: the plot function runs exactly as written, and the figure it
draws is copied into the GUI. Functions can live in any folder; that folder
is added to the MATLAB path while the function is in use.

**To run it and add your own function, see [`HOWTO.md`](HOWTO.md).**

### Repository layout

| File | Purpose |
|---|---|
| `paramExplorer.m` | The GUI. Run this. Never needs editing. |
| `functionRegistry.m` | The list of functions and their inputs. The only file to edit when adding a function. |
| `functions/ofdm_ranging/` | Example: OFDM ranging (SNR, bandwidth, trials → CDF and histogram). |
| `functions/noisy_data/` | Example: noisy constellation (fixed `raw_data` taken from the workspace, or from `raw_data.mat` if not there; SNR and CFO sliders). |
| `functions/damped_oscillator/` | Example: damped oscillator (fixed settings struct, three sliders, an option list, three subplots). |
| `compare_plots.m` | Opens one OFDM and one noisy constellation plot the usual way, without the GUI, for comparison. |
| `HOWTO.md` | How to run the app and add a function. |

### Documents

| File | Purpose |
|---|---|
| `Project_Proposal.pdf` | Project requirements. |
| `DesignPlan.pdf` | Design plan. |
| `Week1.pdf`, `Week2.pdf`, `Week3.pdf` | Weekly progress reports. |
