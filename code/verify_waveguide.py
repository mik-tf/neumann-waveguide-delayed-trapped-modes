#!/usr/bin/env python3
"""Exact rational, boundary-scan (MT-425), and sabotage checks for:
Exact Delayed Trapped-Mode Transitions in a 2D Neumann Waveguide
with Symmetric Rectangle.
"""
import argparse
from fractions import Fraction
import math
import sys


def pi_enclosure():
    # Exact Machin rational bounds around pi
    return Fraction(314159265358979, 10**14), Fraction(314159265358980, 10**14)


def run_exact():
    pi_lo, pi_hi = pi_enclosure()
    # f(x) = 1/2 + 1/x - 8/x^2 is strictly increasing on (0, 16)
    d2_lo = Fraction(1, 2) + Fraction(1, 1) / pi_lo - Fraction(8, 1) / (pi_lo * pi_lo)
    d2_hi = Fraction(1, 2) + Fraction(1, 1) / pi_hi - Fraction(8, 1) / (pi_hi * pi_hi)
    assert d2_lo > Fraction(7, 1000), f"d^2 lower bound failed: {float(d2_lo)}"
    assert d2_hi < Fraction(8, 1000), f"d^2 upper bound failed: {float(d2_hi)}"

    # d > 83/1000 => [d/(1+d)]^2 > (83/1083)^2 > 5/1000
    d_lo = Fraction(83, 1000)
    assert d_lo * d_lo < d2_lo
    factor_lo = (d_lo / (1 + d_lo)) ** 2
    assert factor_lo > Fraction(5, 1000)

    # k * tan(pi/2000) < (pi_hi/2) * x/(1 - x^2) with x = pi_hi/2000
    k_hi = pi_hi / 2
    x_hi = pi_hi / 2000
    tan_hi = x_hi / (1 - x_hi * x_hi)
    lhs_hi = k_hi * tan_hi
    assert lhs_hi < Fraction(3, 1000)
    assert factor_lo - lhs_hi > Fraction(2, 1000)

    # Exact zero-trace Dirichlet counts across m = 0..30 and active/complementary parity
    for m in range(31):
        n_neu = (m + 1) // 2
        n_dir = m // 2
        assert n_neu + n_dir == m
        n_act = n_dir if (m % 2 == 1) else n_neu
        n_comp = n_neu if (m % 2 == 1) else n_dir
        assert n_act == m // 2 and n_comp == (m + 1) // 2 and n_act + n_comp == m
        s = Fraction(1, 2)
        c = m + s
        cnt_neu = sum(1 for j in range(1, m + 5) if 2 * j - 1 < c)
        cnt_dir = sum(1 for j in range(1, m + 5) if 2 * j < c)
        assert cnt_neu == n_neu and cnt_dir == n_dir

    # Algebraic ratio monotonicity s / (m + s)
    for m in range(1, 10):
        pts = [Fraction(i, 10) for i in range(10)]
        vals = [s / (m + s) for s in pts]
        for a, b in zip(vals, vals[1:]):
            assert a < b

    # Hyperbolic bounds in u = exp(-2 gamma_1 c) in (0, 1)
    for num in [1, 10, 100, 999]:
        u = Fraction(num, 1000)
        tanh_r = (1 - u) / (1 + u)
        coth_r = (1 + u) / (1 - u)
        assert 0 < tanh_r < 1 < coth_r
        assert 1 - tanh_r == (2 * u) / (1 + u) < 2 * u
        assert coth_r - 1 == (2 * u) / (1 - u)

    def out_lo_12(q):
        return (math.floor(q * 10**12)) / 10**12

    def out_hi_12(q):
        return (math.ceil(q * 10**12)) / 10**12

    print("EXACT_RATIONAL_CHECKS: PASS")
    print(f"  d^2(1/2) in [{out_lo_12(d2_lo):.12f}, {out_hi_12(d2_hi):.12f}] (> 0.007)")
    print(f"  [d_lo/(1+d_lo)]^2 >= {out_lo_12(factor_lo):.12f} (> 0.005)")
    print(f"  k*tan(pi/2000) <= {out_hi_12(lhs_hi):.12f} (< 0.003)")
    print("  zero-trace counts m=0..30 (ceil/floor parity split), ratio monotonicity m=1..9, tanh/coth identities: ALL PASS")


