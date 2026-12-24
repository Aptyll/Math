// 2D SU(2) lattice gauge theory in a free box, exact sampling (independent plaquettes, comb gauge).
// Trial functions f_i = sum over positions of (1/2)Tr of an a_i x b_i rectangle loop (both orientations of shape).
// Accumulates G_ij = Cov(f_i,f_j), D_ij = E sum_links <grad_e f_i, grad_e f_j> in the unit-S^3 metric.
#include <math.h>
#include <omp.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
typedef struct {
  double w, x, y, z;
} Q;
static inline Q mul(Q a, Q b) {
  Q r = {a.w * b.w - a.x * b.x - a.y * b.y - a.z * b.z, a.w * b.x + a.x * b.w + a.y * b.z - a.z * b.y,
         a.w * b.y - a.x * b.z + a.y * b.w + a.z * b.x, a.w * b.z + a.x * b.y - a.y * b.x + a.z * b.w};
  return r;
}
static inline Q inv(Q a) {
  Q r = {a.w, -a.x, -a.y, -a.z};
  return r;
}
typedef struct {
  unsigned long long s[4];
} RNG;
static inline unsigned long long rotl(unsigned long long x, int k) { return (x << k) | (x >> (64 - k)); }
static inline double uni(RNG *r) {
  unsigned long long *s = r->s;
  unsigned long long res = rotl(s[1] * 5, 7) * 9, t = s[1] << 17;
  s[2] ^= s[0];
  s[3] ^= s[1];
  s[1] ^= s[2];
  s[0] ^= s[3];
  s[2] ^= t;
  s[3] = rotl(s[3], 45);
  return ((res >> 11) + 0.5) * 0x1.0p-53;
}
static void seedr(RNG *r, unsigned long long z) {
  for (int i = 0; i < 4; i++) {
    z += 0x9e3779b97f4a7c15ULL;
    unsigned long long y = z;
    y = (y ^ (y >> 30)) * 0xbf58476d1ce4e5b9ULL;
    y = (y ^ (y >> 27)) * 0x94d049bb133111ebULL;
    r->s[i] = y ^ (y >> 31);
  }
}
static double *cdf;
static int NT = 20000;
static double samp_theta(RNG *r) {
  double u = uni(r);
  int lo = 0, hi = NT;
  while (hi - lo > 1) {
    int m = (lo + hi) / 2;
    if (cdf[m] > u)
      hi = m;
    else
      lo = m;
  }
  double f = (u - cdf[lo]) / (cdf[hi] - cdf[lo]);
  return (lo + f) * M_PI / NT;
}
int main(int argc, char **argv) {
  double B = atof(argv[1]);
  int L = atoi(argv[2]);
  int NS = atoi(argv[3]);
  int nb = argc - 4;
  int *ra = malloc(sizeof(int) * nb), *rb = malloc(sizeof(int) * nb);
  for (int i = 0; i < nb; i++) sscanf(argv[4 + i], "%dx%d", &ra[i], &rb[i]);
  cdf = malloc(sizeof(double) * (NT + 1));
  cdf[0] = 0;
  for (int i = 1; i <= NT; i++) {
    double t = (i - 0.5) * M_PI / NT;
    cdf[i] = cdf[i - 1] + sin(t) * sin(t) * exp(B * (cos(t) - 1));
  }
  for (int i = 0; i <= NT; i++) cdf[i] /= cdf[NT];
  double *G = calloc(nb * nb, sizeof(double)), *D = calloc(nb * nb, sizeof(double)), *M = calloc(nb, sizeof(double));
  double *F = malloc(sizeof(double) * NS * nb);
#pragma omp parallel
  {
    RNG r;
    seedr(&r, 12345 + 7919ULL * omp_get_thread_num() + (unsigned long long)(B * 1000));
    int W = L + 1;
    Q *H = malloc(sizeof(Q) * L * W);
    Q *V = malloc(sizeof(Q) * W * L);
    // H[x+L*y], x<L,y<=L ; V[x+W*y], x<=L,y<L
    double *gH = malloc(sizeof(double) * 3 * L * W * nb), *gV = malloc(sizeof(double) * 3 * W * L * nb);
    double *Dl = calloc(nb * nb, sizeof(double));
#pragma omp for schedule(dynamic, 4)
    for (int s = 0; s < NS; s++) {
      for (int i = 0; i < W * L; i++) {
        Q one = {1, 0, 0, 0};
        V[i] = one;
      }
      for (int x = 0; x < L; x++) {
        Q one = {1, 0, 0, 0};
        H[x] = one;
        for (int y = 0; y < L; y++) {
          double t = samp_theta(&r);
          double c = 2 * uni(&r) - 1, ph = 2 * M_PI * uni(&r), st = sqrt(1 - c * c);
          Q g = {cos(t), sin(t) * st * cos(ph), sin(t) * st * sin(ph), sin(t) * c};
          H[x + L * (y + 1)] = mul(inv(g), H[x + L * y]);
        }
      }
      // random gauge transformation not needed (gradients are gauge covariant)
      memset(gH, 0, sizeof(double) * 3 * L * W * nb);
      memset(gV, 0, sizeof(double) * 3 * W * L * nb);
      for (int b = 0; b < nb; b++) {
        double tot = 0;
        for (int o = 0; o < (ra[b] == rb[b] ? 1 : 2); o++) {
          int a = o ? rb[b] : ra[b], c = o ? ra[b] : rb[b];
          for (int y0 = 0; y0 + c <= L; y0++)
            for (int x0 = 0; x0 + a <= L; x0++) {
              Q U = {1, 0, 0, 0};
              for (int x = x0; x < x0 + a; x++) U = mul(U, H[x + L * y0]);
              for (int y = y0; y < y0 + c; y++) U = mul(U, V[x0 + a + W * y]);
              for (int x = x0 + a - 1; x >= x0; x--) U = mul(U, inv(H[x + L * (y0 + c)]));
              for (int y = y0 + c - 1; y >= y0; y--) U = mul(U, inv(V[x0 + W * y]));
              tot += U.w;
              // gradient: at link e traversed forward, U based at start: d/ds Re(e^{sX}U) = -X.Im U ; traversed
              // backward: U based at start-of-link after traversal ... U -> U' e^{-sX}: +X.Im
              Q C = U;
              for (int x = x0; x < x0 + a; x++) {
                double *g = gH + 3 * nb * (x + L * y0) + 3 * b;
                g[0] -= C.x;
                g[1] -= C.y;
                g[2] -= C.z;
                Q u = H[x + L * y0];
                C = mul(mul(inv(u), C), u);
              }
              for (int y = y0; y < y0 + c; y++) {
                double *g = gV + 3 * nb * (x0 + a + W * y) + 3 * b;
                g[0] -= C.x;
                g[1] -= C.y;
                g[2] -= C.z;
                Q u = V[x0 + a + W * y];
                C = mul(mul(inv(u), C), u);
              }
              for (int x = x0 + a - 1; x >= x0; x--) {
                Q u = H[x + L * (y0 + c)];
                C = mul(mul(u, C), inv(u));
                double *g = gH + 3 * nb * (x + L * (y0 + c)) + 3 * b;
                g[0] += C.x;
                g[1] += C.y;
                g[2] += C.z;
              }
              for (int y = y0 + c - 1; y >= y0; y--) {
                Q u = V[x0 + W * y];
                C = mul(mul(u, C), inv(u));
                double *g = gV + 3 * nb * (x0 + W * y) + 3 * b;
                g[0] += C.x;
                g[1] += C.y;
                g[2] += C.z;
              }
            }
        }
        F[s * nb + b] = tot;
      }
      for (int e = 0; e < L * W; e++)
        for (int i = 0; i < nb; i++)
          for (int j = 0; j <= i; j++) {
            double *p = gH + 3 * nb * e + 3 * i, *q = gH + 3 * nb * e + 3 * j;
            Dl[i * nb + j] += p[0] * q[0] + p[1] * q[1] + p[2] * q[2];
            p = gV + 3 * nb * e + 3 * i;
            q = gV + 3 * nb * e + 3 * j;
            Dl[i * nb + j] += p[0] * q[0] + p[1] * q[1] + p[2] * q[2];
          }
    }
#pragma omp critical
    for (int i = 0; i < nb * nb; i++) D[i] += Dl[i];
  }
  for (int s = 0; s < NS; s++)
    for (int i = 0; i < nb; i++) M[i] += F[s * nb + i] / NS;
  for (int s = 0; s < NS; s++)
    for (int i = 0; i < nb; i++)
      for (int j = 0; j <= i; j++) G[i * nb + j] += (F[s * nb + i] - M[i]) * (F[s * nb + j] - M[j]) / (NS - 1);
  printf("%g %d %d %d\n", B, L, NS, nb);
  for (int i = 0; i < nb; i++) printf("%d %d %.12g\n", ra[i], rb[i], M[i]);
  for (int i = 0; i < nb; i++) {
    for (int j = 0; j < nb; j++) printf("%.12g ", i >= j ? G[i * nb + j] : G[j * nb + i]);
    printf("\n");
  }
  for (int i = 0; i < nb; i++) {
    for (int j = 0; j < nb; j++) printf("%.12g ", (i >= j ? D[i * nb + j] : D[j * nb + i]) / NS);
    printf("\n");
  }
}
