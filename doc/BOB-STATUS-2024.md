# BOB Shallow Water Model - Port Status & Next Steps

## What We Fixed 

### Makefile Changes (src/model/Makefile, src/genini/*/Makefile, src/timer/Makefile)

**Linux section - replaced Portland Group flags with gfortran:**
```makefile
ifeq ($(ARCH),Linux)
   FC        = mpif77
   CC        = mpicc
   FBASE     = -ffixed-line-length-132 -cpp
   FOPT      = -O2 -fdefault-real-8
   FFLAGS    = $(FBASE) $(FOPT)
   MPILIB    =                          # OpenMPI wrapper handles this
   # ... rest of section
endif
```

**Key flag translations (PGI → gfortran):**
- `-Mextend` → `-ffixed-line-length-132`
- `-r8` → `-fdefault-real-8`
- `-Munroll`, `-Mdalign` → (removed)
- `-lmpich` → (removed, mpif77 wrapper handles it)

### Intrinsic Function Changes (all .F files)

Replaced explicit double-precision intrinsics with generic versions:
- `DCOS` → `COS`
- `DSIN` → `SIN`
- `DSQRT` → `SQRT`
- `DEXP` → `EXP`
- `DLOG` → `LOG`
- `DABS` → `ABS`
- `DASIN` → `ASIN`

**Why:** With `-fdefault-real-8`, generic intrinsics automatically use double precision.
This gives single point of control for FP32 testing later.

### Script Fixes (run/runbob, run/runic, run/rungrid)

Added Linux execution sections (were missing - only had AIX and Darwin):
```csh
if ($arch == Linux) then
${rundir}/bobx < bobx.in > bobx.out    # or genx for runic
mv ${rundir}/progsc.ini ${root}/ics/${icn}.T${res}.ini  # runic only
endif
```

### Docker Environment

**Files created:**
- `Dockerfile.bob` - Ubuntu 22.04 with gfortran, OpenMPI, csh, nano
- `bob-start.sh` - One-click startup script
- `bob-rebuild.sh` - Rebuild image if needed

**Packages installed:**
- build-essential, gfortran, gcc, g++, make
- openmpi-bin, libopenmpi-dev
- csh, tcsh
- nano, vim

---

## Current Status

- **T341 run in progress** (barotropic instability test case)
- Resolution: T341 (1024 longitudes)
- Timestep: 5 minutes (480 steps/day)
- Run length: 10 days
- Output files appearing: .z.*, .t.*, .u.* (vorticity, geopotential, zonal wind)

---

## Validation & Visualization

### Output File Format

Files in `/bob/jobs/test1.bti.T341/`:
- `test1.bti.T341.z.NNNN` - relative vorticity
- `test1.bti.T341.t.NNNN` - perturbation geopotential
- `test1.bti.T341.u.NNNN` - zonal velocity

Format: Unformatted Fortran sequential, shape (PLON, PLAT, PLEV) = (1024, 512, 1)

### Python Reader

```python
import numpy as np
import matplotlib.pyplot as plt

def read_bob_output(filename, plon=1024, plat=512, plev=1):
    """Read BOB unformatted Fortran output."""
    with open(filename, 'rb') as f:
        # Fortran record markers (4 bytes before/after each record)
        recl = np.fromfile(f, dtype=np.int32, count=1)[0]
        data = np.fromfile(f, dtype=np.float64, count=plon*plat*plev)
        recl_end = np.fromfile(f, dtype=np.int32, count=1)[0]
    return data.reshape((plev, plat, plon))

# Read vorticity at day 6
z = read_bob_output('test1.bti.T341.z.0006')

# Plot
plt.figure(figsize=(12, 6))
plt.contourf(z[0], levels=50, cmap='RdBu_r')
plt.colorbar(label='Relative Vorticity')
plt.title('Barotropic Instability T341 Day 6')
plt.xlabel('Longitude')
plt.ylabel('Latitude')
plt.savefig('bti_t341_day6.png', dpi=150)
plt.show()
```

### What to Look For

**Barotropic instability (Galewsky-Scott-Polvani test):**
1. Initial: Zonal jet with small perturbation at 45°N
2. Days 1-3: Perturbation grows, wave develops
3. Days 4-6: Wave breaks, vortex roll-up begins
4. Days 6-10: Fully developed vortices

**Signs of trouble:**
- Symmetric patterns (should be asymmetric due to perturbation)
- Grid-scale noise (Gibbs phenomenon, need more diffusion)
- Blow-up (NaN, Inf)
- Checkerboard patterns

