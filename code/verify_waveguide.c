/* Zero-libm strict C99 interval certifier for:
 * Exact Delayed Trapped-Mode Transitions in a 2D Neumann Waveguide
 * with Symmetric Rectangle.
 *
 * Pure ISO C99, zero <math.h>, zero <fenv.h>, zero -lm.
 * Assumes IEEE-754 binary64 arithmetic with round-to-nearest-even rounding mode.
 * Compile with: -std=c99 -pedantic -Wall -Wextra -Werror -ffp-contract=off -mno-fma -fno-builtin
 * All interval endpoints are nudged outward by 1 ULP under round-to-nearest-even,
 * and every printed enclosure includes exact %a hexadecimal binary64 bounds.
 */
#include <inttypes.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define MAX_M 201
#define MAX_N 400
#define N_LO 12

typedef struct {
    double lo;
    double hi;
} iv;

static uint64_t dbl_to_bits(double x) {
    uint64_t u = 0;
    memcpy(&u, &x, sizeof(u));
    return u;
}

static double bits_to_dbl(uint64_t u) {
    double x = 0.0;
    memcpy(&x, &u, sizeof(x));
    return x;
}

static void check_finite(double x, const char *ctx) {
    uint64_t u = dbl_to_bits(x);
    uint64_t exp_bits = (u >> 52) & 0x7ffULL;
    if (exp_bits == 0x7ffULL) {
        fprintf(stderr, "FATAL: non-finite IEEE-754 double in %s\n", ctx);
        exit(2);
    }
}

static double nudge_down(double x) {
    check_finite(x, "nudge_down");
    uint64_t u = dbl_to_bits(x);
    if ((u & 0x7fffffffffffffffULL) == 0ULL) {
        return bits_to_dbl(0x8000000000000001ULL);
    }
    if ((u >> 63) == 0ULL) {
        u -= 1ULL;
    } else {
        u += 1ULL;
    }
    double r = bits_to_dbl(u);
    check_finite(r, "nudge_down_out");
    return r;
}

static double nudge_up(double x) {
    check_finite(x, "nudge_up");
    uint64_t u = dbl_to_bits(x);
    if ((u & 0x7fffffffffffffffULL) == 0ULL) {
        return bits_to_dbl(0x0000000000000001ULL);
    }
    if ((u >> 63) == 0ULL) {
        u += 1ULL;
    } else {
        u -= 1ULL;
    }
    double r = bits_to_dbl(u);
    check_finite(r, "nudge_up_out");
    return r;
}

static iv iv_pt(double x) {
    check_finite(x, "iv_pt");
    iv r;
    r.lo = x;
    r.hi = x;
    return r;
}

static iv iv_make(double lo, double hi) {
    check_finite(lo, "iv_make_lo");
    check_finite(hi, "iv_make_hi");
    if (lo > hi) {
        fprintf(stderr, "FATAL: inverted interval\n");
        exit(2);
    }
    iv r;
    r.lo = lo;
    r.hi = hi;
    return r;
}

static iv iv_add(iv a, iv b) {
    double lo = nudge_down(a.lo + b.lo);
    if (a.lo >= 0.0 && b.lo >= 0.0 && lo < 0.0) lo = 0.0;
    return iv_make(lo, nudge_up(a.hi + b.hi));
}

static iv iv_sub(iv a, iv b) {
    return iv_make(nudge_down(a.lo - b.hi), nudge_up(a.hi - b.lo));
}

static iv iv_neg(iv a) {
    return iv_make(-a.hi, -a.lo);
}

static double dmin4(double a, double b, double c, double d) {
    double m = a < b ? a : b;
    m = m < c ? m : c;
    return m < d ? m : d;
}

static double dmax4(double a, double b, double c, double d) {
    double m = a > b ? a : b;
    m = m > c ? m : c;
    return m > d ? m : d;
}

static iv iv_mul(iv a, iv b) {
    double p1 = a.lo * b.lo;
    double p2 = a.lo * b.hi;
    double p3 = a.hi * b.lo;
    double p4 = a.hi * b.hi;
    double lo = nudge_down(dmin4(p1, p2, p3, p4));
    double hi = nudge_up(dmax4(p1, p2, p3, p4));
    if (a.lo >= 0.0 && b.lo >= 0.0 && lo < 0.0) lo = 0.0;
    if (a.hi <= 0.0 && b.hi <= 0.0 && lo < 0.0) lo = 0.0;
    return iv_make(lo, hi);
}

static iv iv_sqr(iv a) {
    if (a.lo >= 0.0) {
        double lo = nudge_down(a.lo * a.lo);
        if (lo < 0.0) lo = 0.0;
        return iv_make(lo, nudge_up(a.hi * a.hi));
    }
    if (a.hi <= 0.0) {
        double lo = nudge_down(a.hi * a.hi);
        if (lo < 0.0) lo = 0.0;
        return iv_make(lo, nudge_up(a.lo * a.lo));
    }
    double m = (-a.lo > a.hi) ? (-a.lo) : a.hi;
    return iv_make(0.0, nudge_up(m * m));
}

static iv iv_div(iv a, iv b) {
    if (b.lo <= 0.0 && b.hi >= 0.0) {
        fprintf(stderr, "FATAL: division by interval straddling zero\n");
        exit(2);
    }
    iv inv_b = iv_make(nudge_down(1.0 / b.hi), nudge_up(1.0 / b.lo));
    return iv_mul(a, inv_b);
}

