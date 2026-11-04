# Presentation script (Group 30)

4 minutes + 2 minutes Q&A. Our deck is `Group30_Presentation_v2.pptx` (10 slides). The same text is in the speaker notes of each slide.

| Slide | Speaker | Time |
|---|---|---|
| 1. Intro | Yash | 0:25 |
| 2. The problem, and why MATLAB | Yash | 0:20 |
| 3. How it works | Garv | 0:23 |
| 4. Before and after | Garv | 0:18 |
| 5. Three ways to run a function | Garv | 0:18 |
| 6. Pin runs and compare them | Bhavay | 0:15 |
| 7. Demo (video, 1:00) | Ananya | 1:00 |
| 8. Tools used, and how we tested | Bhavay, then Khushi for the AI tools line | 0:27 + 0:07 |
| 9. Our experience | Khushi | 0:27 |
| 10. Thank you / Q&A | Everyone | - |
| **Total** | | **about 4:00** |

This is tight, so rehearse it once with a timer. If we run over, Yash can skip the second sentence of slide 2, or trim a few seconds of the video in PowerPoint (Playback > Trim Video).

## Script

**Slide 1, Yash.**
So, have you ever used MATLAB? Then you know this: you change one number, say the SNR, run it again, and a new figure window pops up. Five runs, five windows, and no idea which plot was which.
Hi, we are Group 30, and this is the Parameter Explorer: a GUI to tune any MATLAB simulation with sliders and compare the runs. Our PoC is Prof. Kartik Patel.

**Slide 2, Yash.**
Why MATLAB? Our PoC's research code, like OFDM ranging, is in MATLAB, but nothing in MATLAB lets you tune any function's inputs and keep earlier runs to compare.
So the goal was: change a value, see the plot update, and compare labelled runs, without touching the original code. Garv will explain how.

**Slide 3, Garv.**
Our final version is automated in one sense: none of the original MATLAB files need to change at all. Keep them in their folder, give the path, and edit just one file, functionRegistry.m: the folder, the two function names and one line per input, like this OFDM entry. paramExplorer then runs the functions and copies their figure into its window.

**Slide 4, Garv.**
Here is the difference. On the left, the usual way: a new window every run, and the values only in the code. On the right, our window: drag SNR and the plot updates, and the pinned run below keeps its values on the same scale.

**Slide 5, Garv.**
Based on the PoC's feedback in our latest meeting, we added three run modes, each set with one line in the registry. Slider mode updates while you drag. Run-button mode waits for Run, for slow functions. And live mode keeps re-running between Start and Stop, for live measurements. Over to Bhavay.

**Slide 6, Bhavay.**
The other main feature is Pin. It keeps a copy of the whole figure, labelled with its values and on the same scale, so runs compare directly. That covers the consistent-legend part of the problem statement. Ananya will show the demo.

**Slide 7, Ananya (talk over the video).**
First, without the GUI: we go into our project folder and into the PoC's OFDM folder, and these are his two files. We call the simulate and plot functions by hand, and a figure window opens. We change the SNR and run again, and a second window opens, with no record of which value was which. This is the only file we edit, functionRegistry.m: one short entry for his function. Now we type paramExplorer. Drag SNR and the plot updates; type an exact bandwidth. We pin, change SNR and pin again, and now we can compare. Here is the damped oscillator in Run-button mode: the slider does nothing until we press Run. And the live sensor: Start, and the plot keeps moving by itself, even when we change the noise; Stop. Bhavay will cover the tools and testing.

**Slide 8, Bhavay.**
Everything is plain MATLAB, so no extra toolbox is needed. We tested with MATLAB's testing frameworks, using the real window like a user would. The main tests: sliders redraw the plot, pins keep their values, the plotted numbers exactly match a direct run, and closing leaves MATLAB as it was. 71 of our 73 tests pass; the 2 failures are known limitations. Full details are in our Test Phase 1 and 2 reports, already submitted. Khushi, over to you.

**Slide 8, Khushi (last line, then next slide).**
We also used AI tools, Claude and ChatGPT, for debugging, automated testing and refining code, and checked everything ourselves.

**Slide 9, Khushi.**
Working as a team, we followed the same loop every week: split the work, implement it, test it, then ask the PoC for feedback.
The most interesting moment was our latest meeting. We asked sir to meet in person for overall feedback, and instead he cloned our repository and tested it on a random function of his own. We never expected that. It worked, so we were really relieved.
Thank you, we are happy to take questions.

