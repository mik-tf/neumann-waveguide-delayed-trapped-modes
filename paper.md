---
title: "Exact Delayed Trapped-Mode Transitions in a Two-Dimensional Neumann Waveguide with a Symmetric Rectangular Obstacle"
description: "Analytical disproof of a universal ceil(c) trapped-mode count at finite obstacle thickness (N_trap(1/2, 1.001) = 1 strictly below 2), exact variational threshold characterization of unique delayed transitions s_m(b) in (0, 1) for all integers m >= 1, and alternating O(exp(-2 gamma_1 m)) exponential convergence to s_inf(b)."
author: "Michaël Perreault"
date: "2026-12-30"
format: "article"
mainfont: "Latin Modern Roman"
mainfontoptions: "SmallCapsFont=Latin Modern Roman Caps"
sansfont: "Latin Modern Sans"
monofont: "Latin Modern Mono"
greekfont: "cmunrm.otf"
greekfontoptions: "BoldFont=cmunbx.otf,ItalicFont=cmunti.otf,BoldItalicFont=cmunbi.otf"
toc: false
header_footer_policy: "all"
footer: "© 2026 Michaël Perreault · CC BY 4.0"
pageof: true
date_footer: "YYYY-MM-DD"
header-includes:
  - \usepackage{float}
  - \floatplacement{figure}{H}
header_title: "Delayed waveguide trapped-mode transitions"
---

Michaël Perreault, ORCID 0009-0003-0017-7658, Independent researcher.