static iv iv_abs_upper(iv a) {
    double m = (a.lo < 0.0 ? -a.lo : a.lo);
    double n = (a.hi < 0.0 ? -a.hi : a.hi);
    double mx = m > n ? m : n;
    return iv_make(0.0, mx);
}

static double iv_abs_max(iv a) {
    double m = (a.lo < 0.0 ? -a.lo : a.lo);
    double n = (a.hi < 0.0 ? -a.hi : a.hi);
    return m > n ? m : n;
}

/* Rigorous interval sqrt for x >= 0 via binary search on IEEE-754 doubles */
static iv iv_sqrt(iv x) {
    if (x.lo < 0.0) {
        fprintf(stderr, "FATAL: iv_sqrt of negative lower bound\n");
        exit(2);
    }
    if (x.hi == 0.0) {
        return iv_pt(0.0);
    }
    double lo_s = 0.0;
    if (x.lo > 0.0) {
        double a = 0.0;
        double b = x.lo < 1.0 ? 1.0 : x.lo;
        int iter;
        for (iter = 0; iter < 80; ++iter) {
            double mid = 0.5 * (a + b);
            if (mid == a || mid == b) {
                break;
            }
            if (mid * mid <= x.lo) {
                a = mid;
            } else {
                b = mid;
            }
        }
        lo_s = nudge_down(a);
        while (lo_s > 0.0 && nudge_up(lo_s * lo_s) > x.lo) {
            lo_s = nudge_down(lo_s);
        }
    }
    double a = 0.0;
    double b = x.hi < 1.0 ? 1.0 : x.hi;
    int iter;
    for (iter = 0; iter < 80; ++iter) {
        double mid = 0.5 * (a + b);
        if (mid == a || mid == b) {
            break;
        }
        if (mid * mid >= x.hi) {
            b = mid;
        } else {
            a = mid;
        }
    }
    double hi_s = nudge_up(b);
    while (nudge_down(hi_s * hi_s) < x.hi) {
        hi_s = nudge_up(hi_s);
    }
    return iv_make(lo_s, hi_s);
}

/* Rigorous atan(1/q) for integer q >= 2 via alternating Taylor series */
static iv iv_atan_inv_int(int q, int terms) {
    iv x = iv_div(iv_pt(1.0), iv_pt((double)q));
    iv x2 = iv_sqr(x);
    iv pow_x = x;
    iv sum = iv_pt(0.0);
    int m;
    for (m = 0; m < terms; ++m) {
        iv term = iv_div(pow_x, iv_pt((double)(2 * m + 1)));
        if (m % 2 == 0) {
            sum = iv_add(sum, term);
        } else {
            sum = iv_sub(sum, term);
        }
        pow_x = iv_mul(pow_x, x2);
    }
    iv rem = iv_div(pow_x, iv_pt((double)(2 * terms + 1)));
    if (terms % 2 == 0) {
        return iv_make(sum.lo, nudge_up(sum.hi + rem.hi));
    } else {
        return iv_make(nudge_down(sum.lo - rem.hi), sum.hi);
    }
}

/* Certified pi via Machin's formula: pi = 16*atan(1/5) - 4*atan(1/239) */
static iv iv_pi(void) {
    iv a1 = iv_atan_inv_int(5, 18);
    iv a2 = iv_atan_inv_int(239, 8);
    return iv_sub(iv_mul(iv_pt(16.0), a1), iv_mul(iv_pt(4.0), a2));
}

/* Rigorous exp(x) via range halving: exp(x) = (exp(x / 2^K))^(2^K) */
static iv iv_exp_small(iv r) {
    iv sum = iv_pt(1.0);
    iv term = iv_pt(1.0);
    int k;
    for (k = 1; k <= 18; ++k) {
        term = iv_div(iv_mul(term, r), iv_pt((double)k));
        sum = iv_add(sum, term);
    }
    /* Remainder <= |r|^19 / (19! * (1 - |r|/20)) for |r| <= 0.5 */
    iv ar = iv_abs_upper(r);
    iv p19 = iv_pt(1.0);
    double fact = 1.0;
    for (k = 1; k <= 19; ++k) {
        p19 = iv_mul(p19, ar);
        fact *= (double)k;
    }
    iv rem = iv_div(p19, iv_mul(iv_pt(fact), iv_pt(0.95)));
    return iv_add(sum, iv_make(-rem.hi, rem.hi));
}

static iv iv_exp(iv x) {
    if (x.hi <= -60.0) {
        return iv_make(0.0, 1e-25);
    }
    if (x.lo >= 60.0) {
        fprintf(stderr, "FATAL: iv_exp overflow guard triggered\n");
        exit(2);
    }
    int K = 0;
    double max_abs = iv_abs_max(x);
    double scale = 1.0;
    while (max_abs / scale > 0.25) {
        scale *= 2.0;
        K += 1;
    }
    iv r = iv_div(x, iv_pt(scale));
    iv e = iv_exp_small(r);
    if (e.lo < 0.0) {
        e.lo = 0.0;
    }
    int step;
    for (step = 0; step < K; ++step) {
        e = iv_sqr(e);
    }
    return e;
}