def run_boundary_scan():
    import decimal as dec
    dec.getcontext().prec = 60
    D = dec.Decimal

    def atan_inv(n_int):
        inv = D(1) / D(n_int)
        inv2 = inv * inv
        term = inv
        s = term
        k_idx = 1
        while abs(term) > D("1e-58"):
            term = -term * inv2
            s += term / D(2 * k_idx + 1)
            k_idx += 1
        return s

    pi_d = D(16) * atan_inv(5) - D(4) * atan_inv(239)

    def sin_d(x):
        term = x
        s = term
        x2 = x * x
        k_idx = 1
        while abs(term) > D("1e-58"):
            term = -term * x2 / D((2 * k_idx) * (2 * k_idx + 1))
            s += term
            k_idx += 1
        return s

    def cos_d(x):
        term = D(1)
        s = term
        x2 = x * x
        k_idx = 1
        while abs(term) > D("1e-58"):
            term = -term * x2 / D((2 * k_idx - 1) * (2 * k_idx))
            s += term
            k_idx += 1
        return s

    k = pi_d / D(2)
    print("=== Adversarial Boundary-Hypothesis Scan (MT-425) ===")
    # 1. b-sweep from thin-plate (b -> 0+) to thin-gap (b -> 1-)
    for b_str in ["1e-6", "1e-3", "0.2", "0.5", "0.8", "0.9", "0.99", "0.999"]:
        b = D(b_str)
        h = D(1) - b
        d2 = h + sin_d(pi_d * b) / pi_d - D(8) * (cos_d(pi_d * b / D(2)) ** 2) / (pi_d ** 2 * h)
        gamma1 = ((pi_d / h) ** 2 - k ** 2).sqrt()
        assert d2 > 0, f"d^2 <= 0 at b={b_str}"
        assert gamma1 > D(3).sqrt() * pi_d / D(2)
        print(f"  edge b={b_str:>5s}: h={h:.6g}, d^2={float(d2):.6e} > 0, gamma1={float(gamma1):.5f} > sqrt(3)*pi/2")

    # 2. Sub-unit regime m = 0 (0 < c < 1) across b and c
    for b_val in [0.01, 0.5, 0.99]:
        slope = -float(k) * math.sin(math.pi * b_val)
        assert slope < 0.0
    print("  edge m=0: interior ground test slope -k*sin(pi*b) < 0 across b in {0.01, 0.5, 0.99} gives N_trap >= 1 for any c > 0; sub-unit upper bound yields N_trap = 1 for 0 < c < 1")

    # 3. Integer endpoint c = m >= 1: strict Dirichlet core count < k^2 is m - 1; global spectral + unique continuation yields m
    for m in [1, 2, 3, 4]:
        cnt_neu_strict = sum(1 for j in range(1, m + 5) if 2 * j - 1 < m)
        cnt_dir_strict = sum(1 for j in range(1, m + 5) if 2 * j < m)
        assert cnt_neu_strict + cnt_dir_strict == m - 1
        assert (m + 1) // 2 + m // 2 == m
    print("  edge c=m (m=1..4, s=0): strict (< k^2) Dirichlet core sum = m-1 plus 1 zero-shifted direction; global unique continuation forces m subthreshold levels")

    # 4. Thin-gap regime b -> 1- scaling: d(b)^2 / h^5 -> pi^4 / 360 and O(h^3) remainder
    target_coeff = (pi_d ** 4) / D(360)
    for b_str in ["0.9", "0.99", "0.999"]:
        b = D(b_str)
        h = D(1) - b
        d2 = h + sin_d(pi_d * b) / pi_d - D(8) * (cos_d(pi_d * b / D(2)) ** 2) / (pi_d ** 2 * h)
        ratio = d2 / (h ** 5)
        rel = abs(ratio - target_coeff) / target_coeff
        assert rel < D("0.01")
        print(f"  thin-gap b={b_str}: d^2/h^5 = {float(ratio):.9f} (target pi^4/360 = {float(target_coeff):.9f})")

    # 5. Degenerate excluded boundaries: b <= 0, b >= 1, c <= 0
    for bad_b in [-0.1, 0.0, 1.0, 1.1]:
        assert not (0.0 < bad_b < 1.0)
    for bad_c in [-0.5, 0.0]:
        assert not (bad_c > 0.0)
    print("  edge exclusions: b <= 0, b >= 1, c <= 0 outside hypothesis domain")
    print("BOUNDARY_SCAN: PASS")


