#!/bin/bash
#
# run_bti_t170.sh — Tested, working bash script to run the T170 BTI
# (Barotropic Instability) shallow water test case with swbob.
#
# Replaces the csh scripts: rungrid, runic, runbob
# Ported to bash for Linux/AWS with gfortran (tested 11–13).
#
# Usage:
#   cd ~/swbob/run
#   bash run_bti_t170.sh
#
# Prerequisites:
#   - gfortran
#   - gcc
#   - make (GNU make)
#   - Source tree in ~/swbob/src/
#
# What this script does:
#   Step 0: Builds the timer library (libtimer.a) — needed by all executables
#   Step 1: Generates the T85 Gaussian grid (gridx -> GRID.T85)
#   Step 2: Generates the BTI initial conditions (genx -> bti.T85.ini)
#   Step 3: Compiles and runs the model (bobx -> output files)
#
# Steps 0-2 are skipped if their outputs already exist.
#
# ======================================================================
# CONFIGURATION — edit these to change the run
# ======================================================================

label="test1"          # Job identifier
icn="bti"              # Initial condition type (barotropic instability)
res=170                # Spectral truncation (T170)
plon=512               # Grid points in longitude (must match res)
plev=1                 # Number of vertical levels (1 for shallow water)
npes=8                 # Total MPI tasks (1 = serial)
mpi=1                  # MPI flag (0 = no MPI)

# Model run parameters
tstd=1440              # Timesteps per day
ndays=10               # Run length in days
delorder=2             # Hyperdiffusion order (2/4/8)
nuflag="FIXNU"         # Viscosity flag (FIXNU or VARNU)
nu="1.0D5"             # Viscosity coefficient (m^2/s for del2)
restart=0              # Restart flag (0 = fresh start)

# Resolution table (res -> plon):
#   T21->64  T42->128  T85->256  T170->512  T341->1024  T682->2048

# Derived quantities
ntst=$(( ndays * tstd ))
ndump=$(( tstd / 6 ))

# ======================================================================
# DIRECTORY SETUP
# ======================================================================

here="$(cd "$(dirname "$0")" && pwd)"
root="${here%/run}"

if [[ ! -d "$root/src" ]]; then
    echo "ERROR: Cannot find src/ directory."
    echo "This script must be run from the 'run' subdirectory of swbob."
    exit 1
fi

echo "=============================================="
echo " swbob T${res} BTI - Unified Build and Run"
echo "=============================================="
echo "  Root directory: $root"
echo "  Resolution:     T${res} (plon=${plon})"
echo "  Run length:     ${ndays} days (${ntst} timesteps)"
echo "  Diffusion:      del${delorder}, nu=${nu}, ${nuflag}"
echo "  Output:         ${ndump} steps/dump (6 per day)"
echo "=============================================="
echo ""

mkdir -p "$root/grids" "$root/ics" "$root/jobs"

if command -v gmake &>/dev/null; then MAKE=gmake
elif command -v make &>/dev/null; then MAKE=make
else echo "ERROR: Cannot find make/gmake"; exit 1; fi

set -e

# ======================================================================
# STEP 0: Build the Timer Library
# ======================================================================

echo "--- Step 0/3: Build Timer Library ---"

TIMERLIB="$root/lib/libtimer.a"

if [[ -f "$TIMERLIB" ]]; then
    echo "  Timer library already exists, skipping."
else
    echo "  Building libtimer.a..."
    mkdir -p "$root/lib"
    TIMER_BUILD=$(mktemp -d)
    cp "$root/src/timer"/timer_*.f "$root/src/timer"/timer_*.c "$root/src/timer"/timer.h "$TIMER_BUILD/"
    cd "$TIMER_BUILD"

    gfortran -ffixed-line-length-132 -O2 -c \
        timer_calls.f timer_clear.f timer_start.f timer_stop.f timer_time.f
    gcc -DLinux -DLWR_CASE_USCORE -O2 -c timer_clock.c
    ar ruv libtimer.a *.o
    cp libtimer.a "$TIMERLIB"

    rm -rf "$TIMER_BUILD"
    echo "  Timer library installed: $TIMERLIB"
fi

# ======================================================================
# STEP 1: Generate the Grid
# ======================================================================

echo ""
echo "--- Step 1/3: Generate Grid T${res} ---"

if [[ -f "$root/grids/GRID.T${res}" ]]; then
    echo "  Grid GRID.T${res} already exists, skipping."
else
    sed "s/XNPES/1/; s/XPLON/${plon}/; s/XPLEV/1/" \
        "$root/src/include/params.h.temp" > "$root/src/include/params.h"

    mkdir -p "$root/build_grid"
    cp "$root/src/grid/Makefile" "$root/build_grid/"
    cd "$root/build_grid"

    echo "  Compiling gridx..."
    $MAKE 2>&1

    cp gridx "$root/grids/gridx.T${res}"
    cd "$root/grids"
    echo "  Running gridx..."
    "./gridx.T${res}"

    echo "  Grid T${res} created."
    rm -f "gridx.T${res}"
    rm -rf "$root/build_grid"
