#!/bin/bash
# ============================================================
# clean.sh - Clean build artifacts and (optionally) job output
#
# Usage:
#   bash clean.sh          # clean build artifacts only
#   bash clean.sh --all    # also remove jobs/ and grids/
#   bash clean.sh --dry    # show what would be removed
# ============================================================

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
TOP="${SCRIPT_DIR}/.."
SRC="${TOP}/src"

DRY=0
ALL=0

for arg in "$@"; do
    case "$arg" in
        --dry)  DRY=1 ;;
        --all)  ALL=1 ;;
        --help|-h)
            echo "Usage: bash clean.sh [--all] [--dry]"
            echo "  (no args)  clean build artifacts (.o, .a, executables)"
            echo "  --all      also remove jobs/, grids/, lib/"
            echo "  --dry      show what would be removed, don't delete"
            exit 0
            ;;
        *) echo "Unknown option: $arg"; exit 1 ;;
    esac
done

run_rm() {
    if [ $DRY -eq 1 ]; then
        echo "  [dry] rm $*"
    else
        rm "$@" 2>/dev/null || true
    fi
}

run_rmdir() {
    if [ $DRY -eq 1 ]; then
        echo "  [dry] rm -rf $*"
    else
        rm -rf "$@"
    fi
}

# ---- Build artifacts ----
echo "Cleaning build artifacts..."

for dir in timer grid model genini/bti; do
    if [ -d "${SRC}/${dir}" ]; then
        echo "  src/${dir}/"
        if [ $DRY -eq 1 ]; then
            find "${SRC}/${dir}" -name "*.o" -print | sed 's/^/    [dry] rm /'
        else
            find "${SRC}/${dir}" -name "*.o" -delete
        fi
    fi
done

# Timer library
if [ -f "${TOP}/lib/libtimer.a" ]; then
    echo "  lib/libtimer.a"
    run_rm "${TOP}/lib/libtimer.a"
fi

# ---- Jobs, grids, lib (only with --all) ----
if [ $ALL -eq 1 ]; then
    echo ""
    echo "Cleaning jobs, grids, and lib..."

    if [ -d "${TOP}/jobs" ]; then
        count=$(find "${TOP}/jobs" -mindepth 1 -maxdepth 1 -type d | wc -l)
        echo "  jobs/ (${count} job directories)"
        for d in "${TOP}"/jobs/*/; do
            [ -d "$d" ] && run_rmdir "$d"
        done
    fi

    if [ -d "${TOP}/grids" ]; then
        echo "  grids/"
        for f in "${TOP}"/grids/GRID.T* "${TOP}"/grids/gridx.T*; do
            [ -f "$f" ] && run_rm "$f"
        done
    fi

    if [ -d "${TOP}/lib" ]; then
        echo "  lib/"
        run_rmdir "${TOP}/lib"
    fi
fi

echo "Done."
