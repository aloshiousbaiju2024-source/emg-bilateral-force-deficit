# EMG and bilateral force deficit (MATLAB)

MATLAB scripts from a course project on the **bilateral force deficit (BFD)**:
maximal force produced with both legs together is lower than the sum of the
forces produced by each leg alone. The scripts compare unilateral and bilateral
maximal voluntary contractions (MVC) of two participants (PO1, PO2) using the
force signal and high-density surface EMG of the rectus femoris (RF) and
vastus lateralis (VL).

## What the scripts do

| Script | Purpose |
|---|---|
| `bfd_plot.m` | Peak force of left plus right unilateral MVC versus bilateral MVC for both participants, BFD in percent, line plot. |
| `rf_right_mvc_force_emg.m` | Right RF: finds the MVC window, computes MVC force and the change between conditions, then EMG RMS per channel (band-pass 30-600 Hz) and mean RMS bar plots. |
| `rf_left_trial3_rms_notch.m` | Left RF, trial 3: 50 Hz notch filter, band-pass 30-600 Hz, mean EMG RMS in the MVC window, unilateral vs bilateral. |
| `rf_left_trial3_rms.m` | Same without the notch filter. |
| `rf_left_trial1_rms.m` | Left RF, trial 1, same RMS comparison. |
| `vl_left_trial1_rms.m` | Left VL, trial 1, same RMS comparison. |
| `force_plot_bilateral.m` | Plots the raw left and right force signals of the bilateral trials. |
| `load_data_template.m` | Template that loops over participants and loads the `.mat` files. |

## Processing

1. Force: MVC window chosen by hand from the force plot (or by the highest 500 ms mean).
2. EMG: optional 50 Hz notch, 4th-order Butterworth band-pass 30-600 Hz, zero-phase (`filtfilt`).
3. EMG amplitude: RMS per channel inside the MVC window, averaged over channels.
4. BFD in percent: (sum of unilateral peak forces - bilateral peak force) / sum of unilateral peak forces x 100.

## Example result

For participant PO2 the unilateral peaks were roughly 965 N (left) and 930 N
(right), about 1900 N in sum, against about 1210 N bilateral, a BFD of 36.1 %.

## Data

The recordings (`.mat` files, about 27 MB each) are not included. The scripts
expect variables such as `EMG_signal_RFleft`, `Force_signal_left`,
`Force_signal_right` and `fsamp`. Folder paths at the top of each script are
hard-coded to a local Windows folder and need to be changed.

## Known issues (work in progress)

- MVC window indices are hard-coded and were picked by eye.
- A few trial scripts still contain copy-paste leftovers, for example both
  participants load the PO2 bilateral file, and some titles say "Right RF" in a
  left-leg script. Check file names and titles before reusing them.
- Only two participants, so no statistics.