**Abstract.** Consider the 2D Neumann Laplacian on $\widetilde{\Omega}(b, c) = (\mathbb{R} \times (-1, 1)) \setminus ([-c, c] \times [-b, b])$ ($0 < b < 1$, $c > 0$), restricted to the $y$-antisymmetric subspace with essential spectrum $[k^2, \infty)$ ($k = \pi/2$); let $N_{\mathrm{trap}}(b, c)$ count eigenvalues below $k^2$. First, while Hawkins and Parnovski proved $N_{\mathrm{trap}}(b, c) = \lceil c \rceil$ at fixed $c$ as $b \to 1^-$, universal $\lceil c \rceil$ counting fails at finite width: an explicit transverse trace inequality with slack $d(1/2)^2 = 1/2 + 1/\pi - 8/\pi^2 > 0.007$ proves without modal truncation that $N_{\mathrm{trap}}(1/2, 1.001) = 1 < \lceil 1.001 \rceil = 2$. Second, for $c = m + s$ (integer $m \ge 1$, $s \in (0, 1)$), an exterior-interior trace decomposition defines $\mathcal{F}_{\sigma}(\cdot; c, b)$ on $H^{1/2}_{0,\mathrm{bot}}(0, 1)$ and infimum $F_{\sigma}(c; b)$ in active $x$-parity ($\sigma = +$ even $m$, $\sigma = -$ odd $m$) so $N_{\mathrm{trap}}(b, m + s) = m + 1$ if and only if $k \tan(k s) > F_{\sigma}(m + s; b)$, else $m$. Via direct and $(m+s)$-weighted monotonicity and Lipschitz continuity, a unique delayed transition $s_m(b) \in (0, 1)$ exists in every $(m, m+1)$. Third, as $m \to \infty$, $s_m(b)$ converges to $s_\infty(b) = \frac{1}{k}\arctan(F_\infty(b)/k)$ within $O(e^{-2\gamma_1 m})$ ($\gamma_1 = \sqrt{(\pi/(1-b))^2 - k^2}$), strictly above $s_\infty(b)$ for odd $m$ and below for even $m$ (matching the exact $e^{-2\gamma_1 m}$ rate when the limiting minimizer's first interior amplitude is nonzero). Core lemmas are formalized in Lean 4.36.0 (`0` `sorry`, standard axioms), and infinite-dimensional bounds are cross-checked by a zero-`libm` C99 certifier, 55-digit `mpmath`, and 2D finite differences.

**Keywords.** Acoustic waveguide; trapped modes; Neumann Laplacian; variational trace decomposition; delayed transition; exponential convergence; Lean 4.

**MSC 2020.** 35P15 (primary); 35J05, 47A75, 76Q05 (secondary).

*Version 1.0.1, 2026-12-30. DOI: [doi:10.5281/zenodo.25798710](https://doi.org/10.5281/zenodo.25798710). Research paper. The text is licensed under CC BY 4.0; the accompanying code is MIT-licensed.*

```{=latex}
\newtheorem{proposition}[theorem]{Proposition}
\theoremstyle{remark}
\newtheorem{remark}[theorem]{Remark}
```

# Introduction {#sec.intro}

## Physical setting and prior literature {#sec.background}

Trapped modes in two-dimensional acoustic waveguides and water-wave channels are $L^2$-localized eigenfunctions of the Neumann Laplacian lying below a symmetry-induced cutoff of the continuous spectrum [EL91; Eva92; ELV94; LM07]. For the symmetric rectangular obstacle of half-length $c > 0$ and half-width $b \in (0, 1)$,
$$\widetilde{\Omega}(b, c) := \bigl(\mathbb{R} \times (-1, 1)\bigr) \setminus \bigl([-c, c] \times [-b, b]\bigr), \tag{1}$$
the full Neumann spectrum on $\widetilde{\Omega}(b, c)$ is $[0, \infty)$, so trapped modes are embedded in the continuous spectrum unless restricted to an invariant symmetry subspace [ELV94; DP98]. Restricting to functions odd in $y$ reduces the problem to the upper half-domain $\Omega^+(b, c) := (\mathbb{R} \times (0, 1)) \setminus ([-c, c] \times (0, b])$ with Dirichlet condition $u = 0$ on $\{y = 0, |x| > c\}$ and Neumann condition $\partial_n u = 0$ on $\{y = 1\}$ and on the obstacle boundary $\{y = b, |x| < c\} \cup \{|x| = c, 0 < y < b\}$. Let $H(b, c)$ denote this self-adjoint realization of $-\Delta$ on $L^2(\Omega^+(b, c))$. Its essential spectrum is $[k^2, \infty)$ with cutoff $k := \pi/2$ ($k^2 = \pi^2/4$), so discrete eigenvalues below $k^2$ are isolated and variationally stable [ELV94; KPV00].

Evans, Levitin, and Vassiliev [ELV94] proved that $N_{\mathrm{trap}}(b, c) := \dim \mathbf{1}_{[0, k^2)}(H(b, c)) \ge 1$ for every $b \in (0, 1)$ and $c > 0$, while Davies and Parnovski [DP98] generalized existence and non-existence criteria via energy transference. Khallaf, Parnovski, and Vassiliev [KPV00, Sec. 3, Theorem 3.1] applied Dirichlet-Neumann bracketing along $|x| = c$ to establish the integer bounds $\lfloor c \rfloor \le N_{\mathrm{trap}}(b, c) \le \lceil c \rceil$ for non-integer $c$, the upper bound $N_{\mathrm{trap}}(b, m) \le m$ and subthreshold lower bound $m - 1$ at positive integers $c = m$, and the asymptotic law $N_{\mathrm{trap}}(b, c) \sim c$ as $c \to \infty$ (the additional exact equality $N_{\mathrm{trap}}(b, m) = m$ for every positive integer $m \ge 1$ follows by combining their bracketing with threshold unique continuation, proved in Proposition \ref{prop:equivalence}), while noting explicitly that rigorous $b$-dependence inside $(m, m+1)$ is delicate because moving the Neumann boundary violates domain monotonicity. Evans [Eva92] analyzed the infinitely thin plate $b = 0$ at large $c$, and Evans and Linton [EL91] developed truncated mode-matching equations for rectangular blocks. In the thick-obstacle thin-gap limit $\delta = 1 - b \to 0^+$ at fixed $c$, Hawkins and Parnovski [HP04, Section 2 and Theorem 2.1] derived $\delta^2$ and $\delta^{2/3}$ eigenvalue convergence rates toward $k^2$ and wrote $N_{\mathrm{trap}}(b, c) = -[-c] = \lceil c \rceil$.

A dated literature search conducted on 30 December 2026 UTC (29 December local time) across arXiv, OpenAlex, Crossref, Zenodo, GitHub, Hexagon, and the Lean Zulip archive through 25 October 2026, paired with inspection of [HP04; KPV00] and abstracts/bibliographic records of [EL91; Eva92; ELV94; DP98; LM07], located no prior proof establishing an explicit finite-$b$ counterexample to $N_{\mathrm{trap}} = \lceil c \rceil$, uniqueness of the delayed transition $s_m(b) \in (0, 1)$ for every $m \ge 1$ and $b \in (0, 1)$, or the alternating exponential offset convergence $|s_m(b) - s_\infty(b)| = O(e^{-2\gamma_1 m})$.

## Main results {#sec.results}

By $x$-reflection symmetry $x \mapsto -x$, the operator $H(b, c)$ splits orthogonally into $x$-even ($H_+$) and $x$-odd ($H_-$) parts on the quarter-domain
$$\Omega_+(b, c) := \bigl((0, \infty) \times (0, 1)\bigr) \setminus \bigl((0, c] \times (0, b]\bigr) = \Omega_{\mathrm{in}}(b, c) \cup \Gamma_c \cup \Omega_{\mathrm{ext}}(c), \tag{2}$$
where $\Omega_{\mathrm{in}}(b, c) := (0, c) \times (b, 1)$ has gap width $h := 1 - b \in (0, 1)$, $\Omega_{\mathrm{ext}}(c) := (c, \infty) \times (0, 1)$ is the exterior semi-strip, and $\Gamma_c := \{c\} \times (b, 1)$ is the coupling interface. Thus $N_{\mathrm{trap}}(b, c) = N_+(b, c) + N_-(b, c)$, where $N_\sigma(b, c) := \dim \mathbf{1}_{[0, k^2)}(H_\sigma(b, c))$ for $\sigma \in \{+, -\}$.

To state the exact transition criterion, let $\psi_j(y) := \sqrt{2}\sin\bigl((j + \tfrac{1}{2})\pi y\bigr)$ ($j \ge 0$) be the exterior transverse eigenbasis on $(0, 1)$ with wavenumbers $\kappa_0 := 0$ and $\kappa_j := \sqrt{((j+\tfrac{1}{2})\pi)^2 - k^2} = \pi\sqrt{j(j+1)}$ ($j \ge 1$), and let $\phi_0(y) := h^{-1/2}$, $\phi_n(y) := \sqrt{2/h}\cos\bigl(n\pi(y - b)/h\bigr)$ ($n \ge 1$) be the interior Neumann transverse eigenbasis on $(b, 1)$ with evanescent decay rates
$$\gamma_n(b) := \sqrt{\left(\frac{n\pi}{1 - b}\right)^2 - k^2} > 0 \qquad (n \ge 1). \tag{3}$$
Note that $\gamma_n(b) \ge \gamma_1(b) > \frac{\sqrt{3}}{2}\pi > 2.72$ for every $b \in (0, 1)$ and $n \ge 1$. On the critical bottom-Dirichlet trace space $\mathcal{T} := \bigl\{g = \sum_{j=0}^\infty B_j \psi_j \in L^2(0, 1) : \sum_{j=0}^\infty (j+1)|B_j|^2 < \infty\bigr\} = H^{1/2}_{0,\mathrm{bot}}(0, 1)$ (equivalently $\{g \in H^{1/2}(0,1) : \int_0^1 y^{-1}|g(y)|^2\,dy < \infty\}$), each trace $g$ restricts to $g|_{(b, 1)} = p(g)\phi_0 + \sum_{n=1}^\infty \alpha_n(g)\phi_n \in H^{1/2}(b, 1)$ with mean coefficient $p(g) := \langle g|_{(b, 1)}, \phi_0 \rangle_{L^2(b, 1)}$, and we write $p(u) := p(u(c, \cdot))$ for $u \in \mathcal{D}_\sigma$. For $\sigma \in \{+, -, \infty\}$ and $c > 0$, define the trace-energy functional $\mathcal{F}_\sigma(\cdot; c, b)$ and its normalized scalar infimum $F_\sigma(c; b)$ by
$$\mathcal{F}_\sigma(g; c, b) := \sum_{j=1}^\infty \kappa_j |B_j|^2 + \sum_{n=1}^\infty r_n^{(\sigma)}(c; b)\,|\alpha_n(g)|^2, \qquad F_\sigma(c; b) := \inf_{\substack{g \in \mathcal{T} \\ p(g) = 1}} \mathcal{F}_\sigma(g; c, b), \tag{4}$$
where $r_n^{(+)}(c; b) := \gamma_n \tanh(\gamma_n c)$, $r_n^{(-)}(c; b) := \gamma_n \coth(\gamma_n c)$, and $r_n^{(\infty)}(b) := \gamma_n$. We state our three main theorems in full.

```{=latex}
\begin{theorem}[Analytical disproof of universal $\lceil c \rceil$ at finite $b$]\label{thm:counterexample}
```

For $b = 1/2$ and $c = 1.001$ (so $\lceil c \rceil = 2$), the exact number of trapped modes below $k^2 = \pi^2/4$ is $N_{\mathrm{trap}}(1/2, 1.001) = 1$. Specifically, $N_+(1/2, 1.001) = 1$ and $N_-(1/2, 1.001) = 0$. The non-existence of an $x$-odd subthreshold mode follows without modal truncation from the nonconstant projection slack
$$d(1/2)^2 := \left\|\psi_0|_{(1/2, 1)} - \langle \psi_0|_{(1/2, 1)}, \phi_0 \rangle \phi_0\right\|_{L^2(1/2, 1)}^2 = \frac{1}{2} + \frac{1}{\pi} - \frac{8}{\pi^2} > 0.007, \tag{5}$$
which yields the uniform trace-energy lower bound $F_-(1.001; 1/2) \ge [d(1/2)/(1 + d(1/2))]^2 > 0.005$, whereas the active mean-mode drive satisfies $k \tan(\pi/2000) < 0.003$. By contrast, in the fixed-$c$, $b \to 1^-$ regime of Hawkins and Parnovski [HP04], $d(b)^2 = O\bigl((1-b)^5\bigr)$ and $F_\sigma(c; b) = O\bigl((1-b)^3\bigr) \to 0$, so $N_{\mathrm{trap}}(b, c) = \lceil c \rceil$ holds asymptotically in the thin-gap limit, whereas at finite $b \in (0, 1)$ it holds on $0 < c < 1$, at integers $c = m$, and strictly in the post-transition windows $s_m(b) < s < 1$.

```{=latex}
\end{theorem}
```

<!-- statement
id: thm.counterexample
label: PROVED
certificate: results/c99_certify.txt
-->

```{=latex}
\begin{theorem}[Exact variational count and unique delayed transition $s_m(b)$]\label{thm:transition}
```

Let $b \in (0, 1)$. For $0 < c < 1$, $N_{\mathrm{trap}}(b, c) = 1$; for every integer $m \ge 1$, $N_{\mathrm{trap}}(b, m) = m$. For every integer $m \ge 1$ and fractional excess $s \in (0, 1)$ with $c = m + s$, let $\sigma_{\mathrm{act}}(m) := +$ if $m$ is even and $-$ if $m$ is odd, and let $\sigma_{\mathrm{comp}}(m)$ denote the opposite parity. Then:
1. The complementary parity contributes no extra subthreshold mode ($N_{\sigma_{\mathrm{comp}}(m)}(b, m + s) = \lceil m/2 \rceil$), while the active parity ($m_{\sigma_{\mathrm{act}}(m)} = \lfloor m/2 \rfloor$) adds an $(m+1)$-st mode if and only if $k \tan(k s) > F_{\sigma_{\mathrm{act}}(m)}(m + s; b)$. Hence
$$N_{\mathrm{trap}}(b, m + s) = \begin{cases} m, & k \tan(k s) \le F_{\sigma_{\mathrm{act}}(m)}(m + s; b), \\ m + 1, & k \tan(k s) > F_{\sigma_{\mathrm{act}}(m)}(m + s; b). \end{cases} \tag{6}$$
2. For each $m \ge 1$ and $b \in (0, 1)$, $F_{\sigma_{\mathrm{act}}(m)}(m + s; b)$ is strictly positive and Lipschitz continuous in $s \in [0, 1]$, and there exists a unique transition point $s_m(b) \in (0, 1)$ solving $k \tan(k s) = F_{\sigma_{\mathrm{act}}(m)}(m + s; b)$. Consequently, $N_{\mathrm{trap}}(b, m + s) = m$ for all $0 \le s \le s_m(b)$ and $N_{\mathrm{trap}}(b, m + s) = m + 1$ for all $s_m(b) < s < 1$.

```{=latex}
\end{theorem}
```

<!-- statement
id: thm.transition
label: PROVED
-->

```{=latex}
\begin{theorem}[Alternating exponential convergence to $s_\infty(b)$]\label{thm:asymptotic}
```

For every $b \in (0, 1)$, the limiting functional $F_\infty(b) \in (0, \infty)$ is attained by a unique minimizer $g_\infty \in \mathcal{T}$ with $p(g_\infty) = 1$ and $\sum_{n=1}^\infty \gamma_n |\alpha_n(g_\infty)|^2 > 0$. Setting $s_\infty(b) := \frac{1}{k}\arctan(F_\infty(b)/k) \in (0, 1)$, the transition points $s_m(b)$ satisfy:
1. Strict parity alternation: $s_m(b) > s_\infty(b)$ for every odd $m \ge 1$, and $s_m(b) < s_\infty(b)$ for every even $m \ge 2$.
2. Exponential convergence upper bounds:
$$\begin{aligned}
0 < s_m(b) - s_\infty(b) &\le \frac{2 F_\infty(b)}{k^2\bigl(1 - e^{-2\gamma_1(b)}\bigr)} e^{-2\gamma_1(b) m} && (\text{odd } m \ge 1), \\
0 < s_\infty(b) - s_m(b) &\le \frac{2 F_\infty(b)}{k^2} e^{-2\gamma_1(b) m} && (\text{even } m \ge 2).
\end{aligned} \tag{7}$$

```{=latex}
\end{theorem}
```

<!-- statement
id: thm.asymptotic
label: PROVED
-->

Figure \ref{fig:transitions} visualizes the exact counterexample crossing at $b = 1/2$ and the resulting delayed staircases $N_{\mathrm{trap}}(b, c)$ compared against the thin-gap ceiling $\lceil c \rceil$.

![Counterexample crossing at $b = 1/2$ and delayed transition staircases. Panel (a) plots the active mean-mode drive $k\tan(ks)$ (solid blue) against the $80 \times 60$ modal approximation of $F_-(1+s; 1/2)$ (dashed red, crossing at $s_1 \approx 0.01486$) and the non-truncated lower bound $[d/(1+d)]^2 \approx 0.00654$ (dot-dashed green); at $s = 0.001$ ($c = 1.001$, dotted vertical line), $k\tan(\pi/2000) \approx 0.00247$ remains strictly below both bounds, leaving $N_{\mathrm{trap}}(1/2, 1.001) = 1$. Panel (b) compares the approximate $80 \times 60$ modal staircases $N_{\mathrm{trap}}(0.2, c)$ (solid blue, $s_\infty \approx 0.0742$) and $N_{\mathrm{trap}}(0.5, c)$ (dashed red, $s_\infty \approx 0.0149$) against the thin-gap limit $\lceil c \rceil$ (dotted black), overlaid with seven grid-aligned 2D finite-difference verification points at $b = 0.2$ ($c \in \{0.50, 1.05, 1.15, 2.05, 2.15, 3.05, 3.15\}$, open circles).\label{fig:transitions}](figures/fig1_counterexample_and_transitions.pdf){width=98%}

<!-- audio-description
Two-panel figure. Panel (a) plots trace-energy slope on the vertical axis from 0 to 0.06 against s = c - 1 from 0 to 0.024, showing the rising solid blue curve k*tan(ks) intersecting the nearly flat dashed red curve F_-(1+s; 1/2) near 0.0367 at the black dot s_1(1/2) approx 0.01486, with the dot-dashed green horizontal line [d/(1+d)]^2 approx 0.00654 well above the blue dot at s = 0.001; translucent blue and coral regions indicate N_trap = 1 and N_trap = 2. Panel (b) shows integer mode counts 1 to 4 against c from 0 to 3.25, with the solid blue staircase for b = 0.2 and dashed red staircase for b = 0.5 stepping up strictly to the right of the dotted black ceiling steps at c = 1, 2, 3, and open blue circles matching the b = 0.2 plateaus.
-->

To prove Theorems \ref{thm:counterexample}--\ref{thm:asymptotic} rigorously, we next decompose the quarter-domain operator into its $x$-even and $x$-odd sectors and eliminate all higher transverse modes by Schur complementation.

# Spectral decomposition and trace-energy reduction {#sec.decomposition}

## Symmetry decomposition and shifted quadratic form {#sec.symmetry}

On the quarter-domain $\Omega_+(b, c)$ defined in (2), the $x$-even ($+$) and $x$-odd ($-$) sub-operators $H_\pm(b, c)$ correspond to the closed nonnegative quadratic forms
$$Q_\sigma[u] := \int_{\Omega_+(b, c)} |\nabla u|^2\,dx\,dy, \qquad u \in \mathcal{D}_\sigma, \tag{8}$$
where $\mathcal{D}_+ := \{u \in H^1(\Omega_+(b, c)) : u|_{y=0, x>c} = 0\}$ and $\mathcal{D}_- := \{u \in \mathcal{D}_+ : u|_{x=0, b<y<1} = 0\}$. By separation of variables on $(c+1, \infty) \times (0, 1)$ and Weyl's theorem [ELV94; KPV00; RS78], $\sigma_{\mathrm{ess}}(H_\sigma(b, c)) = [k^2, \infty)$ for both $\sigma \in \{+, -\}$. Define the shifted quadratic form
$$\mathcal{E}_\sigma[u] := \int_{\Omega_+(b, c)} \bigl(|\nabla u|^2 - k^2|u|^2\bigr)\,dx\,dy, \qquad u \in \mathcal{D}_\sigma. \tag{9}$$
By the spectral theorem and Glazman's variational principle, $N_\sigma(b, c)$ equals the supremum of $\dim V$ over all finite-dimensional subspaces $V \subset \mathcal{D}_\sigma$ satisfying $\mathcal{E}_\sigma[u] < 0$ for every $u \in V \setminus \{0\}$.

## Transverse modal bases and exact Schur reduction {#sec.schur}

For any $u \in \mathcal{D}_\sigma$, its trace $g(y) := u(c, y)$ on $\{c\} \times (0, 1)$ (taken from the exterior side $\Omega_{\mathrm{ext}}(c)$) satisfies $g \in \mathcal{T} = H^{1/2}_{0,\mathrm{bot}}(0, 1)$ because $\{\psi_j\}_{j \ge 0}$ is an orthonormal basis of $L^2(0, 1)$ and an orthogonal basis of $\{v \in H^1(0, 1) : v(0) = 0\}$ with $\int_0^1 |v'|^2\,dy = \sum_{j=0}^\infty ((j+\tfrac{1}{2})\pi)^2 |B_j|^2$. By trace continuity across $\Gamma_c = \{c\} \times (b, 1)$, the interior restriction satisfies $u(c^-, \cdot) = g|_{(b, 1)} = p\,\phi_0 + \sum_{n=1}^\infty \alpha_n \phi_n$ in $H^{1/2}(b, 1)$, where $p = p(g) = \sum_{j=0}^\infty P_{j,0} B_j$ and $\alpha_n = \sum_{j=0}^\infty P_{j,n} B_j$ with overlap integrals $P_{j,n} := \int_b^1 \psi_j(y)\phi_n(y)\,dy$.

Expanding $u(x, y) = \sum_{j=0}^\infty u_j(x)\psi_j(y)$ on $\Omega_{\mathrm{ext}}(c)$ and $u(x, y) = \sum_{n=0}^\infty a_n(x)\phi_n(y)$ on $\Omega_{\mathrm{in}}(b, c)$ yields the exact orthogonal decomposition
$$\mathcal{E}_\sigma[u] = \int_0^c \bigl(|a_0'(x)|^2 - k^2|a_0(x)|^2\bigr)\,dx + \sum_{n=1}^\infty \int_0^c \bigl(|a_n'(x)|^2 + \gamma_n^2|a_n(x)|^2\bigr)\,dx + \int_c^\infty |u_0'(x)|^2\,dx + \sum_{j=1}^\infty \int_c^\infty \bigl(|u_j'(x)|^2 + \kappa_j^2|u_j(x)|^2\bigr)\,dx. \tag{10}$$
For each higher exterior mode ($j \ge 1$), minimizing $\int_c^\infty (|u_j'|^2 + \kappa_j^2 |u_j|^2)\,dx$ over $u_j \in H^1(c, \infty)$ with $u_j(c) = B_j$ gives the exact minimum $\kappa_j |B_j|^2$, attained uniquely by $u_j(x) = B_j e^{-\kappa_j(x - c)}$. For each higher interior mode ($n \ge 1$), minimizing $\int_0^c (|a_n'|^2 + \gamma_n^2 |a_n|^2)\,dx$ with $a_n(c) = \alpha_n$ and boundary condition $\sigma$ at $x = 0$ gives $r_n^{(\sigma)}(c; b)|\alpha_n|^2$, attained uniquely by $\alpha_n \cosh(\gamma_n x)/\cosh(\gamma_n c)$ ($\sigma = +$) and $\alpha_n \sinh(\gamma_n x)/\sinh(\gamma_n c)$ ($\sigma = -$).

Now fix $m \in \mathbb{Z}_{\ge 0}$, $s \in (0, 1)$, and $c = m + s$. Let $J_\sigma[a_0] := \int_0^c (|a_0'|^2 - k^2 |a_0|^2)\,dx$ on $H^1_\sigma(0, c)$, where $H^1_+(0, c) := H^1(0, c)$ and $H^1_-(0, c) := \{f \in H^1(0, c) : f(0) = 0\}$. Let $H^1_{\sigma, D}(0, c) := \{f \in H^1_\sigma(0, c) : f(c) = 0\}$ denote the zero-trace subspace. On $H^1_{+, D}(0, c)$, the eigenvalues of $-d^2/dx^2$ are $\bigl((j - \tfrac{1}{2})\pi/c\bigr)^2$ ($j \ge 1$), which lie strictly below $k^2 = (\pi/2)^2$ if and only if $2j - 1 < c$, giving $m_+ := \lfloor (m+1)/2 \rfloor$ negative eigenfunctions $\psi_{\mathrm{int}, j}^+$. On $H^1_{-, D}(0, c)$, the eigenvalues are $(j\pi/c)^2$ ($j \ge 1$), lying strictly below $k^2$ if and only if $2j < c$, giving $m_- := \lfloor m/2 \rfloor$ negative eigenfunctions $\psi_{\mathrm{int}, j}^-$. In both parities $m_+ + m_- = m$, and because $c = m + s \notin \mathbb{Z}$, $k^2$ is never a Dirichlet eigenvalue at $x = c$ in either parity.

Let $\Phi_+(x) := \cos(kx)/\cos(kc)$ and $\Phi_-(x) := \sin(kx)/\sin(kc)$ solve $-\Phi_\sigma'' = k^2 \Phi_\sigma$ on $(0, c)$ with boundary condition $\sigma$ at $x = 0$ and $\Phi_\sigma(c) = 1$. Writing $a_0 = \tilde{a}_0 + p\,\Phi_\sigma$ with $\tilde{a}_0 \in H^1_{\sigma, D}(0, c)$, integration by parts gives $\int_0^c (\tilde{a}_0' \overline{\Phi_\sigma'} - k^2 \tilde{a}_0 \overline{\Phi_\sigma})\,dx = 0$, so
$$J_\sigma[a_0] = J_\sigma[\tilde{a}_0] + \Phi_\sigma'(c)\,|p|^2. \tag{11}$$
Evaluating $\Phi_+'(c) = -k\tan(kc)$ and $\Phi_-'(c) = k\cot(kc)$ at $kc = m\pi/2 + ks$ yields the exact parity split:

- When $m$ is even, $\sigma_{\mathrm{act}}(m) = +$ has $\Phi_+'(c) = -k\tan(ks) < 0$ and $\sigma_{\mathrm{comp}}(m) = -$ has $\Phi_-'(c) = +k\cot(ks) > 0$.
- When $m$ is odd, $\sigma_{\mathrm{act}}(m) = -$ has $\Phi_-'(c) = -k\tan(ks) < 0$ and $\sigma_{\mathrm{comp}}(m) = +$ has $\Phi_+'(c) = +k\cot(ks) > 0$.

Thus in every interval $(m, m+1)$, the active parity has $n = 0$ boundary cost $-k\tan(ks)|p|^2$ while the complementary parity has $+k\cot(ks)|p|^2$.

```{=latex}
\begin{proposition}[Variational count equivalence]\label{prop:equivalence}
```

For every $b \in (0, 1)$, $m \in \mathbb{Z}_{\ge 0}$, and $s \in (0, 1)$ with $c = m + s$:
1. The complementary parity satisfies $N_{\sigma_{\mathrm{comp}}(m)}(b, m + s) = m_{\sigma_{\mathrm{comp}}(m)} = \lceil m/2 \rceil$.
2. The active parity ($m_{\sigma_{\mathrm{act}}(m)} = \lfloor m/2 \rfloor$) satisfies $N_{\sigma_{\mathrm{act}}(m)}(b, m + s) = m_{\sigma_{\mathrm{act}}(m)} + 1$ if $k\tan(ks) > F_{\sigma_{\mathrm{act}}(m)}(m + s; b)$, and $N_{\sigma_{\mathrm{act}}(m)}(b, m + s) = m_{\sigma_{\mathrm{act}}(m)}$ if $k\tan(ks) \le F_{\sigma_{\mathrm{act}}(m)}(m + s; b)$.
3. For $0 < c < 1$ ($m = 0$), $N_{\mathrm{trap}}(b, c) = 1$; for every integer $m \ge 1$, $N_{\mathrm{trap}}(b, m) = m$.

```{=latex}
\end{proposition}
```

<!-- statement
id: prop.equivalence
label: PROVED
-->

*Proof of Proposition \ref{prop:equivalence}.* Let $V_0^\sigma \subset \mathcal{D}_\sigma$ be the $m_\sigma$-dimensional subspace spanned by $\psi_{\mathrm{int}, j}^\sigma(x)\phi_0(y)$ ($1 \le j \le m_\sigma$) extended by zero to $\Omega_{\mathrm{ext}}(c)$. Each nonzero $v \in V_0^\sigma$ satisfies $\mathcal{E}_\sigma[v] < 0$, so $N_\sigma(b, c) \ge m_\sigma$. Define the closed codimension-$m_\sigma$ subspace
$$W_{\mathrm{comp}}^\sigma := \left\{u \in \mathcal{D}_\sigma : \bigl\langle a_0 - p(u)\Phi_\sigma,\, \psi_{\mathrm{int}, j}^\sigma \bigr\rangle_{L^2(0, c)} = 0 \quad \forall\, 1 \le j \le m_\sigma\right\}. \tag{12}$$
For every $u \in W_{\mathrm{comp}}^\sigma$, the spectral theorem on $H^1_{\sigma, D}(0, c)$ gives $J_\sigma[\tilde{a}_0] \ge 0$. Combining (10), (11), and the definition (4) of $F_\sigma$ yields, for every $u \in W_{\mathrm{comp}}^\sigma$,
$$\mathcal{E}_\sigma[u] \ge J_\sigma[\tilde{a}_0] + \int_c^\infty |u_0'(x)|^2\,dx + \bigl(F_\sigma(c; b) + \Phi_\sigma'(c)\bigr)|p(u)|^2. \tag{13}$$
In the complementary parity, $\Phi_{\sigma_{\mathrm{comp}}}'(c) = k\cot(ks) > 0$ and $F_{\sigma_{\mathrm{comp}}}(c; b) \ge 0$, so $\mathcal{E}_{\sigma_{\mathrm{comp}}}[u] \ge 0$ on $W_{\mathrm{comp}}^{\sigma_{\mathrm{comp}}}$. Since $\mathrm{codim}(W_{\mathrm{comp}}^{\sigma_{\mathrm{comp}}}) = m_{\sigma_{\mathrm{comp}}}$, any subspace of dimension $m_{\sigma_{\mathrm{comp}}} + 1$ intersects $W_{\mathrm{comp}}^{\sigma_{\mathrm{comp}}}$ nontrivially, giving $N_{\sigma_{\mathrm{comp}}}(b, c) = m_{\sigma_{\mathrm{comp}}}$.

