---
title: "Why Thick Obstacles Delay Trapped Acoustic Waves in a Waveguide"
description: "A plain-English companion to the exact counterexample, delayed mode transitions, and exponential offset convergence for a two-dimensional Neumann waveguide with a symmetric rectangular block."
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
header_title: "Delayed trapped-mode transitions"
---

Michaël Perreault, ORCID 0009-0003-0017-7658, Independent researcher.

**Abstract.** Sound waves inside a straight corridor with hard reflecting walls normally travel freely down the corridor at any frequency. Placing a centered rectangular block along the midline splits the corridor into two narrow passages beside the block and creates a protected acoustic pocket where standing waves can stay trapped below the symmetry cutoff $\pi^2/4$ without leaking away to infinity [EL91; ELV94]. Earlier work bracketed the number of these $y$-antisymmetric subthreshold trapped modes between $\lfloor c \rfloor$ and $\lceil c \rceil$ for non-integer $c$ via vertical cutting [KPV00], and proved convergence to the exact ceiling $\lceil c \rceil$ when the side gaps shrink to zero [HP04]. When the block has finite thickness, however, waves emerging from the side passages spill into the open corridor and pay an interface energy cost that delays the birth of each new trapped mode beyond every integer length $m$. It accompanies the research paper *Exact Delayed Trapped-Mode Transitions in a Two-Dimensional Neumann Waveguide with a Symmetric Rectangular Obstacle*.

**Keywords.** Acoustic waveguide; trapped modes; Neumann Laplacian; rectangular obstacle; delayed transitions; Lean 4.