fi

# ======================================================================
# STEP 2: Generate Initial Conditions
# ======================================================================

echo ""
echo "--- Step 2/3: Generate Initial Conditions ---"

ic_inifile="${icn}.T${res}.ini"

if [[ -f "$root/ics/${ic_inifile}" ]]; then
    echo "  Initial condition ${ic_inifile} already exists, skipping."
else
    [[ -f "$root/grids/GRID.T${res}" ]] || { echo "ERROR: Grid not found"; exit 1; }

    sed "s/XNPES/${npes}/; s/XPLON/${plon}/; s/XPLEV/${plev}/" \
        "$root/src/include/params.h.temp" > "$root/src/include/params.h"

    mkdir -p "$root/build_icn"
    cp "$root/src/genini/${icn}/Makefile" "$root/build_icn/"
    cd "$root/build_icn"
    rm -f *.o

    echo "  Compiling genx..."
    $MAKE _MPI=${mpi} 2>&1

    ic_rundir="$root/jobs/${label}.${icn}.T${res}.ic"
    mkdir -p "$ic_rundir"
    cp genx "$ic_rundir/"
    cp "$root/grids/GRID.T${res}" "$ic_rundir/"
    cd "$ic_rundir"

    echo "  Running genx..."
    if [[ $mpi -eq 1 ]]; then
       mpirun -np ${npes} ./genx > genx.out 2>&1
    else
       ./genx > genx.out 2>&1
    fi

    [[ -f progsc.ini ]] || { echo "ERROR: genx did not produce progsc.ini"; cat genx.out; exit 1; }

    mv progsc.ini "$root/ics/${ic_inifile}"
    echo "  Initial condition created: ics/${ic_inifile}"
    rm -rf "$root/build_icn"
fi

# ======================================================================
# STEP 3: Compile and Run the Model
# ======================================================================

echo ""
echo "--- Step 3/3: Compile and Run Model ---"

jobname="${label}.${icn}.T${res}"
rundir="$root/jobs/${jobname}"

sed "s/XNPES/${npes}/; s/XPLON/${plon}/; s/XPLEV/${plev}/" \
    "$root/src/include/params.h.temp" > "$root/src/include/params.h"

sed "s/XNU/${nu}/" \
    "$root/src/model/hyper.h.temp" > "$root/src/model/hyper.h"

export DELORDER="DEL${delorder}"
export NU="${nuflag}"

if [[ -d "$rundir" ]]; then
    echo "  Removing previous run directory..."
    rm -rf "$rundir"
fi

mkdir -p "$root/build_bob"
cp "$root/src/model/Makefile" "$root/build_bob/"
cd "$root/build_bob"

echo "  Compiling bobx (DELORDER=${DELORDER}, NU=${NU})..."
$MAKE _MPI=${mpi} 2>&1

mkdir -p "$rundir"
mv bobx "$rundir/"
cp "$root/grids/GRID.T${res}" "$rundir/"
cp "$root/ics/${ic_inifile}" "$rundir/"

cat > "$rundir/bobx.in" <<EOF
 &MODELNL
 CTITLE    = '${jobname}'
 CASEID    = '${jobname}'
 NSPDAY    = ${tstd}
 NTIMESTEP = ${ntst}
 INIFILE   = './${ic_inifile}'
 RSTFREQ   = -1
 ZAVGFREQ  = ${ndump}
 /
EOF

cd "$rundir"
echo "  Running bobx..."
echo "  Output directory: $rundir"
set +e
if [[ $mpi -eq 1 ]]; then
    mpirun -np ${npes} ./bobx < bobx.in > bobx.out 2>&1
else
    ./bobx < bobx.in > bobx.out 2>&1
fi

rc=$?
set -e

rm -rf "$root/build_bob"

# ======================================================================
# RESULTS
# ======================================================================

echo ""
echo "=============================================="
if [[ $rc -eq 0 ]]; then
    echo " SUCCESS - bobx completed"
    nz=$(ls "$rundir"/*.z.???? 2>/dev/null | wc -l)
    nt=$(ls "$rundir"/*.t.???? 2>/dev/null | wc -l)
    nufiles=$(ls "$rundir"/*.u.???? 2>/dev/null | wc -l)
    echo " Output: ${nz} vorticity, ${nt} geopotential, ${nufiles} velocity snapshots"
else
    echo " PROBLEM - bobx exited with code $rc"
fi
echo " Log: $rundir/bobx.out"
echo "=============================================="
echo ""

if [[ -f "$rundir/bobx.out" ]]; then
    echo "--- Last 20 lines of bobx.out ---"
    tail -20 "$rundir/bobx.out"
fi

exit $rc
