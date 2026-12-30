#!/usr/bin/env python3
"""Independent 55-digit mpmath + 2D cell-centered finite-difference cross-check for:
Exact Delayed Trapped-Mode Transitions in a 2D Neumann Waveguide
with Symmetric Rectangle.
"""
import argparse
import sys
import mpmath as mp
import numpy as np
from scipy.optimize import brentq
from scipy.sparse import lil_matrix
from scipy.sparse.linalg import eigsh


def build_overlap_mp(b, M_ext, N_int):
    h = mp.mpf(1) - b
    k = mp.pi / 2
    P = mp.zeros(M_ext, N_int)
    for j in range(M_ext):
        alp = (mp.mpf(j) + mp.mpf("0.5")) * mp.pi
        for n in range(N_int):
            bet = mp.mpf(n) * mp.pi / h
            norm_n = mp.sqrt((mp.mpf(2) if n > 0 else mp.mpf(1)) / h)
            if abs(alp - bet) < mp.mpf("1e-35"):
                i1 = mp.mpf("0.5") * (-mp.cos((alp + bet) * 1 - bet * b) + mp.cos(alp * b)) / (alp + bet)
                i2 = mp.mpf("0.5") * h * mp.sin(alp * b)
                P[j, n] = mp.sqrt(2) * norm_n * (i1 + i2)
            else:
                t1 = (-mp.cos(alp + bet * h) + mp.cos(alp * b)) / (alp + bet)
                t2 = (-mp.cos(alp - bet * h) + mp.cos(alp * b)) / (alp - bet)
                P[j, n] = mp.sqrt(2) * norm_n * mp.mpf("0.5") * (t1 + t2)
    kappa = [mp.mpf(0)] + [mp.sqrt(((mp.mpf(j) + mp.mpf("0.5")) * mp.pi) ** 2 - k ** 2) for j in range(1, M_ext)]
    gamma = [mp.sqrt((mp.mpf(n) * mp.pi / h) ** 2 - k ** 2) for n in range(1, N_int)]
    return P, kappa, gamma


def compute_F_mp(P, kappa, gamma, c, parity):
    M_ext = P.rows
    N_int = P.cols
    if parity == "inf":
        r = list(gamma)
    elif parity == "even":
        r = [g * mp.tanh(g * c) for g in gamma]
    else:
        r = [g / mp.tanh(g * c) for g in gamma]
    H = mp.zeros(M_ext, M_ext)
    for i in range(M_ext):
        H[i, i] = kappa[i]
    for i in range(M_ext):
        for j in range(i, M_ext):
            s = H[i, j]
            for n in range(1, N_int):
                s += r[n - 1] * P[i, n] * P[j, n]
            H[i, j] = s
            H[j, i] = s
    p_vec = mp.matrix([P[j, 0] for j in range(M_ext)])
    x = mp.lu_solve(H, p_vec)
    denom = sum(p_vec[j] * x[j] for j in range(M_ext))
    return mp.mpf(1) / denom