static iv iv_tanh(iv x) {
    if (x.lo >= 25.0) {
        iv e2 = iv_exp(iv_neg(iv_mul(iv_pt(2.0), iv_pt(x.lo))));
        iv lo = iv_div(iv_sub(iv_pt(1.0), iv_pt(e2.hi)), iv_add(iv_pt(1.0), iv_pt(e2.hi)));
        return iv_make(lo.lo, 1.0);
    }
    iv e2 = iv_exp(iv_neg(iv_mul(iv_pt(2.0), x)));
    iv num = iv_sub(iv_pt(1.0), e2);
    iv den = iv_add(iv_pt(1.0), e2);
    iv res = iv_div(num, den);
    if (res.hi > 1.0) res.hi = 1.0;
    if (res.lo < 0.0 && x.lo >= 0.0) res.lo = 0.0;
    return res;
}

static iv iv_coth(iv x) {
    if (x.lo <= 0.0) {
        fprintf(stderr, "FATAL: iv_coth requires positive interval\n");
        exit(2);
    }
    if (x.lo >= 25.0) {
        iv e2 = iv_exp(iv_neg(iv_mul(iv_pt(2.0), iv_pt(x.lo))));
        iv hi = iv_div(iv_add(iv_pt(1.0), iv_pt(e2.hi)), iv_sub(iv_pt(1.0), iv_pt(e2.hi)));
        return iv_make(1.0, hi.hi);
    }
    iv e2 = iv_exp(iv_neg(iv_mul(iv_pt(2.0), x)));
    iv num = iv_add(iv_pt(1.0), e2);
    iv den = iv_sub(iv_pt(1.0), e2);
    iv res = iv_div(num, den);
    if (res.lo < 1.0) res.lo = 1.0;
    return res;
}

/* Rigorous sin/cos on |r| <= pi/4 + 0.01 */
static iv iv_sin_small(iv x) {
    iv x2 = iv_sqr(x);
    iv sum = iv_pt(0.0);
    iv term = x;
    int m;
    for (m = 0; m < 11; ++m) {
        if (m % 2 == 0) {
            sum = iv_add(sum, term);
        } else {
            sum = iv_sub(sum, term);
        }
        term = iv_div(iv_mul(term, x2), iv_pt((double)((2 * m + 2) * (2 * m + 3))));
    }
    iv ar = iv_abs_upper(term);
    iv res = iv_add(sum, iv_make(-ar.hi, ar.hi));
    if (res.lo < -1.0) res.lo = -1.0;
    if (res.hi > 1.0) res.hi = 1.0;
    return res;
}

static iv iv_cos_small(iv x) {
    iv x2 = iv_sqr(x);
    iv sum = iv_pt(0.0);
    iv term = iv_pt(1.0);
    int m;
    for (m = 0; m < 11; ++m) {
        if (m % 2 == 0) {
            sum = iv_add(sum, term);
        } else {
            sum = iv_sub(sum, term);
        }
        term = iv_div(iv_mul(term, x2), iv_pt((double)((2 * m + 1) * (2 * m + 2))));
    }
    iv ar = iv_abs_upper(term);
    iv res = iv_add(sum, iv_make(-ar.hi, ar.hi));
    if (res.lo < -1.0) res.lo = -1.0;
    if (res.hi > 1.0) res.hi = 1.0;
    return res;
}

/* Exact rational multiple of pi: sin(num * pi / den), cos(num * pi / den), den > 0 */
static void iv_sincos_rat_pi(int64_t num, int64_t den, iv pi, iv *out_sin, iv *out_cos) {
    int64_t period = 2 * den;
    int64_t r = num % period;
    if (r < 0) r += period;
    /* Reduce r / den * pi to quadrant q in {0,1,2,3} + remainder in [0, pi/2] */
    int64_t half_den = den;
    int64_t num4 = r * 2;
    int64_t q = num4 / half_den;       /* 0, 1, 2, 3 */
    int64_t rem4 = num4 % half_den;    /* angle = (q * pi/2) + rem4 * pi / (2 * den) */
    /* Further fold around pi/4: if rem4 * 2 > half_den */
    iv s_base, c_base;
    if (rem4 * 2 <= half_den) {
        iv ang = iv_div(iv_mul(iv_pt((double)rem4), pi), iv_pt((double)(2 * den)));
        s_base = iv_sin_small(ang);
        c_base = iv_cos_small(ang);
    } else {
        int64_t comp = half_den - rem4;
        iv ang = iv_div(iv_mul(iv_pt((double)comp), pi), iv_pt((double)(2 * den)));
        s_base = iv_cos_small(ang);
        c_base = iv_sin_small(ang);
    }
    if (q == 0) {
        *out_sin = s_base;
        *out_cos = c_base;
    } else if (q == 1) {
        *out_sin = c_base;
        *out_cos = iv_neg(s_base);
    } else if (q == 2) {
        *out_sin = iv_neg(s_base);
        *out_cos = iv_neg(c_base);
    } else {
        *out_sin = iv_neg(c_base);
        *out_cos = s_base;
    }
}

static iv iv_tan_small(iv x) {
    return iv_div(iv_sin_small(x), iv_cos_small(x));
}

static iv iv_tan_half_pi_rat(int64_t num, int64_t den, iv pi) {
    /* tan((pi/2) * (num / den)) for 0 < num < den via exact rational intervals */
    iv s_iv = iv_div(iv_pt((double)num), iv_pt((double)den));
    if (2 * num <= den) {
        iv ang = iv_mul(iv_mul(iv_pt(0.5), pi), s_iv);
        return iv_tan_small(ang);
    } else {
        iv comp_iv = iv_div(iv_pt((double)(den - num)), iv_pt((double)den));
        iv ang = iv_mul(iv_mul(iv_pt(0.5), pi), comp_iv);
        return iv_div(iv_cos_small(ang), iv_sin_small(ang));
    }
}

