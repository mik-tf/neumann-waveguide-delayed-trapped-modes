# Provenance

Author model family: Gemini (Google)
Referee model family: ChatGPT (OpenAI)
Priority auditor model family: ChatGPT (OpenAI)

## Timeline

| Date (UTC) | Step | Commit |
|---|---|---|
| 2026-12-29 | Stage 1 mathematical derivation and Stage 2 cross-family adversarial priority audit (ChatGPT / OpenAI), scoping away from the fixed-$c$ thin-gap limit of Hawkins-Parnovski and targeting the finite-$b$ counterexample, unique delayed transition $s_m(b)$, and $O(e^{-2\gamma_1 m})$ exponential convergence. | worktree baseline |
| 2026-12-30 | Standalone Lean 4.36.0 proof library (`lean/WaveguideDelayed/`, `0 sorry`, standard axioms only, `leanchecker` exit `0`, paired with statement-audit template `lean/Challenge.lean` matching the 4 core theorems), zero-libm C99 interval certifier (`code/verify_waveguide.c`, `-O0 == -O1 == -O2 == -O3 == UBSan`, `FMA=0`, GCC 15.2 == GCC 13.3), 55-digit `mpmath` and 2D finite-difference verification (`scripts/verify_waveguide_50d.py`), and Annals figures. | `8dadc5933` |

## Authorship

- Idea and mathematical direction: Michaël Perreault (with consent of all named authors).
- AI assistance: disclosed in the paper's `Use of AI` section using canonical product-family names (`Gemini (Google)`, `ChatGPT (OpenAI)`, `Grok (xAI)`, `Qwen (Alibaba)`), checked by independent cross-family referees.

## Unformalized-Prose Lemma Inventory

| Lemma / Result | Status (new or cited) | Why not in Lean/C99 | Checked by independent referee family |
|---|---|---|---|
| Essential spectrum $\sigma_{\mathrm{ess}}(H_\pm) = [\pi^2/4, \infty)$ and Glazman characterization of $N_\pm(b, c)$ | cited | Infinite-dimensional Sobolev spaces and Weyl sequences on unbounded strips ([ELV94; KPV00; RS78]) outside zero-Mathlib Lean 4 kernel | ChatGPT (OpenAI) |
| Exterior/interior $H^{1/2}$ trace decomposition, $\mathcal{E}$-orthogonality of $V_0^\sigma$ and $w_R$, integer endpoint $c=m$ spectral-measure unique continuation, and Proposition 4 count equivalence | new | Infinite-dimensional trace space $H^{1/2}_{0,\mathrm{bot}}(0,1)$ and Helmholtz extension in $H^1(\Omega_{\mathrm{in}})$; zero-trace negative-mode parity sum `waveguide_zero_trace_count` plus $m=1,2,3$ regression formalized in Lean 4 | ChatGPT (OpenAI) |
| Projection inequality (16)-(19), thin-gap $O(\delta^5)$ / $O(\delta^3)$ scaling, strict positivity, Lipschitz continuity, and minimizer non-degeneracy (Lemma 1) of $F_\sigma(c; b)$ and $F_\infty(b)$ | new | Weak $H^{1/2}$ compactness and infinite-dimensional quadratic minimization; finite-$b$ trace slack `waveguide_trace_slack` and sampled untruncated C99 Bessel-tail enclosures certified deterministically | ChatGPT (OpenAI) |
| Monotonicity of $k\tan(ks)/(m+s)$ and $F_+(m+s;b)/(m+s)$, continuity crossing, hyperbolic bounds (23)-(26), Lipschitz transfer $\|s_m - s_\infty\| \le k^{-2}\|F_m - F_\infty\|$, and conditional Remark 5 prefactor | new | Transcendental calculus and quadratic variation on $[0, 1)$; abstract crossing uniqueness `waveguide_unique_crossing` and rational envelope `waveguide_exp_offset` formalized in Lean 4 | ChatGPT (OpenAI) |

## Cross-Family Adversarial Priority Audit

- Auditor model family: ChatGPT (OpenAI)
- Adjacent works audited (proof bodies and intermediate estimates checked): [KPV00] (doi:10.1017/S0022112099007028, Section 3 pp. 254-255, Theorem 3.1, eqs. (3.1)-(3.9), and Section 4 p. 258), [HP04] (arXiv:math/0111103, doi:10.1112/S0025579300015606, Section 2 pp. 4-5, Theorem 2.1, and Lemmas 3.1-3.2, 4.1, 5.1); abstracts and bibliographic records checked for [ELV94] (doi:10.1017/S0022112094000236), [DP98] (manual Oxford QJMAM 1998 check; DOI 10.1093/qjmam/51.3.477 omitted from `references.bib` because Crossref API omits second author L. Parnovski), [Eva92] (doi:10.1093/imamat/49.1.45), [EL91] (doi:10.1017/S0022112091002008), and [LM07] (doi:10.1016/j.wavemoti.2007.04.009).
- Scope note: Inspected full proof bodies and intermediate estimates of [KPV00] and [HP04], and abstracts/cross-references of [ELV94], [DP98], [Eva92], [EL91], and [LM07]. Specifically verified:
  - [KPV00] proves Dirichlet-Neumann bracketing $\lfloor c \rfloor \le N_{\mathrm{trap}}(b, c) \le \lceil c \rceil$ ($c \notin \mathbb{N}$), upper bound $N_{\mathrm{trap}}(b, m) \le m$, and strict subthreshold lower bound $m - 1$ at integers, explicitly remarking on p. 258 that rigorous analysis of the $b$-dependence inside $(m, m+1)$ is delicate and left open (Proposition 4 supplies the threshold unique-continuation equality $N_{\mathrm{trap}}(b, m) = m$).
  - [HP04] studies fixed $c = a$ in the thin-gap limit $\delta = 1 - b \to 0^+$, stating $n = -[-a] = \lceil a \rceil$ in that limit and computing $\delta^2$ and $\delta^{2/3}$ threshold asymptotics; our Theorem 1 proves that $n = \lceil c \rceil$ fails at finite $b = 1/2, c = 1.001$ while leaving their $\delta \to 0^+$ limit intact.
  - [ELV94], [DP98], [Eva92], [EL91], and [LM07] establish general existence, thin-plate $b=0$ large-$c$ asymptotics, numerical mode-matching, and embedded trapped-mode surveys without proving the exact finite-$b$ variational transition $k\tan(ks) = F(m+s; b)$, uniqueness of $s_m(b) \in (0, 1)$, or alternating $O(e^{-2\gamma_1 m})$ upper-bound convergence.
- Verdict: PASS (CLEAR, zero prior-art collision).