def fd_count_below_threshold(b, c, L_x=10.0, hx=0.05, hy=0.05):
    """Independent 2D cell-centered finite-difference check of N_+(b, c) and N_-(b, c)
    on quarter-waveguide Omega_+(b, c) = ((0, L_x) x (0, 1)) \\ ((0, c] x (0, b]).
    """
    nx = int(round(L_x / hx))
    ny = int(round(1.0 / hy))
    hx = L_x / nx
    hy = 1.0 / ny
    # Cell centers x_i = (i + 0.5)*hx, y_j = (j + 0.5)*hy
    active = np.zeros((nx, ny), dtype=bool)
    idx_map = -np.ones((nx, ny), dtype=int)
    cnt = 0
    for i in range(nx):
        xc = (i + 0.5) * hx
        for j in range(ny):
            yc = (j + 0.5) * hy
            if not (xc < c and yc < b):
                active[i, j] = True
                idx_map[i, j] = cnt
                cnt += 1

    def solve_parity(parity):
        A = lil_matrix((cnt, cnt), dtype=float)
        inv_hx2 = 1.0 / (hx * hx)
        inv_hy2 = 1.0 / (hy * hy)
        for i in range(nx):
            for j in range(ny):
                if not active[i, j]:
                    continue
                row = idx_map[i, j]
                diag = 0.0
                # x-left
                if i == 0:
                    if parity == "odd":
                        # Dirichlet u=0 at x=0: ghost = -u
                        diag += 2.0 * inv_hx2
                    # even: Neumann du/dx=0 at x=0 -> ghost = u -> 0
                elif active[i - 1, j]:
                    A[row, idx_map[i - 1, j]] = -inv_hx2
                    diag += inv_hx2
                # else: Neumann on obstacle face x=c -> 0
                # x-right
                if i == nx - 1:
                    # Dirichlet at truncation x = L_x
                    diag += 2.0 * inv_hx2
                elif active[i + 1, j]:
                    A[row, idx_map[i + 1, j]] = -inv_hx2
                    diag += inv_hx2
                # y-bottom
                if j == 0:
                    # Dirichlet u=0 at y=0 (since x > c for active j=0)
                    diag += 2.0 * inv_hy2
                elif active[i, j - 1]:
                    A[row, idx_map[i, j - 1]] = -inv_hy2
                    diag += inv_hy2
                # else: Neumann at y=b -> 0
                # y-top
                if j < ny - 1 and active[i, j + 1]:
                    A[row, idx_map[i, j + 1]] = -inv_hy2
                    diag += inv_hy2
                # else: Neumann at y=1 -> 0
                A[row, row] = diag
        A_csc = A.tocsc()
        evals = eigsh(A_csc, k=6, sigma=0.0, which="LM", return_eigenvectors=False)
        evals = np.sort(evals)
        # Exact discrete transverse Dirichlet-Neumann threshold on uniform cell grid
        k2_disc = (4.0 / (hy * hy)) * (np.sin(np.pi * hy / 4.0) ** 2)
        return evals, int(np.sum(evals < k2_disc)), k2_disc

    ev_even, n_even, k2_d = solve_parity("even")
    ev_odd, n_odd, _ = solve_parity("odd")
    return n_even, n_odd, ev_even, ev_odd, k2_d