*Version 1.0.1, 2026-12-30. DOI: [doi:10.5281/zenodo.25798710](https://doi.org/10.5281/zenodo.25798710). Companion introduction. The text is licensed under CC BY 4.0.*

# Standing waves behind a rectangular block {#sec.intro}

Consider a two-dimensional strip $\mathbb{R} \times (-1, 1)$ with sound-hard (Neumann) walls at $y = \pm 1$, containing a centered sound-hard rectangular obstacle $[-c, c] \times [-b, b]$ with $0 < b < 1$ and $c > 0$. Because the domain is symmetric across the centerline $y = 0$, acoustic vibrations split into symmetric and antisymmetric motions in $y$. On the $y$-antisymmetric subspace, the pressure vanishes along the open centerline $\{y = 0, |x| > c\}$, which pushes the continuous propagation threshold up to $k^2 = \pi^2/4$ ($k = \pi/2$). Any eigenvalue strictly below $\pi^2/4$ corresponds to a trapped mode that decays exponentially down the waveguide and cannot radiate energy to infinity [ELV94; LM07].

![Waveguide geometry and delayed trapped-mode transitions at finite obstacle thickness. Panel (a) displays the symmetric acoustic waveguide $\widetilde{\Omega}(b, c)$ containing the rectangular Neumann block $\lbrack -c, c\rbrack \times \lbrack -b, b\rbrack$ (shaded coral), the Dirichlet centerline $y = 0$ outside the obstacle (dashed blue), and the channel interfaces $\Gamma_{\pm c}$ (solid green) bounding the interior passage of width $h = 1 - b$. Panel (b) compares the thin-gap ceiling $\lceil c \rceil$ (dotted black) with the exact trapped-mode staircase $N_{\mathrm{trap}}(0.2, c)$ (solid blue), highlighting the shaded delayed windows $\lbrack m, m + s_m(0.2)\rbrack$ where no additional eigenvalue lies strictly below $\pi^2/4$.\label{fig:intro}](figures/fig1_waveguide_delayed_intro.pdf){width=98%}

<!-- audio-description
Two-panel figure. Panel (a) shows a horizontal channel between solid black walls at y = +1 and y = -1 containing a centered translucent coral rectangle [-c, c] x [-b, b] labeled Obstacle, dashed blue symmetry lines along y = 0 outside the obstacle, and solid green vertical segments across the top channels of width h = 1 - b labeled Channel interface Gamma_c. Panel (b) plots integer mode counts from 1 to 4 against obstacle half-length c from 0.2 to 3.4, showing the solid blue step function N_trap(0.2, c) jumping at c = 1 + s_1, 2 + s_2, and 3 + s_3 strictly to the right of the dotted black ceiling jumps at integers 1, 2, and 3, with translucent coral shading on each delayed window [m, m + s_m].
-->

Because the side passage width $h = 1 - b$ controls both the mismatch at the vertical exits $\Gamma_{\pm c}$ and the delay scale $s_m$, every finite thickness separates the exact count from the thin-gap limit right above each integer length.

# Why the ceiling formula fails at finite thickness {#sec.counterexample}

Khallaf, Parnovski, and Vassiliev [KPV00] cut the corridor vertically at $x = c$ with Dirichlet and Neumann boundary conditions to bracket the trapped-mode count between $\lfloor c \rfloor$ and $\lceil c \rceil$ for non-integer $c$, giving at least $m - 1$ and at most $m$ subthreshold modes at positive integers $c = m$ (with exact integer equality $N_{\mathrm{trap}}(b, m) = m$ established via unique continuation in the accompanying paper). Later, Hawkins and Parnovski [HP04] studied fixed $c$ in the thin-gap limit $\delta = 1 - b \to 0^+$ and obtained $N_{\mathrm{trap}} = \lceil c \rceil$ when the side gap is sufficiently narrow.

At finite obstacle width $b \in (0, 1)$, however, the constant transverse profile inside the side passage $(0, c) \times (b, 1)$ does not match the threshold sine profile $\psi_0(y) = \sqrt{2}\sin(\pi y / 2)$ in the exterior corridor $(c, \infty) \times (0, 1)$. Any wave trying to cross the interface $\Gamma_c = \{c\} \times (b, 1)$ with nonzero mean amplitude $p$ must excite higher transverse modes in either the exterior corridor or the interior passage. For $b = 1/2$ and $c = 1.001$, an explicit squared projection inequality proves that this interface mismatch costs at least $0.005 |p|^2$ in energy, whereas the negative mean-mode drive along the extra $0.001$ length beyond $c = 1$ supplies less than $0.003 |p|^2$. Consequently, the second trapped mode cannot form, giving $N_{\mathrm{trap}}(1/2, 1.001) = 1 < \lceil c \rceil = 2$ without any finite modal truncation.

# Delayed transitions and exponential convergence {#sec.delayed}

More generally, writing $c = m + s$ with integer $m \ge 1$ and $0 < s < 1$, decomposing the wave field at the interface $\Gamma_c$ reduces the entire spectral counting problem to a single scalar threshold equation in the active reflection parity ($x$-even for even $m$, $x$-odd for odd $m$):
$$k \tan(k s) = F(m + s; b).$$
Here $F(c; b) > 0$ is the minimum higher-mode energy required on the interface per unit normalized constant-mode coefficient $p = 1$. Because the left-hand side increases strictly from $0$ to $+\infty$ while the right-hand side is nonincreasing (for odd $m$, or nonincreasing after dividing both sides by $m + s$ for even $m$ to neutralize the increasing $\tanh$ interior weights), there is a unique transition point $s_m(b) \in (0, 1)$ inside every interval $(m, m+1)$. For $0 \le s \le s_m(b)$ the count stays at $m$, and only for $s > s_m(b)$ does the $(m+1)$-st mode cross below $\pi^2/4$.

As the obstacle grows longer ($m \to \infty$), evanescent interior modes decay across the half-length $c$ with slowest decay rate $\gamma_1 = \sqrt{(\pi/(1-b))^2 - k^2} > 0$, alternating between $\tanh(\gamma_n c) < 1$ for even $m$ and $\coth(\gamma_n c) > 1$ for odd $m$. Thus the transition delays $s_m(b)$ converge to the half-infinite offset $s_\infty(b) = \frac{1}{k}\arctan(F_\infty(b)/k)$ with exponential upper bound $O(e^{-2\gamma_1 m})$, approaching $s_\infty(b)$ strictly from above when $m$ is odd and strictly from below when $m$ is even.

# Acknowledgements {#sec.ack .unnumbered}

We are grateful to N. S. A. Khallaf, L. Parnovski, and D. Vassiliev, whose Dirichlet-Neumann bracketing analysis in *Trapped modes in a waveguide with a long obstacle* [KPV00], together with the thin-gap eigenvalue asymptotics of H. Hawkins and L. Parnovski in *Trapped modes in a waveguide with a thick obstacle* [HP04], led us to the variational interface formulation on which the paper is built.

# Use of AI {#sec.ai .unnumbered}

Gemini (Google), ChatGPT (OpenAI), Grok (xAI) and Qwen (Alibaba) were used in December 2026, under the author's direction, for drafting, figures and checks.

# Read the research paper {#sec.read .unnumbered}

The full argument, including every theorem, variational trace decomposition, Lean 4 formalization, zero-libm C99 interval certificate, and reproducibility command, is given in the accompanying research paper *Exact Delayed Trapped-Mode Transitions in a Two-Dimensional Neumann Waveguide with a Symmetric Rectangular Obstacle*.

# References {#sec.refs .unnumbered}

- **[EL91]** D. V. Evans and C. M. Linton, *Trapped modes in open channels*, J. Fluid Mech. **225** (1991), 153-175, doi:10.1017/S0022112091002008.
- **[ELV94]** D. V. Evans, M. Levitin, and D. Vassiliev, *Existence theorems for trapped modes*, J. Fluid Mech. **261** (1994), 21-31, doi:10.1017/S0022112094000236.
- **[HP04]** H. Hawkins and L. Parnovski, *Trapped modes in a waveguide with a thick obstacle*, Mathematika **51** (2004), 171-186, doi:10.1112/S0025579300015606.
- **[KPV00]** N. S. A. Khallaf, L. Parnovski, and D. Vassiliev, *Trapped modes in a waveguide with a long obstacle*, J. Fluid Mech. **403** (2000), 251-261, doi:10.1017/S0022112099007028.
- **[LM07]** C. M. Linton and P. McIver, *Embedded trapped modes in water waves and acoustics*, Wave Motion **45** (2007), 16-29, doi:10.1016/j.wavemoti.2007.04.009.
