# swbob — Shallow Water BOB Model (Linux Port, 2026)

A spectral shallow water equation model on the sphere using spherical
harmonic transforms. Originally developed at NCAR by Rich Loft, later
maintained by Richard Scott at Columbia University. Ported to modern
Linux (gfortran 11+, OpenMPI) in February 2026.

The model solves the rotating shallow water equations in vorticity–divergence
form with semi-implicit timestepping and configurable hyperdiffusion.
The standard test case is the Galewsky–Scott–Polvani barotropic instability
(BTI) benchmark.


## Prerequisites

- **gfortran** (tested with 11.4; any gfortran ≥ 10 should work)
- **gcc**
- **GNU make**
- **OpenMPI** (for parallel runs): `sudo apt install openmpi-bin libopenmpi-dev`
- **Python 3** with numpy and matplotlib (for visualization only)


## Quick Start — Serial T85 BTI

```bash
cd swbob/run
bash run_bti_t85.sh
```

This single script does everything:

| Step | What | Output |
|------|------|--------|
| 0 | Build timer library | `lib/libtimer.a` |
| 1 | Generate Gaussian grid | `grids/GRID.T85` |
| 2 | Generate initial conditions | `ics/bti.T85.ini` |
| 3 | Compile and run the model | `jobs/test1.bti.T85/` |

Steps 0–2 are skipped if their outputs already exist. Runtime is about
50 seconds on a single core for the T85 10-day integration.

Visualize the output:

```bash
cd swbob/postproc/Python
source ~/venvs/swbob-venv/bin/activate
python plot_bti.py ../../jobs/test1.bti.T85
```

This produces three PNG files in the job directory:
`bti_evolution.png`, `bti_day6_contour.png`, `bti_profiles.png`.


## Directory Structure

```
swbob/
├── run/                    Run scripts and clean script
│   ├── run_bti_t85.sh      T85 BTI (serial or MPI)
│   ├── run_bti_t170.sh     T170 BTI (serial or MPI)
│   └── clean.sh            Remove build artifacts and job output
├── src/                    Fortran source code
│   ├── model/              Model core (main.F, advance.F, ...)
│   ├── spectral/           Spherical harmonic transforms
│   ├── grid/               Gaussian grid generator
│   ├── genini/bti/         BTI initial condition generator
│   ├── putils/             MPI parallel utilities
│   ├── utils/              Serial utility routines
│   ├── rfft/               Real FFT library
│   ├── timer/              Wall-clock timer library
│   ├── diagnostics/        Output and diagnostics
│   └── include/            Header files (params.h, dims.h, ...)
├── grids/                  Generated Gaussian grids (GRID.Txxx)
├── ics/                    Generated initial condition files
├── jobs/                   Model output (one directory per run)
├── lib/                    Compiled libraries (libtimer.a)
├── postproc/Python/        Visualization scripts
│   └── plot_bti.py         BTI vorticity plotter
├── figs/                   Reference figures
├── dbg/                    MPI debug/test harness
└── README-v2026.md         This file
```


## Changing Resolution

The run scripts are nearly identical — only three parameters change.
To create a script for a new resolution, copy an existing one and edit:

| Parameter | T21 | T42 | T85 | T170 | T341 |
|-----------|-----|-----|-----|------|------|
| `res`     | 21  | 42  | 85  | 170  | 341  |
| `plon`    | 64  | 128 | 256 | 512  | 1024 |
| `tstd`    | 180 | 360 | 720 | 1440 | 2880 |

The `tstd` values above include a 5× safety margin over the CFL minimum
documented in `bob_doc.pdf` (which lists 36, 72, 144, 288, 576).

The diffusion coefficient `nu=1.0D5` (m²/s for del-2) is resolution-independent
and does not need to change. With del-4 hyperdiffusion, use `nu=2.0D5`.

Everything else — grid generation, initial conditions, compilation, and
execution — is handled automatically by the script.

`plot_bti.py` auto-detects resolution from the job directory name, so no
changes are needed for visualization.


## Running with MPI

Three changes in the run script:

```bash
npes=4       # Total MPI tasks (was 1)
mpi=1        # MPI flag (was 0)
```

And the execution block (already present in the current scripts):

```bash
if [[ $mpi -eq 1 ]]; then
    mpirun -np ${npes} ./bobx < bobx.in > bobx.out 2>&1
else
    ./bobx < bobx.in > bobx.out 2>&1
fi
```

The same `mpirun` logic is needed for the genx step (initial conditions):

```bash
if [[ $mpi -eq 1 ]]; then
    mpirun -np ${npes} ./genx > genx.out 2>&1
else
    ./genx > genx.out 2>&1
fi
```

**Constraint:** `plat/2` must be divisible by `npes`.

| Resolution | plat/2 | Valid npes |
|------------|--------|------------|
| T85        | 64     | 1, 2, 4, 8, 16, 32, 64 |
| T170       | 128    | 1, 2, 4, 8, 16, 32, 64, 128 |
| T341       | 256    | 1, 2, 4, 8, 16, 32, ... |