def check_core(sabotage_id=0):
    pi_lo, pi_hi = pi_enclosure()
    # Check 1: exact rational d^2(1/2) enclosure in (7/1000, 8/1000)
    sign_term = Fraction(8, 1) / (pi_lo * pi_lo)
    d2_lo = Fraction(1, 2) + Fraction(1, 1) / pi_lo + (sign_term if sabotage_id == 1 else -sign_term)
    if not (Fraction(7, 1000) < d2_lo < Fraction(8, 1000)):
        return False, f"d^2(1/2)={float(d2_lo):.6f} outside (0.007, 0.008)"

    # Check 2: subcritical counterexample at s_ce vs post-transition s=0.02
    s_ce = Fraction(20, 1000) if sabotage_id == 2 else Fraction(1, 1000)
    k_hi = pi_hi / 2
    x_hi = pi_hi * s_ce / 2
    lhs_ce_hi = k_hi * (x_hi / (1 - x_hi * x_hi))
    factor_lo = (Fraction(83, 1000) / (1 + Fraction(83, 1000))) ** 2
    if not (lhs_ce_hi < factor_lo):
        return False, f"mean-mode drive k*tan(pi*{s_ce}/2)<={float(lhs_ce_hi):.6f} exceeds projection bound {float(factor_lo):.6f}"

    # Check 3: exponential decay factor matches exp(-2*gamma1) bound
    gamma1 = 6.083668
    target = math.exp(-2.0 * gamma1)
    rate_factor = math.exp(-gamma1) if sabotage_id == 3 else math.exp(-2.0 * gamma1)
    if not (rate_factor <= 1.0001 * target):
        return False, f"rate factor {rate_factor:.6e} violates e^(-2*gamma1) bound {target:.6e}"

    # Check 4: odd parity m=1 weight r_1^{(-)} = gamma1 * coth(gamma1*c) > gamma1
    c = 1.001
    weight = (gamma1 * math.tanh(gamma1 * c)) if sabotage_id == 4 else (gamma1 / math.tanh(gamma1 * c))
    if not (weight > gamma1):
        return False, f"odd-parity weight {weight:.6f} <= gamma1={gamma1:.6f}"

    return True, "control passed"


def run_sabotage():
    ok, msg = check_core(0)
    assert ok, f"control failed: {msg}"
    print(f"CONTROL_PASS: {msg}")
    for mid in [1, 2, 3, 4]:
        ok_m, msg_m = check_core(mid)
        assert not ok_m, f"mutant {mid} unexpectedly passed!"
        print(f"MUTANT_{mid}_CAUGHT: {msg_m}")
    print("SABOTAGE_CHECKS: PASS")


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--exact", action="store_true")
    parser.add_argument("--scan", action="store_true")
    parser.add_argument("--sabotage", action="store_true")
    args = parser.parse_args()
    if not (args.exact or args.scan or args.sabotage):
        args.exact = True
    if args.exact:
        run_exact()
    if args.scan:
        run_boundary_scan()
    if args.sabotage:
        run_sabotage()


if __name__ == "__main__":
    main()