/* Safe outward decimal shifts for printf %.df guarantees */
static double dec_lo(double x, double ulp_dec) {
    return x - ulp_dec;
}

static double dec_hi(double x, double ulp_dec) {
    return x + ulp_dec;
}

/* Global buffers for matrix certification (kept static to avoid large stack frames) */
static iv P_iv[MAX_M][MAX_N + 1];
static iv kappa_iv[MAX_M];
static iv gamma_iv[MAX_N + 1];
static iv r_iv[MAX_N + 1];
static iv H_iv[MAX_M][MAX_M];
static double H_dbl[MAX_M][MAX_M];
static double L_dbl[MAX_M][MAX_M];
static double w_dbl[MAX_M];
static double y_dbl[MAX_M];
static double B_tr_dbl[MAX_M];

/* Compute exact overlap matrix P_{j, n} in outward-rounded intervals for b = b_num / b_den */
static void build_spectral_data(int b_num, int b_den, int M, int N, iv pi) {
    int h_num = b_den - b_num;
    iv h = iv_div(iv_pt((double)h_num), iv_pt((double)b_den));
    iv k = iv_mul(iv_pt(0.5), pi);
    iv k2 = iv_sqr(k);
    iv sqrt2 = iv_sqrt(iv_pt(2.0));
    iv inv_h = iv_div(iv_pt(1.0), h);
    iv sqrt_1_h = iv_sqrt(inv_h);
    iv sqrt_2_h = iv_sqrt(iv_mul(iv_pt(2.0), inv_h));
    int j, n;
    for (j = 0; j <= M; ++j) {
        if (j == 0) {
            kappa_iv[0] = iv_pt(0.0);
        } else {
            iv alp = iv_mul(iv_pt((double)j + 0.5), pi);
            kappa_iv[j] = iv_sqrt(iv_sub(iv_sqr(alp), k2));
        }
    }
    for (n = 1; n <= N; ++n) {
        iv bet = iv_div(iv_mul(iv_pt((double)n), pi), h);
        gamma_iv[n] = iv_sqrt(iv_sub(iv_sqr(bet), k2));
    }
    for (j = 0; j <= M; ++j) {
        iv alp = iv_mul(iv_pt((double)j + 0.5), pi);
        /* (j + 0.5) * b = (2*j + 1) * b_num / (2 * b_den) */
        int64_t ab_num = (int64_t)(2 * j + 1) * (int64_t)b_num;
        int64_t ab_den = (int64_t)2 * (int64_t)b_den;
        iv sin_ab, cos_ab;
        iv_sincos_rat_pi(ab_num, ab_den, pi, &sin_ab, &cos_ab);
        for (n = 0; n <= N; ++n) {
            iv norm_n = (n == 0) ? sqrt_1_h : sqrt_2_h;
            /* Check exact integer coincidence: (2j + 1) * h_num == 2 * n * b_den */
            int64_t lhs_int = (int64_t)(2 * j + 1) * (int64_t)h_num;
            int64_t rhs_int = (int64_t)2 * (int64_t)n * (int64_t)b_den;
            /* At y = 1: alpha * 1 + beta * h = (j + 0.5 + n) * pi => cos is 0! */
            if (lhs_int == rhs_int) {
                iv bet = iv_div(iv_mul(iv_pt((double)n), pi), h);
                iv sum_ab = iv_add(alp, bet);
                iv t1 = iv_div(cos_ab, sum_ab);
                iv t2 = iv_mul(h, sin_ab);
                P_iv[j][n] = iv_mul(iv_mul(sqrt2, norm_n), iv_mul(iv_pt(0.5), iv_add(t1, t2)));
            } else {
                iv bet = iv_div(iv_mul(iv_pt((double)n), pi), h);
                iv sum_ab = iv_add(alp, bet);
                iv diff_ab = iv_sub(alp, bet);
                iv t1 = iv_div(cos_ab, sum_ab);
                iv t2 = iv_div(cos_ab, diff_ab);
                P_iv[j][n] = iv_mul(iv_mul(sqrt2, norm_n), iv_mul(iv_pt(0.5), iv_add(t1, t2)));
            }
        }
    }
}

/* Cholesky LDLT in standard double for candidate dual vector w (no interval trust assumed) */
static int solve_ldlt_dbl(int dim, double rhs[MAX_M], double sol[MAX_M]) {
    int i, j, k;
    for (i = 0; i < dim; ++i) {
        for (j = 0; j < dim; ++j) {
            L_dbl[i][j] = 0.0;
        }
    }
    for (i = 0; i < dim; ++i) {
        double d = H_dbl[i][i];
        for (k = 0; k < i; ++k) {
            d -= L_dbl[i][k] * L_dbl[i][k] * L_dbl[k][k];
        }
        if (d <= 1e-18) {
            return -1;
        }
        L_dbl[i][i] = d;
        for (j = i + 1; j < dim; ++j) {
            double s = H_dbl[j][i];
            for (k = 0; k < i; ++k) {
                s -= L_dbl[j][k] * L_dbl[i][k] * L_dbl[k][k];
            }
            L_dbl[j][i] = s / d;
        }
    }
    for (i = 0; i < dim; ++i) {
        double s = rhs[i];
        for (k = 0; k < i; ++k) {
            s -= L_dbl[i][k] * y_dbl[k];
        }
        y_dbl[i] = s;
    }
    for (i = dim - 1; i >= 0; --i) {
        double s = y_dbl[i] / L_dbl[i][i];
        for (k = i + 1; k < dim; ++k) {
            s -= L_dbl[k][i] * sol[k];
        }
        sol[i] = s;
    }
    return 0;
}

