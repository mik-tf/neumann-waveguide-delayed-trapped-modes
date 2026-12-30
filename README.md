# Exact Delayed Trapped-Mode Transitions in a Two-Dimensional Neumann Waveguide with a Symmetric Rectangular Obstacle

Michaël Perreault, ORCID [0009-0003-0017-7658](https://orcid.org/0009-0003-0017-7658), Independent researcher.

Version 1.0.1, 2026-12-30. (DOI: [10.5281/zenodo.25798710](https://doi.org/10.5281/zenodo.25798710))

[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.25798710.svg)](https://doi.org/10.5281/zenodo.25798710)

Exact variational characterization, analytical disproof of the universal `ceil(c)` count at `(b, c) = (1/2, 1.001)`, unique delayed transition `s_m(b) in (0, 1)`, and alternating `O(exp(-2 gamma_1 m))` convergence to `s_inf(b)` for trapped modes below `pi^2 / 4` in a 2D Neumann acoustic waveguide with symmetric rectangle `[-c, c] x [-b, b]`.

## Main results

- **Analytical disproof of universal `ceil(c)`:** While Hawkins and Parnovski proved `N_trap(b, c) = ceil(c)` in the fixed-`c` thin-gap limit `b -> 1-`, a squared transverse trace inequality with slack `d^2 = 1/2 + 1/pi - 8/pi^2 > 0.007` proves `N_trap(1/2, 1.001) = 1 < ceil(c) = 2` without modal truncation.
- **Unique delayed transition `s_m(b)`:** For every integer `m >= 1` and `c = m + s` (`0 < s < 1`), the active-parity threshold equation `k tan(k s) = F(m + s; b)` (`k = pi/2`) has a unique solution `s_m(b) in (0, 1)`, giving `N_trap(b, m + s) = m` for `0 <= s <= s_m(b)` and `m + 1` for `s_m(b) < s < 1`.
- **Alternating exponential offset limit:** As `m -> infinity`, `s_m(b)` converges to `s_inf(b) = (1/k) arctan(F_inf(b) / k)` at exact rate `O(exp(-2 gamma_1 m))` (`gamma_1 = sqrt((pi/(1-b))^2 - k^2)`), strictly from above for odd `m` and strictly from below for even `m`.

## Contents

| Path | What it is |
|:--|:--|
| `paper.md`, `neumann-waveguide-delayed-trapped-modes.pdf` | the research paper |
| `intro/intro.md`, `intro/intro.pdf` | a plain-language introduction |
| `lean/` | standalone Lean 4.36.0 development (`0 sorry`, `Challenge.lean` verified) |
| `code/` | zero-libm C99 interval certifier and rational/boundary/sabotage Python verifier |
| `scripts/` | 55-digit `mpmath` and independent 2D finite-difference verification suite |
| `figures/` | publication figures (`fig1_counterexample_and_transitions`, `fig2_exponential_alternation`) |
| `results/` | archived C99, Python, and Lean verification outputs |
| `references.bib` | BibTeX bibliography |
| `PROVENANCE.md` | authorship, verification boundaries, and priority audit record |

## Verification

```
pip install -r code/requirements.txt
make c99        # zero-libm strict C99 interval certifier (-O0 == -O2 == ASan+UBSan, FMA=0)
make check      # exact rational verification in Python fractions.Fraction
make mpmath     # 55-digit mpmath + independent 2D finite-difference verification
make scan       # adversarial boundary-hypothesis scan
make sabotage   # paired positive + failing sabotage controls
make figures    # redraws PDF and PNG figures
make lean       # builds Lean 4.36.0 proofs and runs leanchecker
```

## Cite as

Michaël Perreault, *Exact Delayed Trapped-Mode Transitions in a Two-Dimensional Neumann Waveguide with a Symmetric Rectangular Obstacle*, research paper, version 1.0.1, 2026. See `CITATION.cff`.

## Licenses

The text and figures are licensed under CC BY 4.0 (`LICENSE-paper.md`). The code and Lean 4 development are licensed under the MIT License (`LICENSE`).