**Important:** When switching between serial and MPI, or changing `npes`,
you must regenerate the initial conditions (the IC file encodes the
processor count). Either delete the file in `ics/` or run `clean.sh --all`.

Tested: T85 with 4 MPI tasks completes in ~14 seconds (vs ~52 seconds serial).


## Cleaning Up

```bash
cd swbob/run

# Remove build artifacts only (.o files, libtimer.a)
bash clean.sh

# Remove everything: build artifacts + jobs + grids + lib
bash clean.sh --all

# Preview what would be removed
bash clean.sh --dry
bash clean.sh --all --dry
```

Note: `clean.sh` does not remove `ics/`. To fully reset initial conditions
(required when changing `npes`):

```bash
rm -rf ../ics/*
```


## Model Configuration Reference

All configuration is in the header of the run script. Key parameters:

| Parameter | Description | Default |
|-----------|-------------|---------|
| `label` | Job identifier prefix | `test1` |
| `icn` | Initial condition type | `bti` |
| `res` | Spectral truncation | 85 |
| `plon` | Longitude grid points | 256 |
| `plev` | Vertical levels | 1 |
| `tstd` | Timesteps per day | 720 |
| `ndays` | Integration length (days) | 10 |
| `delorder` | Diffusion order (2, 4, or 8) | 2 |
| `nuflag` | Viscosity type (`FIXNU` or `VARNU`) | `FIXNU` |
| `nu` | Viscosity coefficient | `1.0D5` |
| `npes` | MPI task count | 1 |
| `mpi` | MPI flag (0=serial, 1=MPI) | 0 |

Output is written 6 times per day. Each snapshot produces three files:

- `jobname.z.NNNN` — Relative vorticity (s⁻¹)
- `jobname.t.NNNN` — Geopotential height perturbation (m²/s²)
- `jobname.u.NNNN` — Zonal velocity (m/s)

Files are Fortran unformatted sequential binary, float32, dimensioned
(plon × plat) in Fortran column-major order.


## Visualization

```bash
cd swbob/postproc/Python
source ~/venvs/swbob-venv/bin/activate

# T85 output
python plot_bti.py ../../jobs/test1.bti.T85

# T170 output
python plot_bti.py ../../jobs/test1.bti.T170
```

To set up the Python environment from scratch:

```bash
mkdir -p ~/venvs
python3 -m venv ~/venvs/swbob-venv
source ~/venvs/swbob-venv/bin/activate
pip install numpy matplotlib
```


## Bugs Fixed in This Port

1. **runic (csh): Case-sensitive architecture check.** `if ($arch == LINUX)`
   never matched because `uname -s` returns `Linux`. Initial conditions were
   silently never generated on Linux.

2. **runbob (csh): No Linux execution section.** The model compiled and staged
   but was never launched — execution blocks existed only for AIX (LoadLeveler)
   and Darwin (direct).

3. **Timer library path.** All Makefiles referenced `~/lib/Linux/libtimer.a`
   (NCAR convention). Fixed to install within the project tree at `lib/libtimer.a`.

4. **Timer build: missing timer.h.** The build copied `.f` and `.c` files to a
   temp directory but not the `timer.h` header. Latent bug — only visible on a
   clean build.

5. **Grid reader in bobread.py: garbage latitudes.** `GRID.Txxx` files have a
   two-column reduced-grid table after the three-column colatitude data. The
   reader accepted lines with ≥ 2 columns, interpreting `256` (number of
   longitudes) as a colatitude in radians → latitude = −14,577°. This produced
   vertical contour artifacts. Fixed by requiring exactly 3 columns and a
   sanity check on the colatitude range.

6. **MPI: `BroadcastChar` called with rank-dependent length.** In `initio.F`,
   `call broadcastchar(caseid, lenchr(caseid))` computed the string length
   independently on each rank. Since `caseid` is only populated on root,
   non-root ranks passed a different (garbage) length to `MPI_Bcast`, causing
   `MPI_ERR_TRUNCATE`. Fixed by broadcasting `len(caseid)` (the declared
   length, 16) instead of the trimmed length.

7. **Compiler flags for gfortran 10+.** Added `-fallow-argument-mismatch`
   throughout (required for legacy Fortran type-punning that older compilers
   accepted silently).


## Compiler Flags

Key gfortran flags used across all Makefiles:

| Flag | Purpose |
|------|---------|
| `-ffixed-line-length-132` | Legacy Fortran extended line length |
| `-fdefault-real-8` | Promote `real` to `real*8` (genx only) |
| `-fallow-argument-mismatch` | Allow legacy type mismatches (gfortran ≥ 10) |
| `-cpp` | Enable C preprocessor (model only) |
| `-DDEL2 -DFIXNU` | Select del-2 diffusion with fixed viscosity |
| `-DMPI` | Enable MPI code paths (MPI builds only) |


## References

- Galewsky, Scott, Polvani (2004). "An initial-value problem for testing
  numerical models of the global shallow-water equations." *Tellus A*, 56(5),
  429–440.
- `bob_doc.pdf` in the project root — full model documentation.
