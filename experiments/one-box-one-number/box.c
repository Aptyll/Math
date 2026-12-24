/* Average square on a periodic L^4 grid, for SU(2) or U(1), Wilson's rule.

   Weight of a configuration: exp(-beta * sum over squares of (1 - s)),
   where s is half the trace of the four turns around a square for SU(2),
   and the cosine of the total angle for U(1).

   Every link update also gives an unbiased estimate of s: hold the other
   links still and average over this one exactly. That average is
   k R(beta k), where k is the size of the sum of staples and
   R = I2/I1 for SU(2), I1/I0 for U(1).

   Usage: ./box group L beta seconds seed
   group is su2 or u1. Prints: group L beta mean error tau sweeps           */

#include <math.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>

/* ---- random numbers: xoshiro256++ seeded by splitmix64 ---- */
static uint64_t st[4];
static uint64_t rotl(uint64_t x, int k) { return (x << k) | (x >> (64 - k)); }
static uint64_t next64(void) {
  uint64_t r = rotl(st[0] + st[3], 23) + st[0], t = st[1] << 17;
  st[2] ^= st[0]; st[3] ^= st[1]; st[1] ^= st[2]; st[0] ^= st[3];
  st[2] ^= t; st[3] = rotl(st[3], 45);
  return r;
}
static double rnd(void) { return ((next64() >> 12) + 0.5) * 0x1p-52; }
static void seed_rng(uint64_t s) {
  for (int i = 0; i < 4; i++) {
    uint64_t z = (s += 0x9e3779b97f4a7c15ULL);
    z = (z ^ (z >> 30)) * 0xbf58476d1ce4e5b9ULL;
    z = (z ^ (z >> 27)) * 0x94d049bb133111ebULL;
    st[i] = z ^ (z >> 31);
  }
}

/* ---- grid ---- */
static int L, V;
static int *up, *dn; /* up[4*x+mu] is the site one step forward */
static void make_grid(void) {
  V = L * L * L * L;
  up = malloc(sizeof(int) * 4 * V);
  dn = malloc(sizeof(int) * 4 * V);
  int stride[4] = {1, L, L * L, L * L * L};
  for (int x = 0; x < V; x++)
    for (int m = 0; m < 4; m++) {
      int c = (x / stride[m]) % L;
      up[4 * x + m] = x + (((c + 1) % L) - c) * stride[m];
      dn[4 * x + m] = x + (((c + L - 1) % L) - c) * stride[m];
    }
}

/* ---- table of the exact one-link average R(z) ---- */
#define NT 32768
static double tab[NT + 2], zmax;
static double ratio(int nu, double z) { /* I_nu(z)/I_(nu-1)(z), continued fraction */
  if (z < 1e-12) return 0;
  double f = 0;
  for (int n = nu + 60 + (int)(2 * z); n >= nu; n--) f = 1.0 / (2.0 * n / z + f);
  return f;
}
static void make_table(int nu, double zm) {
  zmax = zm;
  for (int i = 0; i < NT + 2; i++) tab[i] = ratio(nu, zm * i / NT);
}
static inline double R(double z) {
  double t = z / zmax * NT;
  int i = (int)t;
  return tab[i] + (t - i) * (tab[i + 1] - tab[i]);
}

/* ---- SU(2): quaternions a0 + i a.sigma ---- */
typedef struct { double a, b, c, d; } Q;
static inline Q mul(Q p, Q q) {
  Q r = {p.a * q.a - p.b * q.b - p.c * q.c - p.d * q.d,
         p.a * q.b + p.b * q.a - p.c * q.d + p.d * q.c,
         p.a * q.c + p.c * q.a - p.d * q.b + p.b * q.d,
         p.a * q.d + p.d * q.a - p.b * q.c + p.c * q.b};
  return r;
}
static inline Q dag(Q p) { Q r = {p.a, -p.b, -p.c, -p.d}; return r; }
static Q *U;

static inline Q staple2(int x, int m) {
  Q s = {0, 0, 0, 0};
  int xm = up[4 * x + m];
  for (int n = 0; n < 4; n++) {
    if (n == m) continue;
    int xn = up[4 * x + n], yn = dn[4 * x + n], xmyn = dn[4 * xm + n];
    Q p = mul(mul(U[4 * xm + n], dag(U[4 * xn + m])), dag(U[4 * x + n]));
    Q q = mul(mul(dag(U[4 * xmyn + n]), dag(U[4 * yn + m])), U[4 * yn + n]);
    s.a += p.a + q.a; s.b += p.b + q.b; s.c += p.c + q.c; s.d += p.d + q.d;
  }
  return s;
}

