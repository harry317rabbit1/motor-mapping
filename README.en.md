# Motor mapping in mice

[简体中文](README.md) | **English**

Analyze stimulus-evoked joint movements and electromyographic (EMG) responses on both sides of the body. **Choose a workflow based on your input.** These modules do not form a single pipeline. The repository contains no experimental data, trained models, or third-party readers. Use your acquisition and analysis records to select the method for each recording.

## Where to start

| If you have… | Open this guide | Main outputs |
| --- | --- | --- |
| DeepLabCut (DLC) coordinates and a light signal | [Behavior](behavior/README.en.md) | Angle changes per stimulus cycle and joint maps for both sides |
| Blackrock NS2 and NS4 files | [EMG](emg/README.en.md) | Waveform segments, means, areas and peak times, or features from the legacy count-based method |
| 2D matrices with verified row and column order | [Spatial plots and grading](maps/README.en.md) | Bubble plots, topographic maps and overlays of graded responses |
| Muscle maps aligned across worksheets | [Clustering and correlation](clustering/README.en.md) | Principal components, spatial clusters, correlations and cluster-count diagnostics |

## Analysis workflows

Start with [A. Behavior](#a-behavior) or [B. EMG](#b-emg). If you already have matrices, go to [C. Spatial analysis](#c-spatial-analysis). The modules do not automatically convert between grids.

### A. Behavior

[Scripts and input format](behavior/README.en.md) · Choose **one** of V5, V6 and V7. Process different camera views and batches separately, even for the same animal.

```mermaid
flowchart TD
    A["DLC CSV: bilateral landmarks<br/>and light signal"] --> B{"Which method matches<br/>the recording protocol?"}
    B --> C["V5 · Reference lines<br/>Baseline: first light-on frame"]
    B --> D["V6 · Limb orientation<br/>Baseline: first light-on frame"]
    B --> E["V7 · Reference lines<br/>Baseline: mean of 3 pre-onset frames"]
    C --> F["Find the largest angular excursion<br/>per cycle and retain its sign"]
    D --> F
    E --> F
    F --> G[("output.xlsx<br/>Eight joints per cycle")]
    G --> H["Automatic: map_joint_angles.py<br/>Check for exactly 5 cycles per block"]
    G --> I["Manual: table_write_quick.m<br/>Enter 8 values per location"]
    H --> J["Average values with the majority sign<br/>Eight 13 × 10 joint maps"]
    I --> K["Check zeros in unfilled cells<br/>Eight 11 × 9 joint maps"]
```

### B. EMG

[Scripts and example calls](emg/README.en.md) · The segment workflow measures **time to peak** on a rectified waveform. The legacy workflow measures **time to first threshold crossing**. Do not pool these measurements.

```mermaid
flowchart TD
    A["Pair NS4 stimuli with NS2 EMG<br/>Read with NPMK and verify rates and channels"] --> B{"Which processing method<br/>was used?"}
    B --> C["segments · Check units<br/>Bandpass at 10–250 Hz and rectify"]
    C --> D["fullsingal_abstract<br/>First 5 stimuli, 150 samples each"]
    D --> E["Valid windows across all rows<br/>Mean and area under the curve"]
    D --> F["First 100 samples of the first 4 trials<br/>Amplitude range and time to peak"]
    E --> G[("Per-channel summaries<br/>13 × 11, descending Y")]
    F --> G
    B --> H["legacy · Direct counts<br/>No additional scaling or filtering"]
    H --> I["micedataana<br/>Threshold latency, integral of<br/>absolute values and signed extrema"]
    I --> J[("First 5 responses and mean<br/>12 × 11 locations, ascending Y")]
```

### C. Spatial analysis

[Plotting guide](maps/README.en.md) · [Clustering guide](clustering/README.en.md) · Check the [grid dimensions](#check-the-grid) first. **Upstream outputs do not necessarily fit a 12 × 11 template.**

```mermaid
flowchart TD
    A["Joint tables or muscle maps"] --> B{"Do dimensions, orientation and<br/>coordinates match the target script?"}
    B -->|No| C["Stop and check coordinates and missing data<br/>Do not crop, pad or flip automatically"]
    B -->|Yes| D{"What do you want to analyze?"}
    D --> E["Single spatial map<br/>Bubble or topographic plot"]
    D --> F["Joint grading and overlays<br/>Separate the two directions"]
    D --> G["Muscle clustering: align locations<br/>Stack 12 × 11 layers for each muscle"]
    G --> H["Raw dataMatrix<br/>Elbow, Davies–Bouldin and<br/>silhouette diagnostics"]
    G --> I["Standardized zScoreMatrix<br/>Check all-zero locations and NaN masks"]
    H --> J["PCA: retain ≥ 95% of variance<br/>Choose k and run k-means++"]
    I --> J
    J --> K["Map cluster labels back<br/>to stimulation sites"]
```

## Check the grid

| Source | Rows × columns | Row coordinates (step size 400) |
| --- | --- | --- |
| Automatic joint mapping | 13 × 10 | 3200 → −1600 |
| Manual joint template | 11 × 9 | 2400 → −1600 |
| EMG segment summaries | 13 × 11 | 2800 → −2000 |
| Legacy EMG locations | 12 × 11 | −2000 → 2400 |
| Common plotting and clustering templates | 12 × 11 | Check the individual function |

**Do not automatically drop the first row, fill gaps with zeros or reverse the grid.** Even when dimensions match, verify the origin, axis directions, muscle identity and side of the body.

## Running and checking the code

- Use MATLAB Desktop. Depending on the module, you may need Signal Processing Toolbox, Statistics and Machine Learning Toolbox, Image Processing Toolbox and NPMK. Automatic joint mapping uses Python; the optional video macro uses Fiji/ImageJ. See the individual guides for details.
- Run `smoke_test` from the repository root for syntax checks and synthetic tests only. Do not permanently add every subfolder to the MATLAB path.
- Work on **copies** of trusted local inputs outside the repository. Use a fresh output directory for each run. Some interactive scripts clear the workspace, write beside the input files or append to existing workbooks.
- The repository preserves representative methods, not every per-animal copy. It excludes versions marked as erroneous, scratch files, AppleDouble metadata, third-party libraries and notebook outputs. The historical methods differ; equivalence has not been tested on experimental recordings.