def run_mpmath():
    mp.mp.dps = 55
    k = mp.pi / 2
    print("=== 1. 55-Digit Analytical Counterexample (b = 0.5, c = 1.001) ===")
    d2_exact = mp.mpf("0.5") + 1 / mp.pi - 8 / (mp.pi ** 2)
    d_exact = mp.sqrt(d2_exact)
    F_proj = (d_exact / (1 + d_exact)) ** 2
    lhs_ce = k * mp.tan(k * mp.mpf("0.001"))
    P_ce, kap_ce, gam_ce = build_overlap_mp(mp.mpf("0.5"), 36, 26)
    F_ce = compute_F_mp(P_ce, kap_ce, gam_ce, mp.mpf("1.001"), "odd")
    print(f"  d^2(1/2)       = {mp.nstr(d2_exact, 45)}")
    print(f"  [d/(1+d)]^2    = {mp.nstr(F_proj, 45)}")
    print(f"  k*tan(pi/2000) = {mp.nstr(lhs_ce, 45)}")
    print(f"  F(1.001; 0.5)  = {mp.nstr(F_ce, 30)}")
    assert d2_exact > mp.mpf("0.007")
    assert F_proj > mp.mpf("0.005")
    assert lhs_ce < mp.mpf("0.003")
    assert F_ce > lhs_ce

    print("\n=== 2. 55-Digit Exponential Convergence & Alternation across b in {0.2, 0.5, 0.8} ===")
    for b_str in ["0.2", "0.5", "0.8"]:
        b = mp.mpf(b_str)
        h = 1 - b
        gamma1 = mp.sqrt((mp.pi / h) ** 2 - k ** 2)
        e2g1 = mp.exp(2 * gamma1)
        P, kap, gam = build_overlap_mp(b, 36, 26)
        F_inf = compute_F_mp(P, kap, gam, mp.mpf(100), "inf")
        s_inf = mp.atan(F_inf / k) / k
        print(f"  b={b_str}: gamma1={mp.nstr(gamma1, 15)}, exp(2*gamma1)={mp.nstr(e2g1, 12)}, s_inf={mp.nstr(s_inf, 25)}")
        prev_err = None
        m_max = 3 if b_str == "0.8" else 4
        for m in range(1, m_max + 1):
            par = "even" if (m % 2 == 0) else "odd"
            # Fast secant + bracketed refinement
            def f_root(s):
                return k * mp.tan(k * s) - compute_F_mp(P, kap, gam, m + s, par)
            s0 = s_inf * mp.mpf("0.98")
            s1 = s_inf * mp.mpf("1.02")
            f0 = f_root(s0)
            f1 = f_root(s1)
            for _ in range(12):
                if abs(f1 - f0) < mp.mpf("1e-50") or abs(s1 - s0) < mp.mpf("1e-48"):
                    break
                s2 = s1 - f1 * (s1 - s0) / (f1 - f0)
                if s2 <= 0 or s2 >= 1:
                    s2 = mp.mpf("0.5") * (s0 + s1)
                s0, f0 = s1, f1
                s1 = s2
                f1 = f_root(s1)
            s_m = s1
            diff = s_m - s_inf
            if m % 2 == 1:
                assert diff > 0, f"Expected s_{m} > s_inf for odd m"
            else:
                assert diff < 0, f"Expected s_{m} < s_inf for even m"
            err = abs(diff)
            ratio_str = ""
            if prev_err is not None and err > mp.mpf("1e-50"):
                ratio_str = f"  decay_ratio={mp.nstr(prev_err / err, 10)}"
            print(f"    m={m} ({par:4s}): s_m={mp.nstr(s_m, 22)}  s_m-s_inf={mp.nstr(diff, 6)}{ratio_str}")
            prev_err = err

    print("\n=== 3. Independent 2D Cell-Centered FD Eigenvalue Cross-Check ===")
    fd_cases = [
        (0.5, 1.001, 1), (0.5, 1.12, 2),
        (0.2, 0.50, 1), (0.2, 1.05, 1), (0.2, 1.15, 2),
        (0.2, 2.05, 2), (0.2, 2.15, 3), (0.2, 3.05, 3), (0.2, 3.15, 4),
    ]
    for b, c, exp_n in fd_cases:
        ne, no, eve, evo, k2_d = fd_count_below_threshold(b, c, L_x=20.0, hx=0.05, hy=0.025)
        snapped_c = round(c / 0.05) * 0.05
        print(f"  FD (b={b}, c={c}, c_grid={snapped_c:.2f}): N_even={ne}, N_odd={no}, N_total={ne+no} (expected {exp_n}), lam1_even={eve[0]:.5f}, lam1_odd={evo[0]:.5f}, k2_disc={k2_d:.5f}")
        assert ne + no == exp_n


def run_sabotage():
    # Sabotage test on 55-digit verifier: verify wrong root s=0.02 at b=0.5 fails residual
    mp.mp.dps = 30
    k = mp.pi / 2
    P, kap, gam = build_overlap_mp(mp.mpf("0.5"), 36, 26)
    s0 = mp.mpf("0.0148")
    s1 = mp.mpf("0.0150")
    f0 = k * mp.tan(k * s0) - compute_F_mp(P, kap, gam, 1 + s0, "odd")
    f1 = k * mp.tan(k * s1) - compute_F_mp(P, kap, gam, 1 + s1, "odd")
    for _ in range(6):
        s2 = s1 - f1 * (s1 - s0) / (f1 - f0)
        s0, f0, s1 = s1, f1, s2
        f1 = k * mp.tan(k * s1) - compute_F_mp(P, kap, gam, 1 + s1, "odd")
    res_good = abs(f1)
    res_bad = abs(k * mp.tan(k * mp.mpf("0.02")) - compute_F_mp(P, kap, gam, mp.mpf("1.02"), "odd"))
    assert res_good < mp.mpf("1e-12")
    assert res_bad > mp.mpf("1e-2")
    print(f"55D_SABOTAGE_PASS: good_res={mp.nstr(res_good, 4)} < 1e-12, bad_res={mp.nstr(res_bad, 4)} > 1e-2")


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--mpmath", action="store_true")
    parser.add_argument("--sabotage", action="store_true")
    args = parser.parse_args()
    if not (args.mpmath or args.sabotage):
        args.mpmath = True
    if args.mpmath:
        run_mpmath()
    if args.sabotage:
        run_sabotage()
    print("VERIFY_50D_ALL_PASS")


if __name__ == "__main__":
    main()
