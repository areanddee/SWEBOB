#!/usr/bin/env python3
"""
Visualize T85 BTI output from swbob.

Bug found: bobread.py's read_grid() accepts any line with >= 2 columns,
so it ingests the reduced-grid table at the end of GRID.T85 (lines like
"1 256"). The value 256 gets interpreted as a colatitude in radians,
giving lat = (pi/2 - 256)*180/pi = -14577 degrees. This corrupts
latitude indices 48-79, causing matplotlib contour to draw vertical
line artifacts wherever it interpolates across the garbage values.

Fix: only read lines with exactly 3 columns, and sanity-check that
the colatitude is in (0, pi).

Usage:
    python plot_bti.py /path/to/swbob/jobs/test1.bti.T85
"""

import sys
import numpy as np
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
import struct
from pathlib import Path


def read_grid(gridfile):
    """Read BOB Gaussian grid file, skipping the reduced-grid table."""
    colatitudes = []
    with open(gridfile, 'r') as f:
        for line in f:
            parts = line.split()
            if len(parts) != 3:
                continue
            try:
                colat = float(parts[1])
                if 0 < colat < np.pi:
                    colatitudes.append(colat)
            except ValueError:
                continue

    colat = np.array(colatitudes)
    plat_half = len(colat)
    plat = plat_half * 2
    lat_nh = np.degrees(np.pi / 2 - colat)

    deglat = np.empty(plat, dtype=np.float64)
    for j in range(plat_half):
        deglat[j] = lat_nh[j]
        deglat[plat - j - 1] = -lat_nh[j]

    return deglat


def read_bob_field(filename, plon, plat):
    """Read BOB unformatted Fortran binary (float32, one level)."""
    with open(filename, 'rb') as f:
        recl = struct.unpack('i', f.read(4))[0]
        expected = plon * plat * 4
        if recl != expected:
            raise ValueError(f"Record size {recl} != expected {expected}")
        data = np.frombuffer(f.read(plon * plat * 4), dtype=np.float32)
        struct.unpack('i', f.read(4))
    return data.reshape((plon, plat), order='F').T

