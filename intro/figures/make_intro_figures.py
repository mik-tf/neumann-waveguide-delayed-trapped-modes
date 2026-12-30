#!/usr/bin/env python3
"""Generate companion introduction figure for:
Exact Delayed Trapped-Mode Transitions in a 2D Neumann Waveguide
with Symmetric Rectangle.
"""
import os
import numpy as np
from scipy.optimize import brentq
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import matplotlib.patches as patches

plt.rcParams.update({
    "font.family": "serif",
    "font.size": 9.5,
    "axes.labelsize": 10,
    "axes.titlesize": 10.5,
    "legend.fontsize": 8.2,
    "xtick.labelsize": 8.8,
    "ytick.labelsize": 8.8,
    "axes.linewidth": 0.8,
    "savefig.bbox": "tight",
    "savefig.pad_inches": 0.06,
})

OUT_DIR = os.path.dirname(os.path.abspath(__file__))


def eval_F_fast(b, c, parity, M_ext=60, N_int=45):
    h = 1.0 - b
    k = np.pi / 2.0
    P = np.zeros((M_ext, N_int))
    for j in range(M_ext):
        alp = (j + 0.5) * np.pi
        for n in range(N_int):
            bet = n * np.pi / h
            norm_n = np.sqrt((2.0 if n > 0 else 1.0) / h)
            if abs(alp - bet) < 1e-12:
                i1 = 0.5 * (-np.cos((alp + bet) - bet * b) + np.cos(alp * b)) / (alp + bet)
                i2 = 0.5 * h * np.sin(alp * b)
                P[j, n] = np.sqrt(2.0) * norm_n * (i1 + i2)
            else:
                t1 = (-np.cos(alp + bet * h) + np.cos(alp * b)) / (alp + bet)
                t2 = (-np.cos(alp - bet * h) + np.cos(alp * b)) / (alp - bet)
                P[j, n] = np.sqrt(2.0) * norm_n * 0.5 * (t1 + t2)
    kappa = np.array([0.0] + [np.sqrt(((j + 0.5) * np.pi) ** 2 - k ** 2) for j in range(1, M_ext)])
    gamma = np.array([np.sqrt((n * np.pi / h) ** 2 - k ** 2) for n in range(1, N_int)])
    r = gamma * np.tanh(gamma * c) if parity == "even" else gamma / np.tanh(gamma * c)
    H = np.diag(kappa) + (P[:, 1:] * r[None, :]) @ P[:, 1:].T
    p0 = P[:, 0]
    w = np.linalg.solve(H, p0)
    return 1.0 / float(p0 @ w)