**Slide 10, everyone (Q&A).**
Suggested split: the idea or the PoC, Yash; how it works, the registry and run modes, Garv; Pin, testing and tools, Bhavay; the demo and the examples, Ananya; docs, AI tools and our experience, Khushi.

## Who did what (if the professor asks)

One line each, taken from the Individual Contributions sections of the Week 2 to Week 4 reports. In Week 1 everyone studied MATLAB GUIs and made an early prototype.

| Member | Contribution |
|---|---|
| Yash Goyal | Led the implementation and put the parts together: copying the plot into the GUI, per-function folders and fixed inputs, the three run modes and the clean-up on closing; main contact with the PoC. |
| Garv Singhal | The function registry and how inputs are described (sliders, option lists), plus the checks and clear error messages for registry and run-mode mistakes. |
| Bhavay Goyal | Pin, Compare and Clear, with matching axis scales and the scrollable layout for pinned plots; tested pinning and live runs. |
| Ananya Patel | Researched how MATLAB copies figures, built the damped oscillator and live sensor examples, and tested outside folders and workspace inputs (objects, strings, structs). |
| Khushi Garg | The how-to guide and README, the comparison script `compare_plots.m`, and the clean-up explanation for the PoC. |

## The demo video

Slide 7 plays our real screen recording of MATLAB (`Group30_Demo.mp4`, exactly 1:00, no sound, so Ananya talks over it). It is our recording of `demo/runDemo.m`, trimmed to one minute: the typed commands and the registry play at 0.9x, so the typing looks natural, and the GUI part plays at 1.2x. `runDemo` types each command into the Command Window and drives `paramExplorer` by itself. Click the video to start it.

| Time (about) | What the video shows |
|---|---|
| 0:00 to 0:23 | Without the GUI: `cd project-group-30`, `cd functions/ofdm_ranging`, `ls` (the PoC's two files), simulate and plot at SNR 15 and then 25: two separate figure windows |
| 0:23 to 0:26 | `close all`, `edit functionRegistry.m`: the OFDM entry, the only file we edit |
| 0:26 to 0:41 | `paramExplorer`: SNR dragged down, Bandwidth typed as 250, Pin, SNR raised, Pin again |
| 0:41 to 0:51 | Damped oscillator (Run button): slider moved, nothing runs, then Run |
| 0:51 to 1:00 | Live sensor: Start, the plot keeps moving, Noise level changed, Stop |

To record it again: in MATLAB, go to the project folder, type `addpath demo`, start a full-screen recording (Mac: Cmd+Shift+5), type `runDemo`, and do not touch anything until the window closes.

## Likely questions

| Question | Short answer |
|---|---|
| Do you need to change the PoC's code? | No. None of the original MATLAB files change. Keep them in their folder, give the path, and add one entry in `functionRegistry.m`. |
| How do you show his plot inside your window? | His plot function draws in a hidden figure; we copy its axes, legends and colorbars into our window and delete the hidden figure. |
| Can inputs be objects? | Yes. `fromWorkspace('name')` passes any workspace variable, including objects of his own classes. |
| What happens when the window is closed? | Folders added to the path are removed, the live timer is stopped, hidden figures are deleted. Workspace variables are only read, so they stay. |
| What does not work? | Plot functions that open two figures (only the last is shown), and code that needs a toolbox that is not installed. Both are listed in HOWTO.md. |
| Why not App Designer? | Plain `.m` code is easier to read, change and keep on GitHub, and it works for any function, not one app per function. |
| How did you use Claude and ChatGPT? | As helpers for debugging, automated testing and refining code. We worked out the requirements with the PoC, ran every test ourselves in MATLAB and checked the results. |
| What were your main tests? | Phase 1 (50 tests, does every feature work): dragging a slider updates the value and redraws the plot, pinned runs stay labelled and on the same scale, Run-button and live mode, input types including custom objects, and clear messages for registry mistakes. Phase 2 (23 new tests, is it correct, reliable, clean and fast): the numbers in our plots are identical to running the functions by hand (difference 0), the path, folder, timers and workspace are unchanged after closing, the window opens in 0.49 s and updates in 0.11 to 0.20 s. |
| Which tests fail? | 2 known limitations: a plot function that opens two figures (only the last is shown, with a message), and `cdfplot`, which needs a toolbox not installed on our computer. |
| Where is the full test detail? | In our Test Phase 1 and Test Phase 2 reports, already submitted. Every test's expected and observed result is in `tests/results` in the repository. |
| How much code do the tests cover? | 100% of functions and about 87% of statements, with 0 Code Analyzer warnings. |
| Who did what? | See the table above. |
