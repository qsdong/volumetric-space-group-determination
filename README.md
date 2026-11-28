# Volumetric Space Group Determination

A MATLAB implementation of automated space group determination for periodic volumetric data.

## Overview

This toolbox determines the space group (or plane group in 2D) of a periodic structure given as a scalar field sampled on a regular grid — the type of output commonly produced by theoretical calculations such as self-consistent field theory (SCFT). Unlike conventional methods that accept discrete atomic coordinates or diffraction data as input, this method works directly on periodic volumetric data.

The determination follows a three-step workflow:

1. **Systematic absence screening** — Fourier transform the scalar field and check reflection conditions to quickly eliminate incompatible candidate space groups.
2. **Origin recovery** — For each remaining candidate, find the translational offset that aligns the scalar field with the canonical origin of that space group. This is done by minimizing a smooth objective function $J_{\sin}$ built from Fourier phase constraints.
3. **Real-space symmetry verification** — Apply all symmetry operations of the candidate space group to the registered scalar field and measure the maximum pointwise deviation. The highest-symmetry group whose deviation falls below a prescribed tolerance is assigned as the space group.

The method supports all 230 three-dimensional space groups and all 17 two-dimensional plane groups.

## Requirements

- MATLAB R2019b or later (uses `fftn`, `ndgrid`, optimization toolbox functions)

## Repository Structure

```
.
├── code/
│   ├── +sgd/                              # Core SGD algorithms
│   │   ├── CheckSymmetryOperation.m       # Real-space symmetry verification (3D)
│   │   ├── CheckSymmetryOperation_2d.m    # Real-space symmetry verification (2D)
│   │   ├── CompareField.m                 # Grid-point field comparison (3D)
│   │   ├── CompareField_2d.m              # Grid-point field comparison (2D)
│   │   ├── CompareFieldInterp.m           # Interpolated field comparison (3D)
│   │   ├── CompareFieldInterp_2d.m        # Interpolated field comparison (2D)
│   │   ├── hkl2idx.m / hkl2idx_2d.m       # Miller index to array index
│   │   ├── Position2Idx.m / Position2Idx_2d.m        # Fractional position to grid index
│   │   ├── TransformMatrix.m / TransformMatrix_2d.m  # Apply symmetry operation to grid
│   │   ├── +Offset/
│   │   │   ├── OffsetMatrixFFT.m          # Subpixel field shift via FFT (3D)
│   │   │   ├── OffsetMatrixFFT_2d.m       # Subpixel field shift via FFT (2D)
│   │   │   ├── SearchOffset.m             # Origin recovery optimization (3D)
│   │   │   └── SearchOffset_2d.m          # Origin recovery optimization (2D)
│   │   ├── +Reflection/
│   │   │   ├── ScreenBySystematicAbsence.m    # Systematic absence screening (3D)
│   │   │   └── ScreenBySystematicAbsence_2d.m # Systematic absence screening (2D)
│   │   └── +Table/
│   │       ├── getSymOpsRt_hkl128flatten.m    # Load 3D symmetry operation table
│   │       ├── getSymOpsRt2d_hkl1024flatten.m # Load 2D symmetry operation table
│   │       ├── SymOperationsRTQ_hkl128flatten.mat    # Precomputed 3D table (space groups 1–230)
│   │       └── SymOperationsRTQ2d_hkl1024flatten.mat # Precomputed 2D table (plane groups 1–17)
│   └── +sgdTools/                         # Utility functions
│       ├── CutHex.m / CutHex_2d.m         # Convert hexagonal 90° cell to 120° cell
│       ├── GenHexGrid.m                   # Generate hexagonal grid
│       ├── GuessCrystalSystem.m           # Infer crystal system from unit cell geometry
│       ├── Hex2Cartesian.m                # Convert hexagonal to Cartesian coordinates
│       ├── InterpStruct.m                 # Interpolate density field to a new grid
│       ├── PermuteStruct.m / PermuteStruct_2d.m  # Permute/reflect lattice axes
│       ├── +CheckUnitCell/                 # Diagnose unit-cell periodicity and orientation
│       │   ├── CheckPeriods.m             # Detect repeated periods along each axis
│       │   ├── CheckPeriodsNxyz.m         # Detect directions with no density variation
│       │   ├── CheckRotation45.m          # Detect 45°-rotated square cross-sections
│       │   └── CheckRotation45_2D.m       # etect 45°-rotated square cross-sections, for 2D data
│       ├── +ReadFile/
│       │   ├── ReadBinAny.m               # Read binary density file
│       │   ├── ReadTextAny.m              # Read text density file
│       │   └── UiReadFile.m               # Interactive file reader with path memory
│       └── +Visualization/
│           ├── DrawImageAny.m / DrawImageAnyHex.m     # 2D density field visualization
│           ├── DrawIsoCap.m / DrawIsoCapHex.m         # Isosurface cap rendering
│           ├── PlotIsosurface.m / PlotIsosurfaceHex.m # 3D isosurface rendering
│           ├── SetBox.m / SetBoxHex.m                 # Set box aspect ratio
│           └── SetLight.m                             # Lighting setup
├── data/
│   ├── 3d/    # Example 3D binary data files (ph01_229.bin … ph12_52.bin)
│   └── 2d/    # Example 2D binary data files (ph01_p4mm.bin … ph04_p6mm.bin)
└── examples/
    ├── demo_CheckSpaceGroup.m     # 3D space group determination demo
    └── demo_CheckSpaceGroup_2d.m  # 2D plane group determination demo
```

## Quick Start

1. Add the `code/` directory to the MATLAB path:

```matlab
addpath('code');
```