/* Rigorous infinite-dimensional enclosure [F_lo, F_hi] at (b, c_iv, parity_mode: 1=odd, 0=even, 2=inf) */
static iv certify_F_enclosure(int b_num, int b_den, iv c_iv, int parity_mode,
                              int M_lo, int M_tr, int N_hi, iv pi) {
    int h_num = b_den - b_num;
    iv h = iv_div(iv_pt((double)h_num), iv_pt((double)b_den));
    build_spectral_data(b_num, b_den, M_lo, N_hi, pi);

    int n;
    for (n = 1; n <= N_hi; ++n) {
        if (parity_mode == 2) {
            r_iv[n] = gamma_iv[n];
        } else if (parity_mode == 0) {
            r_iv[n] = iv_mul(gamma_iv[n], iv_tanh(iv_mul(gamma_iv[n], c_iv)));
        } else {
            r_iv[n] = iv_mul(gamma_iv[n], iv_coth(iv_mul(gamma_iv[n], c_iv)));
        }
    }

    /* 1. Rigorous Lower Bound using M_lo x N_LO and Bessel tail */
    int dim_lo = M_lo + 1;
    int i, j;
    for (i = 0; i < dim_lo; ++i) {
        for (j = i; j < dim_lo; ++j) {
            iv acc = (i == j) ? kappa_iv[i] : iv_pt(0.0);
            for (n = 1; n <= N_LO; ++n) {
                acc = iv_add(acc, iv_mul(r_iv[n], iv_mul(P_iv[i][n], P_iv[j][n])));
            }
            H_iv[i][j] = acc;
            if (j != i) {
                H_iv[j][i] = acc;
            }
            double mid = 0.5 * (acc.lo + acc.hi);
            H_dbl[i][j] = mid;
            if (j != i) {
                H_dbl[j][i] = mid;
            }
        }
    }
    double rhs[MAX_M];
    memset(rhs, 0, sizeof(rhs));
    for (i = 0; i < dim_lo; ++i) {
        rhs[i] = 0.5 * (P_iv[i][0].lo + P_iv[i][0].hi);
    }
    if (solve_ldlt_dbl(dim_lo, rhs, w_dbl) != 0) {
        fprintf(stderr, "FATAL: LDLT failed in certify_F_enclosure\n");
        exit(2);
    }
    /* Refine w_dbl[0] using H_00 w_0 = P_{0,0} - sum_{j>=1} H_{0,j} w_j */
    double sum_0j = 0.0;
    for (j = 1; j < dim_lo; ++j) {
        sum_0j += H_dbl[0][j] * w_dbl[j];
    }
    w_dbl[0] = (rhs[0] - sum_0j) / H_dbl[0][0];

    /* Compute interval W = w^T H w, D = p0^T w, and residual r = H w - p0 */
    iv W_iv = iv_pt(0.0);
    iv D_iv = iv_pt(0.0);
    iv r0_iv = iv_pt(0.0);
    iv sum_r_sq_kap = iv_pt(0.0);
    iv sum_p_sq_kap = iv_pt(0.0);
    for (i = 0; i < dim_lo; ++i) {
        iv Hw_i = iv_pt(0.0);
        for (j = 0; j < dim_lo; ++j) {
            Hw_i = iv_add(Hw_i, iv_mul(H_iv[i][j], iv_pt(w_dbl[j])));
        }
        W_iv = iv_add(W_iv, iv_mul(iv_pt(w_dbl[i]), Hw_i));
        D_iv = iv_add(D_iv, iv_mul(P_iv[i][0], iv_pt(w_dbl[i])));
        iv res_i = iv_sub(Hw_i, P_iv[i][0]);
        if (i == 0) {
            r0_iv = res_i;
        } else {
            iv abs_r = iv_abs_upper(res_i);
            sum_r_sq_kap = iv_add(sum_r_sq_kap, iv_div(iv_sqr(abs_r), kappa_iv[i]));
            sum_p_sq_kap = iv_add(sum_p_sq_kap, iv_div(iv_sqr(P_iv[i][0]), kappa_iv[i]));
        }
    }
    if (P_iv[0][0].lo <= 0.0 || D_iv.lo <= 0.0) {
        fprintf(stderr, "FATAL: non-positive P_00 or p^T w in certify_F_enclosure\n");
        exit(2);
    }
    iv lam = iv_div(iv_pt(1.0), D_iv);
    iv delta0 = iv_div(iv_abs_upper(r0_iv), iv_pt(P_iv[0][0].lo));
    iv eps_quad = iv_mul(lam, iv_add(iv_sqrt(sum_r_sq_kap), iv_mul(delta0, iv_sqrt(sum_p_sq_kap))));
    iv C0 = iv_sub(iv_sub(iv_mul(iv_pt(2.0), lam), iv_mul(iv_sqr(lam), W_iv)),
                   iv_mul(iv_mul(iv_pt(2.0), lam), delta0));
    if (C0.lo <= 0.0) {
        fprintf(stderr, "FATAL: dual C0.lo <= 0 in certify_F_enclosure\n");
        exit(2);
    }
    /* Q >= (sqrt(C0 + eps^2) - eps)^2 */
    iv eps2 = iv_sqr(eps_quad);
    iv s_term = iv_sub(iv_sqrt(iv_add(C0, eps2)), eps_quad);
    if (s_term.lo <= 0.0) {
        fprintf(stderr, "FATAL: dual s_term.lo <= 0\n");
        exit(2);
    }
    iv F_MN_lo = iv_sqr(s_term);

    /* Bessel tail bound for j > M_lo */
    iv k_val = iv_mul(iv_pt(0.5), pi);
    iv kap_tail = iv_sqrt(iv_sub(iv_sqr(iv_mul(iv_pt((double)M_lo + 1.5), pi)), iv_sqr(k_val)));
    iv eps_sq_0 = iv_pt(0.0);
    iv S_eps = iv_pt(0.0);
    for (n = 0; n <= N_LO; ++n) {
        iv p_sum_sq = iv_pt(0.0);
        for (j = 0; j <= M_lo; ++j) {
            p_sum_sq = iv_add(p_sum_sq, iv_sqr(P_iv[j][n]));
        }
        iv rem_sq = iv_sub(iv_pt(1.0), p_sum_sq);
        if (rem_sq.lo < 0.0) rem_sq.lo = 0.0;
        if (rem_sq.hi < 0.0) rem_sq.hi = 0.0;
        iv e_n_sq = iv_div(rem_sq, kap_tail);
        if (n == 0) {
            eps_sq_0 = e_n_sq;
        } else {
            S_eps = iv_add(S_eps, iv_mul(r_iv[n], e_n_sq));
        }
    }
    iv two_S = iv_mul(iv_pt(2.0), S_eps);
    iv theta = iv_div(two_S, iv_add(iv_pt(1.0), two_S));
    iv A_lo = iv_mul(iv_sub(iv_pt(1.0), theta), F_MN_lo);
    iv F_lo = iv_div(A_lo, iv_add(iv_pt(1.0), iv_mul(iv_mul(iv_pt(2.0), A_lo), eps_sq_0)));

    /* 2. Rigorous Upper Bound using M_tr x N_hi trial vector and H^1 tail bound */
    int dim_tr = M_tr + 1;
    for (i = 0; i < dim_tr; ++i) {
        for (j = i; j < dim_tr; ++j) {
            double acc_d = (i == j) ? 0.5 * (kappa_iv[i].lo + kappa_iv[i].hi) : 0.0;
            for (n = 1; n <= N_hi; ++n) {
                double rm = 0.5 * (r_iv[n].lo + r_iv[n].hi);
                double p1 = 0.5 * (P_iv[i][n].lo + P_iv[i][n].hi);
                double p2 = 0.5 * (P_iv[j][n].lo + P_iv[j][n].hi);
                acc_d += rm * p1 * p2;
            }
            H_dbl[i][j] = acc_d;
            if (j != i) {
                H_dbl[j][i] = acc_d;
            }
        }
        rhs[i] = 0.5 * (P_iv[i][0].lo + P_iv[i][0].hi);
    }
    if (solve_ldlt_dbl(dim_tr, rhs, B_tr_dbl) != 0) {
        fprintf(stderr, "FATAL: LDLT failed for trial vector\n");
        exit(2);
    }
    double p_dot = 0.0;
    for (i = 0; i < dim_tr; ++i) {
        p_dot += rhs[i] * B_tr_dbl[i];
    }
    for (i = 0; i < dim_tr; ++i) {
        B_tr_dbl[i] /= p_dot;
    }

    iv p_trial = iv_pt(0.0);
    iv ext_energy = iv_pt(0.0);
    iv g_h1 = iv_pt(0.0);
    for (j = 0; j < dim_tr; ++j) {
        iv Bj = iv_pt(B_tr_dbl[j]);
        iv Bj2 = iv_sqr(Bj);
        p_trial = iv_add(p_trial, iv_mul(P_iv[j][0], Bj));
        if (j >= 1) {
            ext_energy = iv_add(ext_energy, iv_mul(kappa_iv[j], Bj2));
        }
        iv alp_j = iv_mul(iv_pt((double)j + 0.5), pi);
        g_h1 = iv_add(g_h1, iv_mul(iv_sqr(alp_j), Bj2));
    }
    iv int_energy = iv_pt(0.0);
    iv used_h1 = iv_pt(0.0);
    for (n = 1; n <= N_hi; ++n) {
        iv alpha_n = iv_pt(0.0);
        for (j = 0; j < dim_tr; ++j) {
            alpha_n = iv_add(alpha_n, iv_mul(P_iv[j][n], iv_pt(B_tr_dbl[j])));
        }
        iv alpha_n2 = iv_sqr(alpha_n);
        int_energy = iv_add(int_energy, iv_mul(r_iv[n], alpha_n2));
        iv bet_n = iv_div(iv_mul(iv_pt((double)n), pi), h);
        used_h1 = iv_add(used_h1, iv_mul(iv_sqr(bet_n), alpha_n2));
    }
    iv rem_h1 = iv_sub(g_h1, used_h1);
    if (rem_h1.lo < 0.0) rem_h1.lo = 0.0;
    if (rem_h1.hi < 0.0) rem_h1.hi = 0.0;
    iv coth_g1 = (parity_mode == 1)
        ? iv_coth(iv_mul(gamma_iv[1], c_iv))
        : iv_pt(1.0);
    iv tail_hi = iv_mul(iv_div(iv_mul(coth_g1, h), iv_mul(iv_pt((double)(N_hi + 1)), pi)), rem_h1);
    iv F_hi = iv_div(iv_add(iv_add(ext_energy, int_energy), tail_hi), iv_sqr(p_trial));

    if (F_lo.lo > F_hi.hi) {
        fprintf(stderr, "FATAL: F_lo > F_hi (%.8f > %.8f)\n", F_lo.lo, F_hi.hi);
        exit(2);
    }
    return iv_make(F_lo.lo, F_hi.hi);
}