def make_intro_fig():
    fig, (ax1, ax2) = plt.subplots(1, 2, figsize=(10.2, 3.85))
    plt.subplots_adjust(wspace=0.25)

    # Panel (a): Waveguide geometry schematic
    ax1.set_xlim(-2.6, 2.6)
    ax1.set_ylim(-1.85, 1.30)
    # Waveguide walls
    ax1.plot([-2.5, 2.5], [1.0, 1.0], color="#222222", lw=2.0)
    ax1.plot([-2.5, 2.5], [-1.0, -1.0], color="#222222", lw=2.0)
    # Symmetry axis y=0 in exterior
    ax1.plot([-2.5, -1.15], [0.0, 0.0], color="#1f77b4", lw=1.2, ls="--")
    ax1.plot([1.15, 2.5], [0.0, 0.0], color="#1f77b4", lw=1.2, ls="--", label=r"Dirichlet symmetry line ($y=0$)")
    # Rectangular obstacle [-c, c] x [-b, b]
    c_show, b_show = 1.15, 0.50
    rect = patches.Rectangle((-c_show, -b_show), 2 * c_show, 2 * b_show,
                             facecolor="#d62728", alpha=0.20, edgecolor="#d62728", lw=1.8,
                             label=r"Neumann obstacle $[-c, c] \times [-b, b]$")
    ax1.add_patch(rect)
    # Interface Gamma_c
    ax1.plot([c_show, c_show], [b_show, 1.0], color="#2ca02c", lw=2.2, label=r"Channel interface $\Gamma_c$")
    ax1.plot([-c_show, -c_show], [b_show, 1.0], color="#2ca02c", lw=2.2)
    # Dimension annotations
    ax1.annotate("", xy=(0.0, b_show), xytext=(0.0, 1.0),
                 arrowprops=dict(arrowstyle="<->", color="#222222", lw=1.0))
    ax1.text(0.10, 0.74, r"$h = 1 - b$", fontsize=9.0, va="center")
    ax1.text(0.0, 0.0, r"Obstacle", fontsize=9.2, ha="center", va="center", color="#991111")
    ax1.text(-c_show, -0.78, r"$-c$", fontsize=8.8, ha="center")
    ax1.text(c_show, -0.78, r"$+c$", fontsize=8.8, ha="center")
    ax1.text(2.10, 0.12, r"$y=0$", fontsize=8.3, color="#1f77b4")
    ax1.text(-2.35, 1.10, r"Neumann wall $y = +1$", fontsize=8.3)
    ax1.text(-2.35, -1.19, r"Neumann wall $y = -1$", fontsize=8.3)
    ax1.set_xticks([])
    ax1.set_yticks([])
    ax1.set_title(r"(a) Acoustic waveguide $\widetilde{\Omega}(b, c)$")
    ax1.legend(loc="lower center", frameon=True, framealpha=0.94, fontsize=7.6)

    # Panel (b): Delayed transition staircase vs ceil(c) for b = 0.2
    k = np.pi / 2.0
    jumps = []
    for m in [1, 2, 3]:
        par = "even" if (m % 2 == 0) else "odd"
        sm = brentq(lambda s: k * np.tan(k * s) - eval_F_fast(0.2, m + s, par), 1e-6, 0.999)
        jumps.append(m + sm)

    xs_true = [0.2, jumps[0], jumps[0], jumps[1], jumps[1], jumps[2], jumps[2], 3.4]
    ys_true = [1, 1, 2, 2, 3, 3, 4, 4]
    xs_ceil = [0.2, 1.0, 1.0, 2.0, 2.0, 3.0, 3.0, 3.4]
    ys_ceil = [1, 1, 2, 2, 3, 3, 4, 4]

    ax2.plot(xs_ceil, ys_ceil, color="#222222", lw=1.6, ls=":", label=r"Thin-gap ceiling $\lceil c \rceil$")
    ax2.plot(xs_true, ys_true, color="#1f77b4", lw=2.0, label=r"Exact count $N_{\mathrm{trap}}(0.2, c)$")
    for m, jc in zip([1, 2, 3], jumps):
        lbl = r"Delayed window $[m, m+s_m]$" if m == 1 else None
        ax2.fill_between([m, jc], [m, m], [m + 1, m + 1], color="#d62728", alpha=0.18, label=lbl)
    ax2.set_xlim(0.2, 3.4)
    ax2.set_ylim(0.7, 4.3)
    ax2.set_yticks([1, 2, 3, 4])
    ax2.set_xlabel(r"Obstacle half-length $c$")
    ax2.set_ylabel(r"Trapped modes below $\pi^2/4$")
    ax2.set_title(r"(b) Delayed mode birth at $b = 0.2$")
    ax2.legend(loc="upper left", frameon=True, framealpha=0.92, fontsize=8.0)
    ax2.grid(alpha=0.25, lw=0.6)

    fig.savefig(os.path.join(OUT_DIR, "fig1_waveguide_delayed_intro.pdf"))
    fig.savefig(os.path.join(OUT_DIR, "fig1_waveguide_delayed_intro.png"), dpi=300)
    plt.close(fig)


if __name__ == "__main__":
    make_intro_fig()
    print("INTRO_FIGURES_GENERATED: OK")