/* One pass over all links. heat=1: draw the link fresh. heat=0: reflect it. */
static double sweep2(double beta, int heat) {
  double sum = 0;
  for (int x = 0; x < V; x++)
    for (int m = 0; m < 4; m++) {
      Q s = staple2(x, m);
      double k = sqrt(s.a * s.a + s.b * s.b + s.c * s.c + s.d * s.d);
      sum += k * R(beta * k);
      Q v = {s.a / k, -s.b / k, -s.c / k, -s.d / k}; /* inverse direction */
      Q w;
      if (heat) { /* draw g with weight exp(beta k g0), then U = g v */
        double al = beta * k, g0;
        if (al > 1.5) { /* Kennedy and Pendleton */
          double d;
          do {
            double c = cos(2 * M_PI * rnd());
            d = -(log(rnd()) + log(rnd()) * c * c) / al;
          } while (pow(rnd(), 2) > 1 - 0.5 * d);
          g0 = 1 - d;
        } else { /* Creutz */
          double e = exp(-2 * al);
          do g0 = 1 + log(e + rnd() * (1 - e)) / al;
          while (rnd() > sqrt(1 - g0 * g0));
        }
        double r = sqrt(fmax(0, 1 - g0 * g0)), z = 2 * rnd() - 1, ph = 2 * M_PI * rnd();
        double t = r * sqrt(1 - z * z);
        Q g = {g0, t * cos(ph), t * sin(ph), r * z};
        w = mul(g, v);
      } else {
        w = mul(mul(v, dag(U[4 * x + m])), v);
      }
      double n = 1 / sqrt(w.a * w.a + w.b * w.b + w.c * w.c + w.d * w.d);
      w.a *= n; w.b *= n; w.c *= n; w.d *= n;
      U[4 * x + m] = w;
    }
  return sum / (24.0 * V);
}

/* ---- U(1): angles ---- */
static double *A;
static double sweep1(double beta, int heat) {
  double sum = 0;
  for (int x = 0; x < V; x++)
    for (int m = 0; m < 4; m++) {
      double c = 0, s = 0;
      int xm = up[4 * x + m];
      for (int n = 0; n < 4; n++) {
        if (n == m) continue;
        int xn = up[4 * x + n], yn = dn[4 * x + n], xmyn = dn[4 * xm + n];
        double p = A[4 * xm + n] - A[4 * xn + m] - A[4 * x + n];
        double q = -A[4 * xmyn + n] - A[4 * yn + m] + A[4 * yn + n];
        c += cos(p) + cos(q); s += sin(p) + sin(q);
      }
      double k = sqrt(c * c + s * s), f = -atan2(s, c), t;
      sum += k * R(beta * k);
      if (heat) { /* Best and Fisher: angle d from f with weight exp(beta k cos d) */
        double al = beta * k;
        if (al < 1e-3) {
          do t = M_PI * (2 * rnd() - 1); while (rnd() > exp(al * (cos(t) - 1)));
        } else {
          double tau = 1 + sqrt(1 + 4 * al * al), rho = (tau - sqrt(2 * tau)) / (2 * al);
          double r = (1 + rho * rho) / (2 * rho), g, cc;
          do {
            double z = cos(M_PI * rnd());
            g = (1 + r * z) / (r + z);
            cc = al * (r - g);
            double u = rnd();
            if (cc * (2 - cc) > u || log(cc / u) + 1 >= cc) break;
          } while (1);
          if (g > 1) g = 1;
          if (g < -1) g = -1;
          t = acos(g);
          if (rnd() < 0.5) t = -t;
        }
        A[4 * x + m] = remainder(f + t, 2 * M_PI);
      } else {
        A[4 * x + m] = remainder(2 * f - A[4 * x + m], 2 * M_PI);
      }
    }
  return sum / (24.0 * V);
}

static double now(void) {
  struct timespec t;
  clock_gettime(CLOCK_MONOTONIC, &t);
  return t.tv_sec + 1e-9 * t.tv_nsec;
}

int main(int argc, char **argv) {
  if (argc < 6) { fprintf(stderr, "usage: box su2|u1 L beta seconds seed\n"); return 1; }
  int su2 = !strcmp(argv[1], "su2");
  L = atoi(argv[2]);
  double beta = atof(argv[3]), seconds = atof(argv[4]);
  seed_rng(strtoull(argv[5], 0, 10));
  make_grid();
  make_table(su2 ? 2 : 1, 6.0 * beta + 1e-9);
  if (su2) {
    U = malloc(sizeof(Q) * 4 * V);
    for (int i = 0; i < 4 * V; i++) U[i] = (Q){1, 0, 0, 0};
  } else {
    A = calloc(4 * V, sizeof(double));
  }
  /* one measurement = one heat pass and two reflection passes, averaged */
  size_t cap = 1 << 16, n = 0;
  double *h = malloc(sizeof(double) * cap);
  double t0 = now(), warm = 0.1 * seconds;
  long done = 0;
  while (1) {
    double e = 0;
    for (int j = 0; j < 3; j++) e += su2 ? sweep2(beta, j == 0) : sweep1(beta, j == 0);
    done++;
    double t = now() - t0;
    if (t < warm || done < 200) continue; /* settle first */
    if (n == cap) h = realloc(h, sizeof(double) * (cap *= 2));
    h[n++] = e / 3;
    if (t > seconds && n >= 256) break;
  }
  double mean = 0, var = 0;
  for (size_t i = 0; i < n; i++) mean += h[i];
  mean /= n;
  for (size_t i = 0; i < n; i++) var += (h[i] - mean) * (h[i] - mean);
  var /= n;
  /* error bar: cut the run into 64 long blocks and compare them */
  int B = 64;
  size_t b = n / B;
  double s2 = 0, mm = 0, bl[64];
  for (int i = 0; i < B; i++) {
    bl[i] = 0;
    for (size_t j = 0; j < b; j++) bl[i] += h[i * b + j];
    bl[i] /= b;
    mm += bl[i] / B;
  }
  for (int i = 0; i < B; i++) s2 += (bl[i] - mm) * (bl[i] - mm);
  double err = sqrt(s2 / (B * (B - 1.0)));
  double tau = 0.5 * err * err * n / (var > 0 ? var : 1);
  printf("%s %d %.6f %.10f %.3e %.2f %zu\n", argv[1], L, beta, mean, err, tau, n);
  return 0;
}