In the active parity $\sigma = \sigma_{\mathrm{act}}(m)$, $\Phi_\sigma'(c) = -k\tan(ks)$. If $k\tan(ks) \le F_\sigma(c; b)$, then (13) gives $\mathcal{E}_\sigma[u] \ge 0$ on $W_{\mathrm{comp}}^\sigma$, so $N_\sigma(b, c) = m_\sigma$. Suppose instead that $k\tan(ks) > F_\sigma(c; b)$, and write $\varepsilon := k\tan(ks) - F_\sigma(c; b) > 0$. On the subspace $W_{\mathrm{comp}}^\sigma \cap \{u \in \mathcal{D}_\sigma : p(u) = 0\}$ of codimension at most $m_\sigma + 1$, (13) immediately gives $\mathcal{E}_\sigma[u] \ge 0$, proving $N_\sigma(b, c) \le m_\sigma + 1$. For the matching lower bound, choose $g = \sum_{j=0}^\infty B_j \psi_j \in \mathcal{T}$ with $p(g) = 1$ and $\mathcal{F}_\sigma(g; c, b) < F_\sigma(c; b) + \varepsilon/2$. Define $w_R \in \mathcal{D}_\sigma$ by
$$w_R(x, y) := \begin{cases} \Phi_\sigma(x)\phi_0(y) + \sum_{n=1}^\infty \alpha_n(g)\,\theta_{n,\sigma}(x)\,\phi_n(y), & (x, y) \in \Omega_{\mathrm{in}}(b, c), \\ B_0\,\chi_R(x - c)\,\psi_0(y) + \sum_{j=1}^\infty B_j e^{-\kappa_j(x - c)}\psi_j(y), & (x, y) \in \Omega_{\mathrm{ext}}(c), \end{cases} \tag{14}$$
where $\theta_{n,+}(x) = \cosh(\gamma_n x)/\cosh(\gamma_n c)$, $\theta_{n,-}(x) = \sinh(\gamma_n x)/\sinh(\gamma_n c)$, and $\chi_R(t) := \max(0, 1 - t/R)$ ($R > 0$). Because $g|_{(b, 1)} \in H^{1/2}(b, 1)$ and $g \in H^{1/2}_{0,\mathrm{bot}}(0, 1)$, both series converge in $H^1$ on their respective domains and agree on $\Gamma_c$, so $w_R \in \mathcal{D}_\sigma$ with $\mathcal{E}_\sigma[w_R] = \mathcal{F}_\sigma(g; c, b) - k\tan(ks) + |B_0|^2/R$. Choosing $R > 2|B_0|^2/\varepsilon$ yields $\mathcal{E}_\sigma[w_R] < 0$. Moreover, every $v \in V_0^\sigma$ has zero exterior part, only the $n = 0$ interior mode, and $p(v) = 0$, so by $\mathcal{E}$-orthogonality of $\Phi_\sigma$ and $H^1_{\sigma, D}(0, c)$, $\mathcal{E}_\sigma[v, w_R] = 0$. Therefore $\mathcal{E}_\sigma[v + \beta w_R] = \mathcal{E}_\sigma[v] + |\beta|^2\mathcal{E}_\sigma[w_R] < 0$ for every nonzero $(v, \beta) \in V_0^\sigma \times \mathbb{C}$, proving $N_\sigma(b, c) \ge m_\sigma + 1$.