2. Open and run one of the demo scripts:

```matlab
% 3D space group determination
edit examples/demo_CheckSpaceGroup.m

% 2D plane group determination
edit examples/demo_CheckSpaceGroup_2d.m
```

The demo scripts open a file browser to load a density field, then run the full determination workflow and print results to the command window.

## Input Format

The toolbox reads density fields from binary (`.bin`) or text (`.txt`) files via `sgdTools.ReadFile.UiReadFile`. The loaded data is stored in a MATLAB struct (`myStruct`) with the following fields:

| Field | Description |
|---|---|
| `cont` | Cell array of density fields. `cont{i,1}` is the $i$-th density as an `Nx×Ny×Nz` (3D) or `Nx×Ny` (2D) double array. |
| `Nx`, `Ny`, `Nz` | Number of grid points along each lattice direction. |
| `Nxyz` | Grid dimensions `[Nx, Ny, Nz]` (or the active dimensions for lower-dimensional data). |
| `Lx`, `Ly`, `Lz` | Physical lengths of the unit cell along the lattice directions. |
| `Lxyz` | Unit-cell lengths `[Lx, Ly, Lz]`. |
| `numDensity` | Number of density components. |
| `Dim` | Dimensionality: `2` or `3`. |
| `errThreshold` | Tolerance $\tau$ for real-space symmetry acceptance (default `1e-2`). |
| `crystalSystem` | Crystal system string (see table below). Auto-detected by `GuessCrystalSystem`. |

### Crystal System Strings

| 3D | 2D |
|---|---|
| `"Triclinic"` | `"Oblique"` |
| `"Monoclinic"` | `"Rectangular"` |
| `"Orthorhombic"` | `"Square"` |
| `"Tetragonal"` | `"Hexagonal"` |
| `"Trigonal"` | |
| `"Hexagonal"` | |
| `"Cubic"` | |

## Symmetry Operation Table

The pre-computed symmetry operation table is loaded via:

```matlab
SymOpTable = sgd.Table.getSymOpsRt_hkl128flatten();    % 3D, 528×14 table
SymOpTable = sgd.Table.getSymOpsRt2d_hkl1024flatten(); % 2D, 17×14 table
```

Each row corresponds to one space-group setting. The columns are:

| Column | Description |
|---|---|
| `Field` | Identifier string, e.g. `'SymOp230_Ia3d'` |
| `SpaceGroup` | International Tables number (1–230) |
| `Setting` | Setting index (0 = standard, 1/2 for alternative settings) |
| `CrystalSystem` | Crystal system string |
| `R` | Rotation matrices of all symmetry operations, `3×3×n` |
| `t_int` | Integer translation numerators, `3×n`; actual translation = `t_int/Q` |
| `Q` | Translation denominator |
| `hkl128` | Table of low-index reflections used for screening |
| `hklFlatten` | Full list of reflections with symmetry constraints |
| `hklFlattenFixed` | Phase-constrained reflections used for origin recovery |
| `NonZeroFlag` | `[fx, fy, fz]` flags indicating which offset directions are observable |
| `AbsentMask` | Systematic absence mask for screening |
| `Sequence` | Axis permutation sequences to test |
| `SequenceGroup` | Grouped sequences |

## Example Data

The `data/` directory contains example SCFT density fields,
corresponding to Figure 6 in the paper:

**3D** (`data/3d/`):

| File | Space Group |
|---|---|
| `ph01_229.bin` | No. 229 $Im\bar{3}m$ |
| `ph02_225.bin` | No. 225 $Fm\bar{3}m$ |
| `ph03_230.bin` | No. 230 $Ia\bar{3}d$ |
| `ph04_191.bin` | No. 191 $P6/mmm$ |
| `ph05_208.bin` | No. 208 $P4_232$ |
| `ph06_215.bin` | No. 215 $P\bar{4}3m$ |
| `ph07_218.bin` | No. 218 $P\bar{4}3n$ |
| `ph08_195.bin` | No. 195 $P23$ |
| `ph09_123.bin` | No. 123 $P4/mmm$ |
| `ph10_142.bin` | No. 142 $I4_1/acd$ |
| `ph11_70.bin`  | No. 70 $Fddd$ |
| `ph12_52.bin`  | No. 52 $Pnna$ |

**2D** (`data/2d/`):

| File | Plane Group |
|---|---|
| `ph01_p4mm.bin` | $p4mm$ |
| `ph02_p4mm.bin` | $p4mm$ |
| `ph03_p4gm.bin` | $p4gm$ |
| `ph04_p6mm.bin` | $p6mm$ |

## Key Parameters

- **`errThreshold`** (`myStruct.errThreshold`): Maximum allowed pointwise deviation $\tau$ in real-space verification. Default `1e-2`. Increase for noisy or low-resolution data.
- **`I_thres`**: Intensity threshold for systematic absence screening. Default `1000.0`. Controls sensitivity to absent reflections; increase to be more permissive.
- **`lb` / `ub`**: Search bounds for the origin offset (in grid units). Widen if the origin is expected to be far from the box center.

## License

This software is dual-licensed:

- GNU AGPL-3.0 (see [LICENSE](LICENSE)) — for open-source / network-service use
- Commercial License — available from the author: qsdong@github

If you want to use this software in a closed-source commercial product,
please contact the author for a commercial license.

## Citation

If you use this code in your research, please cite:

> [1] Dong, Q. S.; Song, Q. L.; You, X. T.; Li, W. H. Automated space group determination for periodic volumetric data. [J. Chem. Theory Comput. 2026, 22, 9711–9723](https://doi.org/10.1021/acs.jctc.6c01542)
