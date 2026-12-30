# Stimulation-evoked EMG: from NSx recordings to channel-level features

[简体中文](README.md) | **English** · [Project overview](../README.en.md)

This directory preserves two independent historical workflows. They differ in EMG units, the definition of latency, the order of spatial rows, and the number of stimuli analyzed. **Do not pool their outputs directly.** These are representative implementations; the archive does not establish which version was used in the final experiment.

## Before you run

- Use MATLAB and configure Blackrock NPMK separately. Check that `which openNSx` resolves to the intended reader. The waveform segment workflow also requires Signal Processing Toolbox and `prctile`. The repository does not distribute third-party code, data, or results.
- Use a local input directory for one animal at a time. Each Y coordinate has its own subdirectory (use `000` for zero). Within each subdirectory, pair files by X coordinate, e.g., `datafile000.ns4` and `datafile000.ns2`. The numbers run from 000 to 400 in steps of 40. Choose a new output directory outside the repository.
- Check the acquisition records first. Both workflows read row 1 of NS4 at 10 kHz, keeping stimulus samples above 1000 at least 250 ms apart. They read rows 1, 3, …, 15 of the NS2 matrix at 1 kHz. If recording paused or files contain multiple segments, check time alignment first. The segment workflow selects the first NS4 segment whose absolute signal exceeds the threshold but always uses the first NS2 segment. These segments may not align. The legacy workflow assumes a single matrix per file.

## Waveform segments (`segments`)

Start MATLAB in the repository root. Set `rawDir` and `outDir` to absolute local paths.

```matlab
addpath(fullfile(pwd,'emg','segments'))
fullsingal_abstract(rawDir, outDir)
% Check for eight complete channel sheets at each position before continuing:
Area_Under_the_Curve(outDir)
maximum_amplitude_latency(outDir)
```

1. `fullsingal_abstract` retains the original filename spelling. It assumes ¼ µV per count, divides by 4, applies a 10–250 Hz Butterworth bandpass filter (`butter`, order parameter 4) forward and backward, then takes the absolute value. Adjust the scaling first if the reader already converts the units. At each position, the script extracts 150 samples for each of the first 5 stimuli, padding with zeros if the recording ends early. Each worksheet represents one channel, with one stimulus per row.
2. `Area_Under_the_Curve` calculates percentiles across each worksheet and examines all rows. The window starts at the first sample in columns 10–60 that reaches the 70th percentile. It ends at the first sample in columns 60–100 that reaches the 50th percentile, or at column 100 if none does. For each valid window, the script calculates the mean and the area using `trapz`, then averages each measure across rows. It writes `averageOfAverages` and `averageOfAUCs`. Area is integrated over sample indices, not seconds. The 93rd percentile does not filter rows in this version.
3. `maximum_amplitude_latency` uses only the first 100 samples of the first **4** stimuli. It calculates the range and the column index of the absolute peak divided by 1000, then averages each measure across rows. It writes `averageOfmaximum_amplitude` and `averageOflatency`. The range comes from the rectified waveform, not the peak-to-peak amplitude of the original biphasic signal. Here, latency means time to peak, not time to threshold crossing.

Each of the four output workbooks contains one 13 × 11 sheet per channel. Y descends from 2800 to −2000; X increases. The AUC script checks the first filename in each folder to decide whether to use numeric-only names. The peak-time script recognizes only the `datafile` prefix. Missing files can leave blank cells, so a completion message alone does not establish success. The archive preserves differences in stimulus counts across scripts. Check the acquisition batch before comparing results; do not assume a common count of 4, 5, or 6.

## Direct analysis of recorded counts (`legacy`)

```matlab
addpath(fullfile(pwd,'emg','legacy'))
test_features()  % Synthetic pulses only; no NPMK required
micedataana(rawDir, anotherNewDir)
```

The default grid is 12 × 11. Y increases from −2000 to 2400, and X also increases. The script writes `latencyresult`, `mavresult`, `maxresult`, and `minresult`, with one sheet per channel. For each Y position, the mean row (marked 555) precedes the rows for the first 5 stimuli. This workflow uses the reader's values without further division by 4 or filtering.

- `latency`: within 100 ms of the stimulus, find the first sample with an absolute value above 50 and divide its one-based window index by 1000. The function returns 0 for no detection or an out-of-bounds window.
- `mavcac`: after a 20 ms delay, sum the absolute values over a 70 ms window and divide by the sampling rate. This is not the mean absolute value. `maxmin` finds the signed extrema over a 50 ms window after the same delay. Both functions include both endpoints and ignore their threshold argument.
- Missing measurements can also appear as 0. Check warnings and input completeness before treating a zero as a genuine absence of response.

## Versions and changes

These SHA-256 prefixes identify the original source files, not the edited copies: segment extraction `76E51A34`, all-row AUC `5263041E`, peak time `F1600491`, legacy driver `1A9E0834`, latency `2A76B577`, integration `7F0BD90D`, and extrema `AC99D78A`. Other versions use different grids, stimulus counts, or time windows. This directory omits per-animal copies.

The archived functions take arguments instead of using fixed paths or file dialogs. They no longer delete worksheets via Excel COM and guard against overwriting results. The segment workflow clears stimulus state between files and reports and skips recordings with fewer than 5 stimuli. The legacy workflow resets output buffers for each channel and explicitly retains 0 when latency calculation fails. These changes can affect results for incomplete or invalid inputs. Historical results have not been reproduced here.