Finally, for $0 < c < 1$ ($m = 0$), the $m=0$ active parity is $+$, and testing $u_R(x, y) := \psi_0(y)$ on $\Omega_{\mathrm{in}}$ and $\psi_0(y)\chi_R(x - c)$ on $\Omega_{\mathrm{ext}}$ yields $\mathcal{E}_+[u_R] = -c k \sin(\pi b) + 1/R < 0$ for large $R$, so $N_+(b, c) = 1$ and $N_{\mathrm{trap}}(b, c) = 1$. At positive integer $c = m \ge 1$, Neumann bracketing along $|x| = m$ [KPV00, Sec. 3] gives $N_{\mathrm{trap}}(b, m) \le m$. For the lower bound, the first $m$ longitudinal Dirichlet modes on $(-m, m)$ times $\phi_0(y)$ (extended by zero to $|x| > m$) span an $m$-dimensional subspace $V_{\mathrm{int}, m} \subset D(Q_{\Omega^+})$ on which $Q_{\Omega^+}[v] - k^2\|v\|^2 \le 0$. If $N_{\mathrm{trap}}(b, m) < m$, the kernel of $\mathbf{1}_{[0, k^2)}(H(b, m))$ contains a nonzero $v \in V_{\mathrm{int}, m}$ whose spectral measure for $H(b, m)$ is supported on $[k^2, \infty)$ with zero shifted first moment, forcing $H(b, m) v = k^2 v$ with $v \equiv 0$ on $\{|x| > m\}$, contradicting interior unique continuation on the connected domain $\Omega^+(b, m)$. Thus $N_{\mathrm{trap}}(b, m) = m$. $\square$

