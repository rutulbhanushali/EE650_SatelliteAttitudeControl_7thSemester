# Combined EE650 package: execution guide

This archive deliberately retains two workspaces because both contain MATLAB files with identical function names but different implementations.

## 1. Original workspace (authoritative baseline)

The exact original files and the original `EE650_results.mat` are under `original_workspace/`.

To reproduce the original baseline, start MATLAB, change the current folder to `original_workspace`, then run:

```matlab
clearvars
close all
addpath(genpath(pwd))
results = run_project;
```

This workspace contains the original five-plot suite: attitude-error comparison, wheel speeds, wheel torques, FDI residuals, and commanded-versus-achieved body torque. It writes `EE650_results.mat` in that folder.

## 2. Updated workspace (expanded implementation)

The MATLAB files at the archive root are the updated implementation. Start MATLAB in the archive root and run:

```matlab
clearvars
close all
addpath(genpath(pwd))
results = run_ee650_project;
```

The updated plotting routine now produces six plot windows: attitude-error comparison, wheel speeds, wheel torques, wheel momentum, FDI residuals, and commanded-versus-achieved body torque. PNG copies are saved in `figures/`. It writes `EE650_MATLAB_results.mat` and `EE650_metrics.csv` in the current folder.

## 3. Do not mix MATLAB paths

Both workspaces define functions with overlapping names (`sat_params`, `build_lqg`, `run_scenario`, `plot_results`, and others). Run each workspace from its own current folder. Do not put both trees on the MATLAB path at the same time. If switching workspaces in an existing MATLAB session, run `restoredefaultpath`, change folder, and add only that workspace's folder tree.

## 4. Included data and references

- `original_workspace/EE650_results.mat`: original user-provided MATLAB results.
- `python_reference/`: independently executable Python reference model and CSV outputs from the earlier reference prototype.
- `COMMAND_WINDOW_OUTPUTS.md`: the two command-window transcripts supplied by the project owner.
- `THEORY_AND_DERIVATIONS.md`, `EXPERIMENTS.md`, `research_matrix.md`, `references.bib`, and other Markdown/BibTeX files: design rationale, derivations, experiment design, and references.
- `SIMULINK_GUIDE.md`: Simulink implementation guide; no compiled `.slx` model is included.

## 5. Execution and verification status

The archive contents and file layout have been checked. The MATLAB source was not executed in MATLAB or GNU Octave in the packaging environment. Therefore, the updated root workspace should be treated as source-complete but not runtime-verified until the commands above are run in a MATLAB installation with Control System Toolbox. The supplied command-window logs are reference transcripts, not fresh execution evidence.