def main():
    if len(sys.argv) < 2:
        print("Usage: python plot_bti.py <jobdir> [bob_root]")
        sys.exit(1)

    jobdir = Path(sys.argv[1])
    job_name = jobdir.name
    res = int(job_name.split('.T')[-1])
    res_to_plon = {21: 64, 42: 128, 85: 256, 170: 512, 341: 1024}
    plon = res_to_plon[res]
    plat = plon // 2

    bob_root = Path(sys.argv[2]) if len(sys.argv) >= 3 else jobdir.parent.parent
    gridfile = bob_root / 'grids' / f'GRID.T{res}'
    deglat = read_grid(gridfile)
    deglon = np.linspace(0, 360, plon, endpoint=False)

    print(f"Job: {job_name}")
    print(f"Grid: {plon} x {plat}")
    print(f"Lat range: {deglat[0]:.2f} to {deglat[-1]:.2f}")
    print(f"Lat monotonic decreasing: {np.all(np.diff(deglat) < 0)}")

    lon2d, lat2d = np.meshgrid(deglon, deglat)

    z_dumps = sorted(
        int(f.suffix.lstrip('.'))
        for f in jobdir.glob(f'{job_name}.z.*')
        if f.suffix.lstrip('.').isdigit()
    )
    print(f"Vorticity dumps: {min(z_dumps)}-{max(z_dumps)} ({len(z_dumps)} files)")

    dpd = 6  # dumps per day

    # ---- Figure 1: 6-panel vorticity evolution ----
    target_days = [0, 1, 3, 5, 7, 10]
    dumps = [d * dpd for d in target_days if d * dpd in z_dumps]

    fig, axes = plt.subplots(2, 3, figsize=(18, 9))
    for idx, dump in enumerate(dumps):
        ax = axes.flat[idx]
        z = read_bob_field(jobdir / f'{job_name}.z.{dump:04d}', plon, plat)
        z5 = z * 1e5
        day = dump / dpd
        vmax = min(np.abs(z5).max(), 15)
        cf = ax.contourf(lon2d, lat2d, z5,
                         levels=np.linspace(-vmax, vmax, 41),
                         cmap='RdBu_r', extend='both')
        ax.contour(lon2d, lat2d, z5,
                   levels=np.linspace(-vmax, vmax, 21),
                   colors='k', linewidths=0.3, alpha=0.3)
        ax.set_xlim(0, 360)
        ax.set_ylim(20, 80)
        ax.set_title(f'Day {day:.0f}', fontsize=12)
        if idx >= 3:
            ax.set_xlabel('Longitude')
        if idx % 3 == 0:
            ax.set_ylabel('Latitude')

    cbar = fig.colorbar(cf, ax=axes, orientation='vertical', shrink=0.8, pad=0.02)
    cbar.set_label(r'$\zeta \times 10^{-5}$ (s$^{-1}$)')
    fig.suptitle(f'Relative Vorticity - T{res} BTI', fontsize=14, fontweight='bold', y=0.98)
    plt.tight_layout(rect=[0, 0, 0.93, 0.96])
    out1 = jobdir / 'bti_evolution.png'
    plt.savefig(out1, dpi=150, bbox_inches='tight')
    print(f"Saved: {out1}")
    plt.close()

    # ---- Figure 2: Day-6 contour (Galewsky Fig 3 style) ----
    dump6 = 6 * dpd
    if dump6 in z_dumps:
        fig, ax = plt.subplots(figsize=(14, 5))
        z = read_bob_field(jobdir / f'{job_name}.z.{dump6:04d}', plon, plat)
        z5 = z * 1e5
        ci = 2.0
        ax.contour(lon2d, lat2d, z5, levels=np.arange(ci, 16, ci),
                   colors='black', linewidths=0.7)
        ax.contour(lon2d, lat2d, z5, levels=np.arange(-16, 0, ci),
                   colors='black', linewidths=0.7, linestyles='dashed')
        ax.contour(lon2d, lat2d, z5, levels=[0], colors='gray', linewidths=0.3)
        ax.set_xlim(0, 360)
        ax.set_ylim(20, 70)
        ax.set_xticks(np.arange(0, 361, 60))
        ax.set_xlabel('Longitude')
        ax.set_ylabel('Latitude')
        ax.set_title(f'Relative Vorticity - T{res} - Day 6 - del-2 diffusion (c.i. = 2e-5 /s)')
        plt.tight_layout()
        out2 = jobdir / 'bti_day6_contour.png'
        plt.savefig(out2, dpi=150, bbox_inches='tight')
        print(f"Saved: {out2}")
        plt.close()

    # ---- Figure 3: Zonal mean profiles day 0 vs day 6 ----
    fig, axes = plt.subplots(1, 3, figsize=(15, 5))
    configs = [
        ('z', r'$\zeta \times 10^{5}$ (s$^{-1}$)', 1e5),
        ('u', 'u (m/s)', 1.0),
        ('t', r"$\Phi' \times 10^{-3}$ (m$^2$/s$^2$)", 1e-3),
    ]
    for ax, (field, label, scale) in zip(axes, configs):
        f0 = jobdir / f'{job_name}.{field}.0000'
        f6 = jobdir / f'{job_name}.{field}.{dump6:04d}'
        if f0.exists() and f6.exists():
            d0 = read_bob_field(f0, plon, plat)
            d6 = read_bob_field(f6, plon, plat)
            ax.plot(d0.mean(axis=1) * scale, deglat, 'b-', lw=1.5, label='Day 0')
            ax.plot(d6.mean(axis=1) * scale, deglat, 'r--', lw=1.5, label='Day 6')
            ax.set_ylim(-10, 90)
            ax.set_xlabel(label)
            ax.set_ylabel('Latitude')
            ax.legend()
            ax.grid(True, alpha=0.3)
    fig.suptitle(f'Zonal Mean Profiles - T{res} BTI', fontsize=13, fontweight='bold')
    plt.tight_layout()
    out3 = jobdir / 'bti_profiles.png'
    plt.savefig(out3, dpi=150, bbox_inches='tight')
    print(f"Saved: {out3}")
    plt.close()


if __name__ == '__main__':
    main()
