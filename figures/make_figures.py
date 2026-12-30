#!/usr/bin/env python3
"""Generate publication figures for:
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


def build_data(b, M_ext=80, N_int=60):
    h = 1.0 - b
    k = np.pi / 2.0
    P = np.zeros((M_ext, N_int))
    for j in range(M_ext):
        alp = (j + 0.5) * np.pi
        for n in range(N_int):
            bet = n * np.pi / h
            norm_n = np.sqrt((2.0 if n > 0 else 1.0) / h)
            if abs(alp - bet) < 1e-12:
                i1 = 0.5 * (-np.cos((alp + bet) * 1.0 - bet * b) + np.cos(alp * b)) / (alp + bet)
                i2 = 0.5 * h * np.sin(alp * b)
                P[j, n] = np.sqrt(2.0) * norm_n * (i1 + i2)
            else:
                t1 = (-np.cos(alp + bet * h) + np.cos(alp * b)) / (alp + bet)
                t2 = (-np.cos(alp - bet * h) + np.cos(alp * b)) / (alp - bet)
                P[j, n] = np.sqrt(2.0) * norm_n * 0.5 * (t1 + t2)
    kappa = np.array([0.0] + [np.sqrt(((j + 0.5) * np.pi) ** 2 - k ** 2) for j in range(1, M_ext)])
    gamma = np.array([np.sqrt((n * np.pi / h) ** 2 - k ** 2) for n in range(1, N_int)])
    return P, kappa, gamma


def eval_F(P, kappa, gamma, c, parity):
    if parity == "inf":
        r = gamma
    elif parity == "even":
        r = gamma * np.tanh(gamma * c)
    else:
        r = gamma / np.tanh(gamma * c)
    P_hi = P[:, 1:]
    H = np.diag(kappa) + (P_hi * r[None, :]) @ P_hi.T
    p0 = P[:, 0]
    w = np.linalg.solve(H, p0)
    return 1.0 / float(p0 @ w)


def solve_sm(b, m, P, kappa, gamma):
    k = np.pi / 2.0
    par = "even" if (m % 2 == 0) else "odd"
    return brentq(lambda s: k * np.tan(k * s) - eval_F(P, kappa, gamma, m + s, par), 1e-7, 0.999999, xtol=1e-14)


def make_fig1():
    k = np.pi / 2.0
    ovl_05, kap_05, gam_05 = build_data(0.5, 80, 60)
    ovl_02, kap_02, gam_02 = build_data(0.2, 80, 60)

    s_grid = np.linspace(0.0, 0.024, 240)
    lhs_grid = k * np.tan(k * s_grid)
    F_grid = np.array([eval_F(ovl_05, kap_05, gam_05, 1.0 + s, "odd") for s in s_grid])
    s1_05 = solve_sm(0.5, 1, ovl_05, kap_05, gam_05)
    F_at_s1 = eval_F(ovl_05, kap_05, gam_05, 1.0 + s1_05, "odd")

    d2_05 = 0.5 + 1.0 / np.pi - 8.0 / (np.pi ** 2)
    d_05 = np.sqrt(d2_05)
    F_proj = (d_05 / (1.0 + d_05)) ** 2

    fig, (ax1, ax2) = plt.subplots(1, 2, figsize=(10.2, 3.85))
    plt.subplots_adjust(wspace=0.26)

    # Panel (a)
    ax1.axvspan(0.0, s1_05, color="#1f77b4", alpha=0.10, label=r"Subcritical ($N_{\mathrm{trap}} = 1$)")
    ax1.axvspan(s1_05, 0.024, color="#d62728", alpha=0.08, label=r"Supercritical ($N_{\mathrm{trap}} = 2$)")
    ax1.plot(s_grid, lhs_grid, color="#1f77b4", lw=2.0, label=r"$k \tan(k s)$")
    ax1.plot(s_grid, F_grid, color="#d62728", lw=2.0, ls="--", label=r"$F_-(1+s; 1/2)$")
    ax1.axhline(F_proj, color="#2ca02c", lw=1.4, ls="-.", label=r"$[d/(1+d)]^2 \approx 0.00654$")
    ax1.axvline(0.001, color="#555555", lw=1.0, ls=":")
    ax1.plot([0.001], [k * np.tan(k * 0.001)], "o", color="#1f77b4", ms=5.5, zorder=5)
    ax1.plot([0.001], [eval_F(ovl_05, kap_05, gam_05, 1.001, "odd")], "s", color="#d62728", ms=5.0, zorder=5)
    ax1.plot([s1_05], [F_at_s1], "o", color="black", ms=6.0, zorder=6)
    ax1.annotate(
        r"$s = 0.001$" "\n" r"($N_{\mathrm{trap}}=1$)",
        xy=(0.001, k * np.tan(k * 0.001)),
        xytext=(0.0032, 0.0115),
        arrowprops=dict(arrowstyle="->", color="#444444", lw=0.9),
        fontsize=8.3,
    )
    ax1.annotate(
        rf"$s_1(1/2) \approx {s1_05:.5f}$",
        xy=(s1_05, F_at_s1),
        xytext=(0.0145, 0.049),
        arrowprops=dict(arrowstyle="->", color="black", lw=0.9),
        fontsize=8.3,
    )
    ax1.set_xlim(0.0, 0.024)
    ax1.set_ylim(0.0, 0.060)
    ax1.set_xlabel(r"Fractional half-length $s = c - 1$")
    ax1.set_ylabel(r"Trace-energy slope")
    ax1.set_title(r"(a) Counterexample at $b = 1/2$, $c = 1 + s$")
    ax1.legend(loc="upper left", frameon=True, framealpha=0.92)
    ax1.grid(alpha=0.25, lw=0.6)

    # Panel (b): Delayed staircase N_trap(b, c) on c in (0, 3.3]
    def plot_staircase(ax, jumps, color, ls, label):
        xs = [0.001]
        ys = [1]
        for idx, jc in enumerate(jumps):
            xs.extend([jc, jc])
            ys.extend([idx + 1, idx + 2])
        xs.append(3.25)
        ys.append(len(jumps) + 1)
        ax.plot(xs, ys, color=color, lw=1.9, ls=ls, label=label)

    jumps_02 = [m + solve_sm(0.2, m, ovl_02, kap_02, gam_02) for m in [1, 2, 3]]
    jumps_05 = [m + solve_sm(0.5, m, ovl_05, kap_05, gam_05) for m in [1, 2, 3]]
    jumps_ceil = [1.0, 2.0, 3.0]
    plot_staircase(ax2, jumps_ceil, "#222222", ":", r"Thin-gap limit $\lceil c \rceil$ ($b \to 1^-$)")
    plot_staircase(ax2, jumps_05, "#d62728", "--", r"$N_{\mathrm{trap}}(0.5, c)$ ($s_\infty \approx 0.0149$)")
    plot_staircase(ax2, jumps_02, "#1f77b4", "-", r"$N_{\mathrm{trap}}(0.2, c)$ ($s_\infty \approx 0.0742$)")
    # Highlight sample verified FD points (exact grid multiples of hx=0.05 on b=0.2)
    sample_pts_02 = [(0.50, 1), (1.05, 1), (1.15, 2), (2.05, 2), (2.15, 3), (3.05, 3), (3.15, 4)]
    ax2.plot([p[0] for p in sample_pts_02], [p[1] for p in sample_pts_02], "o",
             color="#1f77b4", mfc="white", ms=5.2, mew=1.3, zorder=6, label=r"2D FD verification points ($b=0.2$)")
    ax2.set_xlim(0.0, 3.25)
    ax2.set_ylim(0.6, 4.45)
    ax2.set_yticks([1, 2, 3, 4])
    ax2.set_xlabel(r"Obstacle half-length $c$")
    ax2.set_ylabel(r"Trapped-mode count $N_{\mathrm{trap}}(b, c)$")
    ax2.set_title(r"(b) Delayed transition staircases $N_{\mathrm{trap}}(b, c)$")
    ax2.legend(loc="upper left", frameon=True, framealpha=0.92)
    ax2.grid(alpha=0.25, lw=0.6)

    fig.savefig(os.path.join(OUT_DIR, "fig1_counterexample_and_transitions.pdf"))
    fig.savefig(os.path.join(OUT_DIR, "fig1_counterexample_and_transitions.png"), dpi=300)
    plt.close(fig)


def make_fig2():
    import mpmath as mp
    mp.mp.dps = 40
    k = mp.pi / 2

    def build_mp(b_val, M_ext=55, N_int=40):
        b = mp.mpf(b_val)
        h = 1 - b
        P = mp.zeros(M_ext, N_int)
        for j in range(M_ext):
            alp = (mp.mpf(j) + mp.mpf("0.5")) * mp.pi
            for n in range(N_int):
                bet = mp.mpf(n) * mp.pi / h
                norm_n = mp.sqrt((mp.mpf(2) if n > 0 else mp.mpf(1)) / h)
                if abs(alp - bet) < mp.mpf("1e-30"):
                    i1 = mp.mpf("0.5") * (-mp.cos((alp + bet) - bet * b) + mp.cos(alp * b)) / (alp + bet)
                    i2 = mp.mpf("0.5") * h * mp.sin(alp * b)
                    P[j, n] = mp.sqrt(2) * norm_n * (i1 + i2)
                else:
                    t1 = (-mp.cos(alp + bet * h) + mp.cos(alp * b)) / (alp + bet)
                    t2 = (-mp.cos(alp - bet * h) + mp.cos(alp * b)) / (alp - bet)
                    P[j, n] = mp.sqrt(2) * norm_n * mp.mpf("0.5") * (t1 + t2)
        kap = [mp.mpf(0)] + [mp.sqrt(((mp.mpf(j) + mp.mpf("0.5")) * mp.pi) ** 2 - k ** 2) for j in range(1, M_ext)]
        gam = [mp.sqrt((mp.mpf(n) * mp.pi / h) ** 2 - k ** 2) for n in range(1, N_int)]
        return P, kap, gam

    def eval_F_mp(P, kap, gam, c, par):
        M_ext, N_int = P.rows, P.cols
        if par == "inf":
            r = list(gam)
        elif par == "even":
            r = [g * mp.tanh(g * c) for g in gam]
        else:
            r = [g / mp.tanh(g * c) for g in gam]
        H = mp.zeros(M_ext, M_ext)
        for i in range(M_ext):
            H[i, i] = kap[i]
        for i in range(M_ext):
            for j in range(i, M_ext):
                s = H[i, j]
                for n in range(1, N_int):
                    s += r[n - 1] * P[i, n] * P[j, n]
                H[i, j] = s
                H[j, i] = s
        p_vec = mp.matrix([P[j, 0] for j in range(M_ext)])
        x = mp.lu_solve(H, p_vec)
        return mp.mpf(1) / sum(p_vec[j] * x[j] for j in range(M_ext))

    results = {}
    for b_str in ["0.2", "0.5"]:
        b_mp = mp.mpf(b_str)
        h = 1 - b_mp
        g1 = float(mp.sqrt((mp.pi / h) ** 2 - k ** 2))
        P, kap, gam = build_mp(b_str, 50, 35)
        F_inf = eval_F_mp(P, kap, gam, mp.mpf(100), "inf")
        s_inf = mp.atan(F_inf / k) / k
        ms = [1, 2, 3, 4]
        errs = []
        signed_scaled = []
        for m in ms:
            par = "even" if (m % 2 == 0) else "odd"
            s0 = s_inf * mp.mpf("0.98")
            s1 = s_inf * mp.mpf("1.02")
            f0 = k * mp.tan(k * s0) - eval_F_mp(P, kap, gam, m + s0, par)
            f1 = k * mp.tan(k * s1) - eval_F_mp(P, kap, gam, m + s1, par)
            for _ in range(12):
                if abs(s1 - s0) < mp.mpf("1e-28") or abs(f1 - f0) < mp.mpf("1e-32"):
                    break
                s2 = s1 - f1 * (s1 - s0) / (f1 - f0)
                s0, f0, s1 = s1, f1, s2
                f1 = k * mp.tan(k * s1) - eval_F_mp(P, kap, gam, m + s1, par)
            diff = float(s1 - s_inf)
            errs.append(abs(diff))
            signed_scaled.append(diff * np.exp(2.0 * g1 * m))
        results[b_str] = (g1, ms, errs, signed_scaled)

    fig, (ax1, ax2) = plt.subplots(1, 2, figsize=(10.2, 3.85))
    plt.subplots_adjust(wspace=0.28)

    # Panel (a): Exponential convergence
    g1_02, ms_02, err_02, sc_02 = results["0.2"]
    g1_05, ms_05, err_05, sc_05 = results["0.5"]
    m_line = np.linspace(1.0, 4.0, 50)
    c_02 = err_02[0] * np.exp(2.0 * g1_02 * 1.0)
    c_05 = err_05[0] * np.exp(2.0 * g1_05 * 1.0)
    ax1.semilogy(m_line, c_02 * np.exp(-2.0 * g1_02 * m_line), "--", color="#1f77b4", lw=1.2, alpha=0.8)
    ax1.semilogy(m_line, c_05 * np.exp(-2.0 * g1_05 * m_line), "--", color="#d62728", lw=1.2, alpha=0.8)
    ax1.semilogy(ms_02, err_02, "o", color="#1f77b4", ms=6.0, label=rf"$b = 0.2$ ($2\gamma_1 \approx {2*g1_02:.3f}$)")
    ax1.semilogy(ms_05, err_05, "s", color="#d62728", ms=5.8, label=rf"$b = 0.5$ ($2\gamma_1 \approx {2*g1_05:.3f}$)")
    ax1.set_xticks([1, 2, 3, 4])
    ax1.set_xlim(0.8, 4.2)
    ax1.set_ylim(1e-26, 1e-3)
    ax1.set_xlabel(r"Obstacle length index $m$")
    ax1.set_ylabel(r"Offset discrepancy $|s_m(b) - s_\infty(b)|$")
    ax1.set_title(r"(a) Exponential rate $O(e^{-2\gamma_1 m})$")
    ax1.legend(loc="lower left", frameon=True, framealpha=0.92)
    ax1.grid(True, which="both", alpha=0.22, lw=0.5)

    # Panel (b): Rescaled alternating sign (s_m - s_inf) * exp(2*gamma_1*m)
    ax2.axhline(0.0, color="#333333", lw=1.0, ls=":")
    # Normalize each by its m=1 amplitude for clean visual comparison
    sc_02_n = [v / abs(sc_02[0]) for v in sc_02]
    sc_05_n = [v / abs(sc_05[0]) for v in sc_05]
    ax2.plot(ms_02, sc_02_n, "o-", color="#1f77b4", lw=1.6, ms=6.5, label=r"$b = 0.2$ (normalized)")
    ax2.plot(ms_05, sc_05_n, "s--", color="#d62728", lw=1.6, ms=5.2, label=r"$b = 0.5$ (normalized)")
    ax2.set_xticks([1, 2, 3, 4])
    ax2.set_xlim(0.8, 4.2)
    ax2.set_ylim(-1.35, 1.75)
    ax2.set_xlabel(r"Obstacle length index $m$")
    ax2.set_ylabel(r"Normalized $(s_m - s_\infty)\, e^{2\gamma_1 m}$")
    ax2.set_title(r"(b) Strict odd/even alternation around $s_\infty(b)$")
    ax2.legend(loc="upper center", ncol=2, frameon=True, framealpha=0.94, fontsize=8.0)
    ax2.grid(alpha=0.25, lw=0.6)

    fig.savefig(os.path.join(OUT_DIR, "fig2_exponential_alternation.pdf"))
    fig.savefig(os.path.join(OUT_DIR, "fig2_exponential_alternation.png"), dpi=300)
    plt.close(fig)


if __name__ == "__main__":
    make_fig1()
    make_fig2()
    print("FIGURES_GENERATED: OK")