# Analytical counterexample and unique delayed transitions {#sec.transitions}

## Proof of Theorem 1: explicit counterexample at b = 1/2, c = 1.001 {#sec.counterexample}

*Proof of Theorem \ref{thm:counterexample}.* Let $b \in (0, 1)$, $c > 0$, and $g = B_0 \psi_0 + z \in \mathcal{T}$ with $z = \sum_{j=1}^\infty B_j \psi_j \perp \psi_0$ in $L^2(0, 1)$, and write $g|_{(b, 1)} = p\,\phi_0 + w$ with $w = \sum_{n=1}^\infty \alpha_n \phi_n \perp \phi_0$ in $L^2(b, 1)$. Define the nonconstant projection norm of $\psi_0$ on $(b, 1)$ by
$$d(b) := \left\|\psi_0|_{(b, 1)} - \langle \psi_0|_{(b, 1)}, \phi_0 \rangle \phi_0\right\|_{L^2(b, 1)}. \tag{15}$$
By direct integration of $\psi_0(y)^2 = 1 - \cos(\pi y)$ and $\psi_0(y) = \sqrt{2}\sin(\pi y/2)$ on $(b, 1)$,
$$d(b)^2 = (1 - b) + \frac{\sin(\pi b)}{\pi} - \frac{8\cos^2(\pi b / 2)}{\pi^2(1 - b)} > 0. \tag{16}$$
Let $P_\perp$ denote the orthogonal projection onto $\{\phi_0\}^\perp$ in $L^2(b, 1)$. Because $P_\perp(g|_{(b, 1)}) = w$, we have $B_0 P_\perp(\psi_0|_{(b, 1)}) = w - P_\perp(z|_{(b, 1)})$, and since $\|P_\perp\|_{L^2(b,1)\to L^2(b,1)} = 1$ and $\|z|_{(b,1)}\|_{L^2(b,1)} \le \|z\|_{L^2(0,1)}$, the triangle inequality yields
$$d(b)\,|B_0| \le \|w\|_{L^2(b, 1)} + \|z\|_{L^2(0, 1)}. \tag{17}$$
Similarly, projecting onto $\phi_0$ and using $\|\psi_0|_{(b,1)}\|_{L^2(b,1)} \le \|\psi_0\|_{L^2(0,1)} = 1$ gives $|p| \le |B_0| + \|z\|_{L^2(0, 1)}$. Combining these two inequalities yields
$$\begin{aligned}
d(b)\,|p| &\le d(b)|B_0| + d(b)\|z\|_{L^2(0, 1)} \\
&\le \|w\|_{L^2(b, 1)} + (1 + d(b))\|z\|_{L^2(0, 1)} \\
&\le (1 + d(b))\bigl(\|w\|_{L^2(b, 1)} + \|z\|_{L^2(0, 1)}\bigr).
\end{aligned} \tag{18}$$
Squaring (18) and applying $(u + v)^2 \le 2(u^2 + v^2)$ produces the universal projection bound
$$2\bigl(\|z\|_{L^2(0, 1)}^2 + \|w\|_{L^2(b, 1)}^2\bigr) \ge \left(\frac{d(b)}{1 + d(b)}\right)^2 |p|^2. \tag{19}$$
Because $\kappa_j \ge \kappa_1 = \pi\sqrt{2} > 2$ for all $j \ge 1$ and $r_n^{(\sigma)}(c; b) \ge \gamma_1(b)\tanh(\gamma_1(b)c)$ (with $\gamma_1(b)\coth(\gamma_1(b)c) > \gamma_1(b) > 2.72 > 2$ for odd $m$, and $\gamma_1(b)\tanh(\gamma_1(b)c) > 2.72\tanh(2.72) > 2.69 > 2$ for all $c \ge 1$), every $b \in (0, 1)$ and $c \ge 1$ satisfies
$$F_\sigma(c; b) \ge \left(\frac{d(b)}{1 + d(b)}\right)^2 > 0. \tag{20}$$

Specializing to $b = 1/2$ and $c = 1.001$ ($m = 1$, $s = 0.001$, $\sigma_{\mathrm{act}}(1) = -$), formula (16) gives $d(1/2)^2 = \frac{1}{2} + \frac{1}{\pi} - \frac{8}{\pi^2} \approx 0.0077404 > 0.007$, so $d(1/2) > 0.083$ and $[d(1/2)/(1 + d(1/2))]^2 > (83/1083)^2 > 0.005$ (explicitly $\approx 0.006539$). Meanwhile, for $k = \pi/2$ and $s = 0.001$, $0 < k s = \pi/2000 < 0.0016$ and $\tan(x) \le x/(1 - x^2)$ on $[0, 1/2]$, giving $k\tan(\pi/2000) \approx 0.0024674 < 0.003 < 0.005 \le F_-(1.001; 1/2)$. By Proposition \ref{prop:equivalence}, $N_-(1/2, 1.001) = 0$ and $N_+(1/2, 1.001) = 1$, so $N_{\mathrm{trap}}(1/2, 1.001) = 1 < \lceil 1.001 \rceil = 2$. In contrast, putting $\delta = 1 - b \to 0^+$, expanding (16) gives $(1-b) + \frac{\sin(\pi b)}{\pi} = 2\delta - \frac{\pi^2}{6}\delta^3 + \frac{\pi^4}{120}\delta^5 + O(\delta^7)$ and $\frac{8\cos^2(\pi b/2)}{\pi^2\delta} = 2\delta - \frac{\pi^2}{6}\delta^3 + \frac{\pi^4}{180}\delta^5 + O(\delta^7)$, so $d(b)^2 = \frac{\pi^4}{360}\delta^5 + O(\delta^7)$. Meanwhile, testing $g = \psi_0 / P_{0,0}$ (which has $B_j = 0$ for all $j \ge 1$) and writing $t = 1 - y$ gives $\psi_0'(1-t) = \sqrt{2}k\sin(kt)$, $P_{0,0}^2 \sim 2\delta$, $\int_b^1 |\psi_0'|^2\,dy \sim \frac{2}{3}k^4\delta^3$, and hence $\int_b^1 |g'|^2\,dy \sim \frac{1}{3}k^4\delta^2$. Using $r_n^{(\sigma)}(c; b) \le \coth(\gamma_1 c)(n\pi/\delta) \le \coth(\gamma_1 c)(\delta/\pi)(n\pi/\delta)^2$ together with the cosine derivative identity $\sum_{n=1}^\infty (n\pi/\delta)^2 |\alpha_n(g)|^2 = \int_b^1 |g'|^2\,dy$ yields $F_\sigma(c; b) \le \mathcal{F}_\sigma(g; c, b) \le \frac{\delta}{\pi}\coth(\gamma_1 c)\int_b^1 |g'|^2\,dy = O(\delta^3) \to 0$ at fixed $c > 0$. Hence $N_{\mathrm{trap}}(b, c) = \lceil c \rceil$ holds in the thin-gap limit of Hawkins and Parnovski [HP04], as well as on every post-transition interval $s_m(b) < s < 1$, on $(0, 1)$, and at integers at finite $b \in (0, 1)$. This proves Theorem \ref{thm:counterexample}. $\square$

## Monotonicity, continuity, and uniqueness of the transition {#sec.uniqueness}