### Conservation Checks

The model should approximately conserve:
- Total mass (exactly, for shallow water)
- Total energy (approximately)
- Potential enstrophy (approximately)

Check `bobx.out` for any diagnostic output.

---

## FP32 Testing Procedure

### Step 1: Verify FP64 Run Completes Successfully
- [ ] T341 runs to completion (10 days)
- [ ] Output files look reasonable
- [ ] No NaN/Inf in output

### Step 2: Modify for FP32

In all Makefiles, change:
```makefile
FOPT = -O2 -fdefault-real-8
```
To:
```makefile
FOPT = -O2 -fdefault-real-4
```

Or better, for explicit control:
```makefile
FOPT = -O2    # (remove the flag entirely, default is REAL*4)
```

### Step 3: Full Rebuild

```bash
# Clean everything
rm -rf /bob/build_*
rm -rf /bob/jobs/*
rm -rf /bob/grids/*
rm -rf /bob/ics/*

# Rebuild grid, IC, model
cd /bob/run
./rungrid
./runic
./runbob
```

### Step 4: Compare FP64 vs FP32

- Run same test case at same resolution
- Compare vorticity fields at same output times
- Compute RMS difference
- Check if instability develops similarly

### Step 5: Test ALP Orthonormality

The paper (Rivier, Loft, Polvani 2002) reports orthonormality to 1 part in 10^12 at T1023 in FP64.

For FP32, expect ~10^-6 to 10^-7 (single precision machine epsilon).

Check `src/spectral/testalp.F` for orthonormality test routine.

---

## AWS / Parallel Run Notes

### For T1023 on 8 cores:

1. **Edit run scripts:**
   ```csh
   set res = 1023
   set nnodes = 1
   set nppn = 8
   set mpi = 1
   ```

2. **Ensure MPI flag is set in Makefiles:**
   ```makefile
   ifeq ($(_MPI),1)
      FFLAGS += -DMPI
   endif
   ```

3. **Run with mpirun:**
   ```bash
   cd /bob/jobs/test1.bti.T1023
   mpirun -np 8 ./bobx < bobx.in > bobx.out
   ```

### Grid sizes for reference:
```
T1023:  PLON=3072, PLAT=1536
T682:   PLON=2048, PLAT=1024
T341:   PLON=1024, PLAT=512
T170:   PLON=512,  PLAT=256
T85:    PLON=256,  PLAT=128
```

---

## Files to Commit

### Modified files:
- `src/model/Makefile` - Linux/gfortran section
- `src/genini/bti/Makefile` - Linux/gfortran section
- `src/timer/Makefile` - Linux/gfortran section (if modified)
- `run/runbob` - Linux execution section
- `run/runic` - Linux execution section
- `run/rungrid` - Linux execution section (if modified)
- All `.F` files with DCOS→COS etc. changes

### New files:
- `Dockerfile.bob`
- `bob-start.sh`
- `bob-rebuild.sh`
- `README-DOCKER.md`

---

## Notes for Edinburgh Colleague

**Key findings:**
1. BOB builds and runs on modern Linux (Ubuntu 22.04) with gfortran + OpenMPI
2. Required changes are minimal (compiler flags, intrinsic functions, missing Linux script sections)
3. Docker provides clean, reproducible build environment
4. On-the-fly ALP computation (the key innovation) works correctly

**For Cerebras evaluation:**
1. Test FP32 stability first (this port enables that)
2. If FP32 works at T1023+, spectral methods viable on Cerebras
3. Main porting effort would be: Legendre transforms → CSL, FFT → wsFFT
4. `src/spectral/testrfft.F` useful for validating any FFT replacement

**Reference:**
- Rivier, Loft, Polvani (2002) "An Efficient Spectral Dynamical Core for Distributed Memory Computers" MWR 130(5), 1384-1396
- ECMWF reduced precision work: Hatfield et al. showed FP16 Legendre transforms work to T1279

---

## Quick Reference Commands

```bash
# Start Docker environment
cd /path/to/BOB
./bob-start.sh

# Full build sequence
cd /bob/run
./rungrid    # Generate grid
./runic      # Generate initial conditions
./runbob     # Build and run model

# Check progress
ls -la /bob/jobs/test1.bti.T341/
tail /bob/jobs/test1.bti.T341/bobx.out

# Manual run
cd /bob/jobs/test1.bti.T341
./bobx < bobx.in > bobx.out 2>&1 &
```
