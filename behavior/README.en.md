# Behavior: stimulation-evoked changes in bilateral joint angles

[简体中文](README.md) | **English** · [Project overview](../README.en.md)

The analysis uses DeepLabCut (DLC) trajectories and a light signal to extract signed changes in joint angle (degrees) for four joints on each side during each stimulation cycle. It then maps the results to stimulation coordinates in eight joint-specific workbooks. This directory contains no videos, DLC models, or training pipeline. Keep all data outside the repository.

## 1. Extract joint angle changes by cycle (MATLAB)

Add this directory to the MATLAB search path. For each combination of subject, camera view, experimental condition, and algorithm version, place copies of the CSV files in a separate working directory outside the repository. Each input has 34 columns: a frame index followed by five right-side landmarks, five left-side landmarks, and the light signal, each represented by x, y, and likelihood. In the example filename `-400-000_1DLC_model.csv`, the first two numbers are the row and column coordinates. The digit immediately before `DLC` indicates the camera view: 0 for lateral and 1 for frontal.

**Choose one version based on the original experimental records, not the version number.** The same scripts appeared in both the manually reviewed and automatically tracked folders. The script version alone does not establish whether someone corrected the trajectories by hand.

| Entry point | Default angle definition and analysis window | Default batch processing |
|---|---|---|
| `extract_angles_v5` | Uses vertical and horizontal reference lines and recombines angles to derive the second angle. Each window runs from one light onset to the next, with the first frame as baseline. | Select a folder. Displays trajectory plots. |
| `extract_angles_v6` | Constructs a reference point from the limb segment orientation in the first frame and computes angles between adjacent vectors. Uses the same window and baseline as V5. | Uses the current MATLAB directory. Displays trajectory plots. |
| `extract_angles_v7` | Uses V5 geometry. The baseline is the mean of the three frames before light onset. For onset frame `t`, the window includes those three frames and the interval from `t + ceil(mean light-on duration in frames) + 2` through `t + 50`. The last cycle extends to the end of the file. | Select a folder. Does not display trajectory plots. |

Enter the chosen script name in the MATLAB Command Window. MATLAB must support local functions in scripts, `readmatrix`, and append mode for `writetable`. Batch mode processes all CSV files directly in the working or selected folder, without scanning subfolders. Set `BulkProcess=0` to select a single file. The scripts **append** results to `output.xlsx` in the CSV folder (V5/V7) or the current MATLAB directory (V6). Use a fresh working copy for each run to avoid duplicate entries or mixing batches.

The original algorithm uses a light-signal threshold of 0.9 and checks two frames on each side of a transition. It compares the largest positive and negative deviations from baseline and returns the signed deviation with the larger magnitude, or 0 for equal magnitudes. The scripts define names for at most 10 cycles. In V7, verify that light onsets and offsets pair correctly and that all windows lie within the recording. The baseline frames also contribute to the extrema. In V6, the reference-point offset in the first frame points in the opposite direction to the offset in subsequent frames. Check the angle convention before reusing this version. This edition preserves the original methods. The results have not been recomputed.

## 2. Choose one way to build the joint workbooks

**Automatic mapping.** Use Python 3 with Tk, NumPy, pandas, and openpyxl. Run `python map_joint_angles.py` and select the workbook from step 1. The script retains only the code from the original notebook. It accepts CSV filenames or full paths in the workbook and creates an `output_analysis_results` directory alongside it. It stops if that directory already exists.

- By default, the script reads the **five rows** after each CSV marker row. Columns B–E contain the right metacarpophalangeal, wrist, elbow, and shoulder angles; G–J contain the corresponding left angles in the same order. Use this script only after confirming that each block contains exactly five cycles. Shorter blocks may cause the script to read into the next block; longer blocks are truncated.
- The script ignores zeros and missing values, then averages only the values with the more frequent sign. Ties favor positive values. Cells remain blank if all values are zero or none are valid. The script logs nonnumeric entries and coordinate errors separately. For duplicate coordinates, later values overwrite earlier ones. Separate subjects and camera views before processing.
- Row coordinates descend from 3200 to −1600 and column coordinates increase from 0 to 3600, both in steps of 400. Review the error log in the results directory before plotting.

**Manual entry.** Switch MATLAB to a separate, empty working directory outside the repository. Run `table_write_quick` and enter eight numbers in the joint order above, separated by spaces or commas. This template uses rows from 2400 to −1600 and columns from 400 to 3600, both in steps of 400. Unfilled cells start at zero; these are not necessarily measured zeros. Check the coordinates first because earlier templates used different ranges. This version stops if a workbook with the same name already exists. It does not delete previous workbooks but does update the workbooks created during the current session.

### Joint workbook filenames

Keep the original filenames: the grading script looks for these exact names. Both entry methods use the same filenames but **different grids**. Store them separately and check the coordinates before [grading or plotting](../maps/README.en.md).

| Joint | Right (右) | Left (左) |
| --- | --- | --- |
| Metacarpophalangeal | `右掌指.xlsx` | `左掌指.xlsx` |
| Wrist | `右腕.xlsx` | `左腕.xlsx` |
| Elbow | `右肘.xlsx` | `左肘.xlsx` |
| Shoulder | `右肩.xlsx` | `左肩.xlsx` |

## Optional video processing

Run `process_avi.ijm` in ImageJ/Fiji. It applies the `8-bit` and `cool` commands to `.avi` files in the selected folder and saves JPEG-compressed AVI files at 20 fps in `processed`. The macro neither converts TIFF files nor generates trajectories. Do not substitute the export frame rate for the original acquisition frame rate.

This edition corrects single-file path handling and cancellation, keeps only the filename in the output header, and removes notebook outputs and machine-specific example paths. The analysis formulas are unchanged. Numerical equivalence has not been verified against the original data.