*Proof of Theorem \ref{thm:transition}.* Fix $b \in (0, 1)$ and $m \ge 1$, and write $F_m(s) := F_{\sigma_{\mathrm{act}}(m)}(m + s; b)$ for $s \in [0, 1]$. By (20), $F_m(s) \ge [d(b)/(1+d(b))]^2 > 0$ uniformly on $[0, 1]$. Testing $\mathcal{F}_{\sigma_{\mathrm{act}}(m)}(\cdot; m+s, b)$ at $g_0 := \psi_0 / P_{0,0} \in \mathcal{T}$ (which has $p(g_0) = 1$, $B_j = 0$ for $j \ge 1$, and $\sum_{n=1}^\infty (n\pi/h)^2 |\alpha_n(g_0)|^2 = \|\psi_0'\|_{L^2(b, 1)}^2 / P_{0,0}^2 < \infty$) shows $F_m(s) \le F_{\mathrm{upper}}(b) < \infty$ uniformly on $[0, 1]$.

To establish Lipschitz continuity of $F_m(s)$ on $[0, 1]$, observe that for any $c_1, c_2 \ge 1$ and $n \ge 1$, $\gamma_n(b) \ge \gamma_1(b) > 2.72$, and the ratio $r_n^{(\sigma)}(c_1; b)/r_n^{(\sigma)}(c_2; b)$ equals $\tanh(\gamma_n c_1)/\tanh(\gamma_n c_2)$ ($\sigma = +$) or $\coth(\gamma_n c_1)/\coth(\gamma_n c_2)$ ($\sigma = -$). Writing $\rho(c_1, c_2) := \max(\coth(\gamma_1 c_1)\tanh(\gamma_1 c_2),\, \coth(\gamma_1 c_2)\tanh(\gamma_1 c_1)) = 1 + O(|c_1 - c_2|)$ uniformly in $n \ge 1$ on $c_1, c_2 \ge 1$, every $g \in \mathcal{T}$ with $p(g) = 1$ satisfies
$$\rho(c_1, c_2)^{-1} \mathcal{F}_\sigma(g; c_2, b) \le \mathcal{F}_\sigma(g; c_1, b) \le \rho(c_1, c_2)\, \mathcal{F}_\sigma(g; c_2, b). \tag{21}$$
Taking infima over $p(g) = 1$ yields $|F_m(s_1) - F_m(s_2)| \le C_b |s_1 - s_2|$ on $[0, 1]$, so $F_m$ is Lipschitz continuous.

Uniqueness of the solution $s_m(b) \in (0, 1)$ to $k\tan(ks) = F_m(s)$ splits by parity:

- **Odd $m \ge 1$ ($\sigma_{\mathrm{act}}(m) = -$):** Each $r_n^{(-)}(m + s; b) = \gamma_n \coth(\gamma_n(m+s))$ is strictly decreasing in $s$, so $F_m(s)$ is an infimum of decreasing functions and hence nonincreasing on $[0, 1]$. Meanwhile $k\tan(ks)$ is strictly increasing and continuous on $[0, 1)$ with $k\tan(0) = 0 < F_m(0)$ and $\lim_{s \to 1^-} k\tan(ks) = +\infty$, while $F_m(s) \le F_{\mathrm{upper}}(b) < \infty$. Thus $k\tan(ks) - F_m(s)$ is strictly increasing and continuous on $[0, 1)$, changing sign uniquely at some $s_m(b) \in (0, 1)$.
- **Even $m \ge 2$ ($\sigma_{\mathrm{act}}(m) = +$):** Dividing both sides of $k\tan(ks) = F_m(s)$ by $m + s > 0$, observe first that $s \mapsto \frac{k\tan(ks)}{m + s} = \frac{\tan(ks)}{ks} \cdot \frac{k^2 s}{m + s}$ is a product of two positive strictly increasing functions on $(0, 1)$ (since $\frac{\tan x}{x}$ increases strictly on $(0, \pi/2)$ and $\frac{s_1}{m+s_1} < \frac{s_2}{m+s_2}$ for $0 \le s_1 < s_2 < 1$), and equals $0$ at $s = 0$ with limit $+\infty$ as $s \to 1^-$. Second, for every $n \ge 1$, the derivative of $\frac{\tanh(\gamma_n c)}{c}$ is $\frac{2\gamma_n c - \sinh(2\gamma_n c)}{2 c^2 \cosh^2(\gamma_n c)} < 0$, so $c \mapsto \frac{r_n^{(+)}(c; b)}{c}$ is strictly decreasing on $(0, \infty)$. Consequently $s \mapsto \frac{F_m(s)}{m+s} = \inf_{p(g)=1} \frac{\mathcal{F}_+(g; m+s, b)}{m+s}$ is nonincreasing on $[0, 1]$. Therefore $\frac{k\tan(ks)}{m+s} - \frac{F_m(s)}{m+s}$ is strictly increasing and continuous on $[0, 1)$, changing sign uniquely at $s_m(b) \in (0, 1)$.

Combining uniqueness of $s_m(b)$ with Proposition \ref{prop:equivalence} proves all statements of Theorem \ref{thm:transition}. $\square$

# Alternating exponential convergence to the half-infinite limit {#sec.asymptotic}

## Non-degeneracy of the limiting minimizer {#sec.nondegen}

Equip $\mathcal{T} = H^{1/2}_{0,\mathrm{bot}}(0, 1)$ with the Hilbert inner product induced by $\mathcal{F}_\infty$:
$$\langle g, \eta \rangle_{\mathcal{F}_\infty} := \sum_{j=1}^\infty \kappa_j B_j(g)\overline{B_j(\eta)} + \sum_{n=1}^\infty \gamma_n \alpha_n(g)\overline{\alpha_n(\eta)}. \tag{22}$$
By (20), $\|g\|_{\mathcal{F}_\infty}^2 = \mathcal{F}_\infty(g; b) \ge c_b |p(g)|^2$ ($c_b > 0$), and adding $c_b |p(g)|^2$ recovers an equivalent norm to $\mathcal{T}$ (since $\kappa_j \asymp j$ and $p(g)$ controls $B_0$ via $|B_0| \le |P_{0,0}|^{-1}(|p(g)| + \|z\|)$). Thus $\langle \cdot, \cdot \rangle_{\mathcal{F}_\infty}$ is a complete Hilbert inner product on $\mathcal{T}$ on which the hyperplane $\{g \in \mathcal{T} : p(g) = 1\}$ is closed and convex. By strict convexity and coercivity, $F_\infty(b)$ is attained by a unique minimizer $g_\infty \in \mathcal{T}$ with $p(g_\infty) = 1$, and likewise $F_\sigma(c; b)$ is attained by a unique minimizer $g_{\sigma, c} \in \mathcal{T}$ for every $\sigma \in \{+, -\}$ and $c > 0$.

```{=latex}
\begin{lemma}[Strict higher-mode activity]\label{lem:nondegen}
```

For every $b \in (0, 1)$, $c > 0$, and $\sigma \in \{+, -, \infty\}$, the unique minimizer $g_*$ of $\mathcal{F}_\sigma(\cdot; c, b)$ on $\{g \in \mathcal{T} : p(g) = 1\}$ satisfies $\sum_{n=1}^\infty \gamma_n |\alpha_n(g_*)|^2 > 0$.

```{=latex}
\end{lemma}
```

<!-- statement
id: lem.nondegen
label: PROVED
-->

*Proof of Lemma \ref{lem:nondegen}.* Suppose for contradiction that $\alpha_n(g_*) = 0$ for all $n \ge 1$. For every $\eta = \sum_{j=0}^\infty \hat{\eta}_j \psi_j \in \mathcal{T}$ with $p(\eta) = \sum_{j=0}^\infty P_{j,0} \hat{\eta}_j = 0$, the Euler-Lagrange equation for $g_*$ gives $\sum_{j=1}^\infty \kappa_j B_j(g_*)\overline{\hat{\eta}_j} = 0$. Hence the antilinear functional $\eta \mapsto \sum_{j=1}^\infty \kappa_j B_j(g_*)\overline{\hat{\eta}_j}$ is a scalar multiple $\lambda \overline{p(\eta)} = \lambda \sum_{j=0}^\infty P_{j,0}\overline{\hat{\eta}_j}$ on $\mathcal{T}$. Testing at $\eta = \psi_0$ gives $0 = \lambda P_{0,0}$. Since $P_{0,0} = \frac{2\sqrt{2}}{\pi\sqrt{1-b}}\cos(\pi b / 2) > 0$ for all $b \in (0, 1)$, we obtain $\lambda = 0$, so $B_j(g_*) = 0$ for all $j \ge 1$. Thus $g_* = B_0 \psi_0$ with $B_0 \neq 0$, which yields $\sum_{n=1}^\infty |\alpha_n(g_*)|^2 = |B_0|^2 d(b)^2 > 0$ by (16), a contradiction. $\square$

## Proof of Theorem 3: exponential envelope and alternation {#sec.exp_proof}

*Proof of Theorem \ref{thm:asymptotic}.* Set $\gamma_1 := \gamma_1(b) > 2.72$ and let $m \ge 1$ with $c = m + s_m(b) > m$. Since $\gamma_n \ge \gamma_1$ for every $n \ge 1$, the hyperbolic weights satisfy
$$\tanh(\gamma_1 c) \le \tanh(\gamma_n c) < 1 < \coth(\gamma_n c) \le \coth(\gamma_1 c). \tag{23}$$

1. **Even $m \ge 2$ ($\sigma_{\mathrm{act}}(m) = +$):** Testing $\mathcal{F}_+(\cdot; c, b)$ at the limiting minimizer $g_\infty$ and applying Lemma \ref{lem:nondegen} (which ensures $\sum_{n=1}^\infty \gamma_n(1 - \tanh(\gamma_n c))|\alpha_n(g_\infty)|^2 > 0$) gives
$$F_+(c; b) \le \mathcal{F}_+(g_\infty; c, b) < \mathcal{F}_\infty(g_\infty; b) = F_\infty(b). \tag{24}$$
In the opposite direction, for every $g \in \mathcal{T}$ with $p(g) = 1$, (23) gives $\mathcal{F}_+(g; c, b) \ge \tanh(\gamma_1 c)\,\mathcal{F}_\infty(g; b) \ge \tanh(\gamma_1 c) F_\infty(b)$. Taking the infimum over $g$ yields $\tanh(\gamma_1 c) F_\infty(b) \le F_+(c; b) < F_\infty(b)$. Using $1 - \tanh(x) = \frac{2 e^{-2x}}{1 + e^{-2x}} < 2 e^{-2x}$ and $c > m$, we obtain
$$0 < F_\infty(b) - F_+(c; b) < 2 F_\infty(b)\, e^{-2\gamma_1 m}. \tag{25}$$

2. **Odd $m \ge 1$ ($\sigma_{\mathrm{act}}(m) = -$):** Testing $\mathcal{F}_\infty$ at the active minimizer $g_{-, c}$ and applying Lemma \ref{lem:nondegen} gives $F_\infty(b) \le \mathcal{F}_\infty(g_{-, c}; b) < \mathcal{F}_-(g_{-, c}; c, b) = F_-(c; b)$, while testing $\mathcal{F}_-(\cdot; c, b)$ at $g_\infty$ gives $F_-(c; b) \le \coth(\gamma_1 c) F_\infty(b)$. Using $\coth(x) - 1 = \frac{2 e^{-2x}}{1 - e^{-2x}}$ and $c > m \ge 1$ (so $1 - e^{-2\gamma_1 c} > 1 - e^{-2\gamma_1}$), we obtain
$$0 < F_-(c; b) - F_\infty(b) \le \frac{2 F_\infty(b)}{1 - e^{-2\gamma_1}} e^{-2\gamma_1 m}. \tag{26}$$

3. **Transfer to $s_m(b) - s_\infty(b)$:** Because $\frac{d}{ds}(k\tan(ks)) = k^2 \sec^2(ks) \ge k^2$ on $[0, 1)$, for all $s_1, s_2 \in (0, 1)$ we have $\mathrm{sgn}(k\tan(k s_1) - k\tan(k s_2)) = \mathrm{sgn}(s_1 - s_2)$ and $|k\tan(k s_1) - k\tan(k s_2)| \ge k^2 |s_1 - s_2|$. Setting $s_1 = s_m(b)$ (where $k\tan(k s_m) = F_{\sigma_{\mathrm{act}}(m)}(m + s_m; b)$) and $s_2 = s_\infty(b)$ (where $k\tan(k s_\infty) = F_\infty(b)$) immediately yields strict alternation ($s_m(b) > s_\infty(b)$ for odd $m$, $s_m(b) < s_\infty(b)$ for even $m$) together with the two exponential bounds in (7). $\square$

When the limiting minimizer exhibits genuine first-mode activity in the interior gap, the exponential upper bound (7) simplifies at large $m$ to an exact leading asymptotic formula.

```{=latex}
\begin{remark}[Asymptotic prefactor]\label{rem:prefactor}
```

By the envelope theorem for the strictly convex quadratic minimum at $g_\infty$ and $\tanh(\gamma_1 c) = 1 - 2e^{-2\gamma_1 c} + O(e^{-4\gamma_1 c})$, $\coth(\gamma_1 c) = 1 + 2e^{-2\gamma_1 c} + O(e^{-4\gamma_1 c})$, the leading discrepancy satisfies
$$s_m(b) - s_\infty(b) = (-1)^{m-1} \frac{2\gamma_1 |\alpha_1(g_\infty)|^2\, e^{-2\gamma_1 s_\infty(b)}}{k^2 + F_\infty(b)^2} e^{-2\gamma_1 m}\bigl(1 + o(1)\bigr) \qquad (m \to \infty), \tag{27}$$
whenever $\alpha_1(g_\infty) \neq 0$, predicting decay ratios $|s_m(b) - s_\infty(b)| / |s_{m+1}(b) - s_\infty(b)| \to e^{2\gamma_1(b)}$.

```{=latex}
\end{remark}
```

Figure \ref{fig:asymptotic} illustrates the $O(e^{-2\gamma_1 m})$ exponential envelope and strict odd-above / even-below alternation across $m = 1, 2, 3, 4$, consistent with the conditional asymptotic (27) under $\alpha_1(g_\infty) \neq 0$.

![Exponential convergence and alternating sign of $s_m(b) - s_\infty(b)$. Panel (a) plots $|s_m(b) - s_\infty(b)|$ on a logarithmic scale for $b = 0.2$ (blue circles, $2\gamma_1 \approx 7.198$) and $b = 0.5$ (red squares, $2\gamma_1 \approx 12.167$), overlaid with dashed reference lines of exact slope $-2\gamma_1$. Panel (b) plots the normalized signed residual $(s_m(b) - s_\infty(b)) e^{2\gamma_1 m} / \bigl(|s_1(b) - s_\infty(b)| e^{2\gamma_1}\bigr)$ for $m = 1, \dots, 4$, confirming strict alternation above zero for odd $m$ and below zero for even $m$.\label{fig:asymptotic}](figures/fig2_exponential_alternation.pdf){width=98%}

<!-- audio-description
Two-panel figure. Panel (a) shows a semi-log plot of |s_m(b) - s_inf(b)| from 10^-26 to 10^-3 against obstacle length index m = 1, 2, 3, 4, with straight-line exponential decay along dashed reference lines for b = 0.2 (blue circles, slope -7.198) and b = 0.5 (red squares, slope -12.167, reaching near 10^-23 at m = 4). Panel (b) plots the normalized signed discrepancy (s_m - s_inf)*exp(2*gamma_1*m) against m = 1..4, oscillating between +1.0 at m = 1, 3 and -1.0 at m = 2, 4 across the dotted zero line for both b = 0.2 and b = 0.5.
-->

Both panels agree closely with the alternating $e^{-2\gamma_1(b) m}$ prediction, motivating the rigorous finite-precision enclosures and high-precision cross-checks presented next.

# Certified numerical enclosures and formal verification {#sec.verification}

To provide deterministic finite-precision and machine-checked backing for the counterexample, sampled transition brackets, and core algebraic steps, we cross-checked the paper with three tools: (i) standalone Lean 4.36.0 (`WaveguideDelayed`, `0` `sorry`, `leanchecker` exit `0`, standard axioms only, plus $m = 1, 2, 3$ parity regression and audit file `lean/Challenge.lean`), formalizing the rational arithmetic, zero-trace count, crossing order implications, and rational exponential-transfer lemmas; (ii) a zero-`libm` strict ISO C99 binary64 interval certifier using Fenchel-dual + Bessel-tail ($M_{\mathrm{lo}} = 160, N_{\mathrm{lo}} = 12$) and $H^1$-tail ($M_{\mathrm{tr}} = 40, N_{\mathrm{hi}} = 400$) bounds enclosing untruncated $F_\sigma(c; b)$ at the counterexample and sampled $(b, m)$ brackets; and (iii) a $(36, 26)$ 55-digit `mpmath` solver with a 2D cell-centered FD check on $\Omega_+(b, c)$ ($L_x = 20.0$, $h_x = 0.05$, $h_y = 0.025$).

At the counterexample $(b, c) = (1/2, 1.001)$, the C99 interval certifier establishes
$$\begin{aligned}
d(1/2)^2 &\in [0.007740417045080,\, 0.007740417045098], \\
\left(\frac{d(1/2)}{1 + d(1/2)}\right)^2 &\in [0.006539172955019,\, 0.006539172955035], \\
k\tan\!\left(\frac{\pi}{2000}\right) &\in [0.002467403129629,\, 0.002467403129631], \\
F_-(1.001; 1/2) &\in [0.036133833,\, 0.037999221],
\end{aligned}$$
with strict coercivity gap $[d/(1+d)]^2 - k\tan(\pi/2000) \ge 0.004071769 > 0.003$. Table \ref{tab:c99} summarizes the outward-rounded decimal enclosures of the untruncated functional $F_\infty(b)$ and delayed transition brackets across $b \in \{0.2, 0.5, 0.8\}$ and $m \in \{1, 2, 3\}$ (exact binary64 `%a` endpoints appear in `results/c99_certify.txt`).

| $b$ | $\gamma_1(b)$ | $F_\infty(b)$ | $s_m(b)$ ($m=1..3$) | $e^{-2\gamma_1}$ bound |
|:-----:|:-----------------------:|:---------------------:|:-------------------:|:----------------------:|
| $0.2$ | $[3.599146,\, 3.599148]$ | $[0.182066,\, 0.186079]$ | $(0.0725,\, 0.0760)$ | $7.4787\times 10^{-4}$ |
| $0.5$ | $[6.083667,\, 6.083669]$ | $[0.036133,\, 0.038000]$ | $(0.0138,\, 0.0158)$ | $5.1975\times 10^{-6}$ |
| $0.8$ | $[15.629225,\, 15.629227]$ | $[0.002048,\, 0.003184]$ | $(0.0005,\, 0.0014)$ | $2.6585\times 10^{-14}$ |

: Certified zero-`libm` C99 outward-rounded enclosures of the untruncated infinite-dimensional trace functional $F_\infty(b)$ and delayed transition brackets $s_m(b)$ for $m \in \{1, 2, 3\}$ (`results/c99_certify.txt`).\label{tab:c99}

The interval bounds in Table \ref{tab:c99} certify the untruncated trace functional without modal cutoff bias, establishing positive transition windows well inside $(0, 1)$. To compare higher obstacle lengths across parity sectors and inspect errors beyond binary64 precision, Table \ref{tab:mpmath} reports 55-digit `mpmath` delayed transitions $s_m(b)$ computed at modal truncation $(M_{\mathrm{ext}}, N_{\mathrm{int}}) = (36, 26)$ together with consecutive decay ratios, matching the exponential factor $e^{2\gamma_1(b)}$ within relative discrepancy $1.4 \times 10^{-7}$ at $(b, m) = (0.2, 3)$ and to 9-10 significant digits at $b = 0.2$ ($m = 4$), $b = 0.5$ ($m = 3, 4$), and $b = 0.8$ ($m = 2, 3$).

| $b$ | $m$ | $s_m(b)$ | $s_m(b) - s_\infty(b)$ | Decay ratio | Target $e^{2\gamma_1(b)}$ |
|:---:|:---:|---:|---:|---:|---:|
| $0.2$ | $1$ | $0.074163989919$ | $+3.18062\times 10^{-5}$ | n/a | $1337.146399$ |
| $0.2$ | $2$ | $0.074132159905$ | $-2.37904\times 10^{-8}$ | $1336.936585$ | $1337.146399$ |
| $0.2$ | $3$ | $0.074132183713$ | $+1.77919\times 10^{-11}$ | $1337.146582$ | $1337.146399$ |
| $0.2$ | $4$ | $0.074132183695$ | $-1.33059\times 10^{-14}$ | $1337.146398$ | $1337.146399$ |
| $0.5$ | $1$ | $0.014891744737$ | $+5.90832\times 10^{-8}$ | n/a | $192400.810142$ |
| $0.5$ | $2$ | $0.014891685654$ | $-3.07084\times 10^{-13}$ | $192400.8022$ | $192400.810142$ |
| $0.5$ | $3$ | $0.014891685654$ | $+1.59606\times 10^{-18}$ | $192400.8101$ | $192400.810142$ |
| $0.5$ | $4$ | $0.014891685654$ | $-8.29551\times 10^{-24}$ | $192400.8101$ | $192400.810142$ |
| $0.8$ | $1$ | $0.000879711918$ | $+2.00629\times 10^{-17}$ | n/a | $3.761606\times 10^{13}$ |
| $0.8$ | $2$ | $0.000879711918$ | $-5.33361\times 10^{-31}$ | $3.761606\times 10^{13}$ | $3.761606\times 10^{13}$ |
| $0.8$ | $3$ | $0.000879711918$ | $+1.41791\times 10^{-44}$ | $3.761606\times 10^{13}$ | $3.761606\times 10^{13}$ |

: Delayed transitions $s_m(b)$, signed offsets, and consecutive decay ratios computed at 55-digit working precision ($M_{\mathrm{ext}} = 36$, $N_{\mathrm{int}} = 26$, `results/verify_50digit.txt`).\label{tab:mpmath}

As an independent PDE consistency check, the 2D FD solver on snapped grid half-lengths $c_{\mathrm{grid}} = \mathrm{round}(c/h_x)h_x$ confirms $(N_+, N_-) = (1, 0)$ at $(b, c) = (0.5, 1.001)$ ($c_{\mathrm{grid}} = 1.00$, $\lambda_1^+ = 0.97431 < k_{\mathrm{disc}}^2 = 2.46708 < \lambda_1^- = 2.47618$) and $(1, 1)$ at $(0.5, 1.12)$ ($c_{\mathrm{grid}} = 1.10$, $\lambda_1^- = 2.44141$), together with $(1,0), (1,0), (1,1), (1,1), (2,1), (2,1), (2,2)$ at exact grid-aligned points $b = 0.2$, $c \in \{0.50, 1.05, 1.15, 2.05, 2.15, 3.05, 3.15\}$. Four core rational/counting lemmas (`waveguide_trace_slack`, `waveguide_zero_trace_count`, `waveguide_unique_crossing`, and `waveguide_exp_offset`, plus parity regression at $m = 1, 2, 3$) are formalized in `lean/WaveguideDelayed/Theorems.lean` (`0` `sorry`, standard axioms only), matching the compact statement-audit file `lean/Challenge.lean` (102 lines; stub `sorry` declarations appear only in `Challenge.lean`). Note that while C99 rigorously encloses the counterexample $(b, c) = (1/2, 1.001)$, all nine sampled $(b, m)$ brackets, and binary64 $e^{-2\gamma_1 m}$ factors, the 55-digit modal solver and $L_x = 20$ finite-difference grid remain finite-model consistency checks without continuum error bounds.

# Concluding remarks {#sec.concluding}

We have resolved the exact trapped-mode transition structure of the two-dimensional Neumann waveguide $\widetilde{\Omega}(b, c)$ on its $y$-antisymmetric subspace for finite obstacle half-widths $b \in (0, 1)$ and half-lengths $c > 0$. By isolating the zero-frequency exterior mode $\psi_0$ and reducing the remainder to an interface variational functional $\mathcal{F}_\sigma(\cdot; c, b)$ on $H^{1/2}_{0,\mathrm{bot}}(0, 1)$ with normalized scalar infimum $F_\sigma(c; b)$, we proved that the universal $\lceil c \rceil$ counting law fails at $(b, c) = (1/2, 1.001)$ where $N_{\mathrm{trap}} = 1$, established a unique delayed transition $s_m(b) \in (0, 1)$ inside every interval $(m, m+1)$ ($m \ge 1$), and bounded the discrepancy $s_m(b) - s_\infty(b)$ by an alternating $O(e^{-2\gamma_1(b) m})$ envelope.

This work sits strictly between the integer-bracketing bounds of Khallaf, Parnovski, and Vassiliev [KPV00] and the fixed-$c$, $b \to 1^-$ thin-gap asymptotics of Hawkins and Parnovski [HP04]: it explains why the $\lceil c \rceil$ count holds asymptotically as $b \to 1^-$ while quantifying the finite-$b$ delay induced by higher-mode scattering across $\Gamma_c$. All results are scoped to the rectangular obstacle geometry $[-c, c] \times [-b, b]$ on the $y$-antisymmetric subspace below the first threshold $\pi^2/4$; non-rectangular obstacle profiles and embedded eigenvalues above $\pi^2/4$ lie outside the scope of the present theorems.

# Code and data {#sec.code .unnumbered}

The code and data are archived at https://github.com/mik-tf/neumann-waveguide-delayed-trapped-modes (DOI: 10.5281/zenodo.25798710). The zero-`libm` C99 certifier (`code/verify_waveguide.c`, `code/run_c99.sh`) compiles under `-std=c99`, `-pedantic`, `-Wall -Wextra -Werror`, `-ffp-contract=off -mno-fma`, and `-fno-builtin` with `FMA=0` across `-O0`, `-O1`, `-O2`, `-O3`, and `-O1 -fsanitize=undefined`, identical digests on GCC 15.2.0 and 13.3.0 (prefix `0af9ae10ea8b6f47`, full SHA-256 in `results/c99_certify.txt`), and a 5-case sabotage suite (`1` control, `4` caught mutants). Re-run with `make c99`, `make check`, `make mpmath`, `make scan`, `make sabotage`, `make figures`, `make pdf`, and `make lean`.

# Acknowledgements {#sec.ack .unnumbered}

We are grateful to N. S. A. Khallaf, L. Parnovski, and D. Vassiliev, whose Dirichlet-Neumann bracketing analysis in *Trapped modes in a waveguide with a long obstacle* [KPV00], together with the thin-gap eigenvalue asymptotics of H. Hawkins and L. Parnovski in *Trapped modes in a waveguide with a thick obstacle* [HP04], led us to the variational interface formulation on which the paper is built.

# Use of AI {#sec.ai .unnumbered}

Gemini (Google), ChatGPT (OpenAI), Grok (xAI) and Qwen (Alibaba) were used in December 2026, under the author's direction, for exploratory computation, derivations, code, checks, literature search and drafting.

# References {#sec.refs .unnumbered}

- **[DP98]** E. B. Davies and L. Parnovski, *Trapped modes in acoustic waveguides*, Q. J. Mech. Appl. Math. **51** (1998), no. 3, 477-492.
- **[EL91]** D. V. Evans and C. M. Linton, *Trapped modes in open channels*, J. Fluid Mech. **225** (1991), 153-175, doi:10.1017/S0022112091002008.
- **[ELV94]** D. V. Evans, M. Levitin, and D. Vassiliev, *Existence theorems for trapped modes*, J. Fluid Mech. **261** (1994), 21-31, doi:10.1017/S0022112094000236.
- **[Eva92]** D. V. Evans, *Trapped acoustic modes*, IMA J. Appl. Math. **49** (1992), no. 1, 45-60, doi:10.1093/imamat/49.1.45.
- **[HP04]** H. Hawkins and L. Parnovski, *Trapped modes in a waveguide with a thick obstacle*, Mathematika **51** (2004), no. 1-2, 171-186, doi:10.1112/S0025579300015606, arXiv:math/0111103.
- **[KPV00]** N. S. A. Khallaf, L. Parnovski, and D. Vassiliev, *Trapped modes in a waveguide with a long obstacle*, J. Fluid Mech. **403** (2000), 251-261, doi:10.1017/S0022112099007028.
- **[LM07]** C. M. Linton and P. McIver, *Embedded trapped modes in water waves and acoustics*, Wave Motion **45** (2007), no. 1-2, 16-29, doi:10.1016/j.wavemoti.2007.04.009.
- **[RS78]** M. Reed and B. Simon, *Methods of Modern Mathematical Physics. IV. Analysis of Operators*, Academic Press, 1978.