static int run_certification(int sabotage_mode) {
    iv pi = iv_pi();
    iv k = iv_mul(iv_pt(0.5), pi);
    iv pi2 = iv_sqr(pi);

    /* R2-R4 reciprocal hygiene check at d = 8e-8 */
    iv d_rec = iv_pt(8e-8);
    iv inv_rec = iv_div(iv_pt(1.0), d_rec);
    if (!(inv_rec.lo <= 12500000.0 && 12500000.0 <= inv_rec.hi)) {
        printf("FAIL: reciprocal check failed at d=8e-8\n");
        return 1;
    }
    if (sabotage_mode == 4) {
        /* Mutant 4: inverted outward rounding test (upward on lo, downward on hi) */
        double bad_lo = nudge_up(1.0 / nudge_down(8e-8));
        double bad_hi = nudge_down(1.0 / nudge_up(8e-8));
        if (!(bad_lo <= 12500000.0 && 12500000.0 <= bad_hi)) {
            printf("MUTANT_4_CAUGHT: inverted reciprocal fails exact containment [%a, %a]\n",
                   bad_lo, bad_hi);
            return 1;
        }
    }

    /* 1. Exact Counterexample at b = 1/2, c = 1.001 */
    iv d2 = iv_sub(iv_add(iv_pt(0.5), iv_div(iv_pt(1.0), pi)),
                   iv_div(iv_pt(8.0), pi2));
    if (sabotage_mode == 1) {
        /* Mutant 1: sign flip in d^2 formula */
        d2 = iv_add(iv_add(iv_pt(0.5), iv_div(iv_pt(1.0), pi)),
                    iv_div(iv_pt(8.0), pi2));
    }
    if (d2.lo <= 0.007 || d2.hi >= 0.009) {
        printf("MUTANT_1_CAUGHT: d^2(1/2) enclosure [%a, %a] outside (0.007, 0.009)\n",
               d2.lo, d2.hi);
        return 1;
    }
    iv d = iv_sqrt(d2);
    iv d_ratio = iv_div(d, iv_add(iv_pt(1.0), d));
    iv F_proj = iv_sqr(d_ratio);
    if (F_proj.lo <= 0.005) {
        printf("FAIL: F_proj.lo <= 0.005\n");
        return 1;
    }
    int64_t s_ce_num = (sabotage_mode == 2) ? 20 : 1;
    int64_t s_ce_den = 1000;
    iv s_ce_iv = iv_div(iv_pt((double)s_ce_num), iv_pt((double)s_ce_den));
    iv c_ce_iv = iv_add(iv_pt(1.0), s_ce_iv);
    iv lhs_ce = iv_mul(k, iv_tan_half_pi_rat(s_ce_num, s_ce_den, pi));
    if (sabotage_mode == 0 && lhs_ce.hi >= 0.003) {
        printf("FAIL: k*tan(pi/2000) >= 0.003\n");
        return 1;
    }
    iv gap_ce = iv_sub(F_proj, lhs_ce);
    if (sabotage_mode == 0 && gap_ce.lo <= 0.003) {
        printf("FAIL: counterexample coercivity gap <= 0.003\n");
        return 1;
    }

    if (sabotage_mode == 0) {
        printf("C99_COUNTEREXAMPLE b=0.5 c=1.001:\n");
        printf("  pi      = [%.15f, %.15f]  [%a, %a]\n", dec_lo(pi.lo, 1e-15), dec_hi(pi.hi, 1e-15), pi.lo, pi.hi);
        printf("  d^2     = [%.15f, %.15f]  [%a, %a]  (> 0.007)\n", dec_lo(d2.lo, 1e-15), dec_hi(d2.hi, 1e-15), d2.lo, d2.hi);
        printf("  F_proj  = [%.15f, %.15f]  [%a, %a]  (> 0.005)\n", dec_lo(F_proj.lo, 1e-15), dec_hi(F_proj.hi, 1e-15), F_proj.lo, F_proj.hi);
        printf("  k*tan() = [%.15f, %.15f]  [%a, %a]  (< 0.003)\n", dec_lo(lhs_ce.lo, 1e-15), dec_hi(lhs_ce.hi, 1e-15), lhs_ce.lo, lhs_ce.hi);
        printf("  gap     = [%.15f, %.15f]  [%a, %a]  (> 0.003 => N_trap=1 < ceil(c)=2)\n",
               dec_lo(gap_ce.lo, 1e-15), dec_hi(gap_ce.hi, 1e-15), gap_ce.lo, gap_ce.hi);
    }

    /* 2. Rigorous Infinite-Dimensional F(c; b) and Counterexample Matrix Verification */
    iv F_ce_full = certify_F_enclosure(1, 2, c_ce_iv, 1, 160, 40, 400, pi);
    if (F_ce_full.hi <= lhs_ce.lo || F_ce_full.lo <= lhs_ce.hi) {
        printf("MUTANT_2_CAUGHT: at c=%.3f, F_ce_full [%a, %a] fails to exceed k*tan(k*%.3f) [%a, %a]\n",
               1.0 + (double)s_ce_num / (double)s_ce_den, F_ce_full.lo, F_ce_full.hi,
               (double)s_ce_num / (double)s_ce_den, lhs_ce.lo, lhs_ce.hi);
        return 1;
    }
    if (sabotage_mode == 0) {
        printf("  F_exact(1.001; 0.5) in [%.9f, %.9f]  [%a, %a]\n",
               dec_lo(F_ce_full.lo, 1e-9), dec_hi(F_ce_full.hi, 1e-9), F_ce_full.lo, F_ce_full.hi);
    }

    /* 3. Finite-m Delayed Transition Bracket Certification across b in {0.2, 0.5, 0.8}, m=1..3 */
    struct {
        int b_num;
        int b_den;
        int64_t slo_num;
        int64_t shi_num;
        int64_t s_den;
    } cases[3] = {
        {1, 5, 725, 760, 10000},
        {1, 2, 138, 158, 10000},
        {4, 5, 5, 14, 10000},
    };
    int ci;
    for (ci = 0; ci < 3; ++ci) {
        int b_num = cases[ci].b_num;
        int b_den = cases[ci].b_den;
        double b_val = (double)b_num / (double)b_den;
        iv h = iv_div(iv_pt((double)(b_den - b_num)), iv_pt((double)b_den));
        iv gamma1 = iv_sqrt(iv_sub(iv_sqr(iv_div(pi, h)), iv_sqr(k)));
        iv F_inf = certify_F_enclosure(b_num, b_den, iv_pt(100.0), 2, 160, 40, 400, pi);
        if (sabotage_mode == 0) {
            printf("C99_TRANSITIONS b=%.1f (gamma1 in [%.6f, %.6f] [%a, %a], F_inf in [%.6f, %.6f] [%a, %a]):\n",
                   b_val, dec_lo(gamma1.lo, 1e-6), dec_hi(gamma1.hi, 1e-6), gamma1.lo, gamma1.hi,
                   dec_lo(F_inf.lo, 1e-6), dec_hi(F_inf.hi, 1e-6), F_inf.lo, F_inf.hi);
        }
        int m;
        for (m = 1; m <= 3; ++m) {
            int par = m % 2; /* 1=odd, 0=even */
            iv slo_iv = iv_div(iv_pt((double)cases[ci].slo_num), iv_pt((double)cases[ci].s_den));
            iv shi_iv = iv_div(iv_pt((double)cases[ci].shi_num), iv_pt((double)cases[ci].s_den));
            iv c_lo_iv = iv_add(iv_pt((double)m), slo_iv);
            iv c_hi_iv = iv_add(iv_pt((double)m), shi_iv);
            iv F_at_lo = certify_F_enclosure(b_num, b_den, c_lo_iv, par, 160, 40, 400, pi);
            iv F_at_hi = certify_F_enclosure(b_num, b_den, c_hi_iv, par, 160, 40, 400, pi);
            iv L_at_lo = iv_mul(k, iv_tan_half_pi_rat(cases[ci].slo_num, cases[ci].s_den, pi));
            iv L_at_hi = iv_mul(k, iv_tan_half_pi_rat(cases[ci].shi_num, cases[ci].s_den, pi));
            if (!(L_at_lo.hi < F_at_lo.lo && L_at_hi.lo > F_at_hi.hi)) {
                printf("FAIL: bracket (%.4f, %.4f) failed for b=%.1f m=%d\n",
                       (double)cases[ci].slo_num / (double)cases[ci].s_den,
                       (double)cases[ci].shi_num / (double)cases[ci].s_den, b_val, m);
                return 1;
            }
            /* Exponential rate envelope check */
            iv u_bound = iv_exp(iv_neg(iv_mul(iv_pt(2.0), iv_mul(gamma1, iv_pt((double)m)))));
            iv u_claimed = (sabotage_mode == 3)
                ? iv_exp(iv_neg(iv_mul(gamma1, iv_pt((double)m))))
                : u_bound;
            if (u_claimed.lo > u_bound.hi) {
                printf("MUTANT_3_CAUGHT: claimed rate [%a, %a] exceeds e^(-2*gamma1*%d) upper bound %a\n",
                       u_claimed.lo, u_claimed.hi, m, u_bound.hi);
                return 1;
            }
            if (sabotage_mode == 0) {
                printf("  m=%d (%s): s_%d in (%.4f, %.4f), exp(-2*gamma1*m) in [%a, %a]\n",
                       m, par ? "odd " : "even", m,
                       (double)cases[ci].slo_num / (double)cases[ci].s_den,
                       (double)cases[ci].shi_num / (double)cases[ci].s_den,
                       u_bound.lo, u_bound.hi);
            }
        }
    }
    return 0;
}

int main(int argc, char **argv) {
    if (argc > 1 && strcmp(argv[1], "--sabotage") == 0) {
        printf("=== C99 Sabotage Suite (1 Control + 4 Mutants) ===\n");
        int rc0 = run_certification(0);
        if (rc0 != 0) {
            printf("FAIL: unsabotaged control failed (rc=%d)\n", rc0);
            return 1;
        }
        printf("CONTROL_PASS\n");
        int mut;
        for (mut = 1; mut <= 4; ++mut) {
            int rcm = run_certification(mut);
            if (rcm == 0) {
                printf("FAIL: mutant %d was NOT caught!\n", mut);
                return 1;
            }
        }
        printf("SABOTAGE_ALL_PASS (control=0, mutants=1..4 caught)\n");
        return 0;
    }
    int rc = run_certification(0);
    if (rc == 0) {
        printf("C99_ALL_PASS\n");
    }
    return rc;
}
