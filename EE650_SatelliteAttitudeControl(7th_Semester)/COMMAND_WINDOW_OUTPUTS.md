# EE650 command-window output reference

This file records the two command-window transcripts supplied by the project owner. They are reference outputs, not claims that the current MATLAB source was executed in this environment. Numerical values are retained as supplied.

## Original workspace: `run_project`

```text
>> run_project

=== EE650 Fault-Tolerant LQG Reaction-Wheel Project ===
G rank = 3, cond(G) = 1.0607
One-wheel-fault condition numbers: 2.045 2.045 2.045 2.045
Discrete controllability rank = 6/6
Discrete observability rank   = 6/6

--- STUCK-ZERO CASE ---

Healthy
  Peak attitude error          : 1.4147 deg
  RMS attitude error           : 0.1666 deg
  Post-fault RMS attitude      : 0.0033 deg
  Max wheel speed              : 739.194 rad/s
  Max wheel momentum           : 0.073919 Nms
  Saturation fraction          : 0.0280
  Detection time               : NaN s
  Detection delay              : NaN s
  Correct isolation             : 0
  Recovery time after detection: NaN s

Fault / no reconfiguration
  Peak attitude error          : 1.4139 deg
  RMS attitude error           : 0.1667 deg
  Post-fault RMS attitude      : 0.0028 deg
  Max wheel speed              : 749.413 rad/s
  Max wheel momentum           : 0.074941 Nms
  Saturation fraction          : 0.0284
  Detection time               : 150.500 s
  Detection delay              : 0.500 s
  Correct isolation             : 1
  Recovery time after detection: 0.000 s

Fault / FDI + reconfiguration
  Peak attitude error          : 1.4129 deg
  RMS attitude error           : 0.1668 deg
  Post-fault RMS attitude      : 0.0032 deg
  Max wheel speed              : 739.499 rad/s
  Max wheel momentum           : 0.073950 Nms
  Saturation fraction          : 0.0282
  Detection time               : 150.500 s
  Detection delay              : 0.500 s
  Correct isolation             : 1
  Recovery time after detection: 0.000 s

--- RUNAWAY CASE ---

Runaway / no reconfiguration
  Peak attitude error          : 1.4135 deg
  RMS attitude error           : 0.1661 deg
  Post-fault RMS attitude      : 0.0100 deg
  Max wheel speed              : 760.716 rad/s
  Max wheel momentum           : 0.076072 Nms
  Saturation fraction          : 0.0276
  Detection time               : 150.500 s
  Detection delay              : 0.500 s
  Correct isolation             : 1
  Recovery time after detection: 0.000 s

Runaway / FDI + shutdown + reallocation
  Peak attitude error          : 1.4146 deg
  RMS attitude error           : 0.1667 deg
  Post-fault RMS attitude      : 0.0039 deg
  Max wheel speed              : 748.068 rad/s
  Max wheel momentum           : 0.074807 Nms
  Saturation fraction          : 0.0277
  Detection time               : 150.500 s
  Detection delay              : 0.500 s
  Correct isolation             : 1
  Recovery time after detection: 0.000 s

Saved EE650_results.mat
Project complete. Use the generated figures in the report.
```

## Updated MATLAB workspace: `run_ee650_project`

```text
EE650 reaction-wheel fault-tolerant attitude-control project
Geometry rank: 3, condition number: 1.06066
Controllability rank: 6/6, observability rank: 6/6

Running healthy
healthy
  Peak attitude error: 0.005195 deg
  RMS attitude error: 0.001898 deg
  Post-fault RMS attitude error: 0.001347 deg
  Maximum wheel torque: 0.012538 N m
  Maximum wheel momentum: 0.065648 N m s
  Torque saturation fraction: 0.0000
  Detection delay: NaN s
  Isolated wheel: 0

Running stuck_zero_reconfigured
stuck_zero_reconfigured
  Peak attitude error: 0.005999 deg
  RMS attitude error: 0.002415 deg
  Post-fault RMS attitude error: 0.002087 deg
  Maximum wheel torque: 0.012510 N m
  Maximum wheel momentum: 0.065712 N m s
  Torque saturation fraction: 0.0000
  Detection delay: 0.300 s
  Isolated wheel: 2

Running stuck_zero_no_reconfiguration
stuck_zero_no_reconfiguration
  Peak attitude error: 0.015660 deg
  RMS attitude error: 0.008028 deg
  Post-fault RMS attitude error: 0.012297 deg
  Maximum wheel torque: 0.012427 N m
  Maximum wheel momentum: 0.065663 N m s
  Torque saturation fraction: 0.0000
  Detection delay: 0.300 s
  Isolated wheel: 2

Running runaway_reconfigured
runaway_reconfigured
  Peak attitude error: 28.858535 deg
  RMS attitude error: 7.378746 deg
  Post-fault RMS attitude error: 11.658090 deg
  Maximum wheel torque: 0.020000 N m
  Maximum wheel momentum: 0.799622 N m s
  Torque saturation fraction: 0.0450
  Detection delay: 0.200 s
  Isolated wheel: 2

Running effectiveness_loss_reconfigured
effectiveness_loss_reconfigured
  Peak attitude error: 0.005576 deg
  RMS attitude error: 0.002200 deg
  Post-fault RMS attitude error: 0.002042 deg
  Maximum wheel torque: 0.012553 N m
  Maximum wheel momentum: 0.065639 N m s
  Torque saturation fraction: 0.0000
  Detection delay: 0.400 s
  Isolated wheel: 2

Running bias_reconfigured
bias_reconfigured
  Peak attitude error: 7.565208 deg
  RMS attitude error: 1.686687 deg
  Post-fault RMS attitude error: 2.664888 deg
  Maximum wheel torque: 0.012552 N m
  Maximum wheel momentum: 0.399867 N m s
  Torque saturation fraction: 0.0000
  Detection delay: 0.200 s
  Isolated wheel: 2

Saved EE650_MATLAB_results.mat and EE650_metrics.csv
```

## Interpretation note

The two transcripts come from different implementations and parameter/controller configurations. They are preserved side-by-side and must not be merged into one numerical result set or treated as directly comparable without reconciling model assumptions, fault definitions, reference profiles, simulation duration, and metric definitions. In particular, the updated transcript reports large attitude excursions and wheel momentum for runaway and bias cases; those are failure indicators, not successful fault-tolerant recovery.
