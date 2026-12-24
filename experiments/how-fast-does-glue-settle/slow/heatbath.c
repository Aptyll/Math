// SU(2) heat bath in D dimensions (periodic L^D), weight exp(B/2 sum Tr U_p). Symmetric sweeps E1..Ec..E1 so the
// transfer operator is self-adjoint and positive. Writes zero-momentum square loops R=1..Rmax each sweep.
#include <math.h>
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
static unsigned long long s[4];
static inline unsigned long long rotl(unsigned long long x, int k) { return (x << k) | (x >> (64 - k)); }
static inline double uni() {
  unsigned long long res = rotl(s[1] * 5, 7) * 9, t = s[1] << 17;
  s[2] ^= s[0];
  s[3] ^= s[1];
  s[1] ^= s[2];
  s[0] ^= s[3];
  s[2] ^= t;
  s[3] = rotl(s[3], 45);
  return ((res >> 11) + 0.5) * 0x1.0p-53;
}
static void seedr(unsigned long long z) {
  for (int i = 0; i < 4; i++) {
    z += 0x9e3779b97f4a7c15ULL;
    unsigned long long y = z;
    y = (y ^ (y >> 30)) * 0xbf58476d1ce4e5b9ULL;
    y = (y ^ (y >> 27)) * 0x94d049bb133111ebULL;
    s[i] = y ^ (y >> 31);
  }
}
int D, L;
long V;
Q *U;
int *up, *dn;
// weight exp(k * w0) sin^2 : Kennedy-Pendleton / Creutz
static inline double samp_w(double k) {
  if (k > 1.68) {
    for (;;) {
      double r1 = uni(), r2 = uni(), r3 = uni(), r4 = uni();
      double c = cos(2 * M_PI * r2);
      double l2 = -(log(r1) + c * c * log(r3)) / (2 * k);
      if (r4 * r4 <= 1 - l2) return 1 - 2 * l2;
    }
  }
  double e = exp(-2 * k);
  for (;;) {
    double x = uni() * (1 - e) + e;
    double w = 1 + log(x) / k;
    if (uni() <= sqrt(1 - w * w > 0 ? 1 - w * w : 0)) return w;
  }
}
static double B;
static void upd(long x, int m) {
  Q A = {0, 0, 0, 0};
  for (int n = 0; n < D; n++)
    if (n != m) {
      // staple: U_m(x) U_n(x+m) U_m(x+n)^-1 U_n(x)^-1
      long xm = up[x * D + m], xn = up[x * D + n];
      Q a = mul(mul(U[xm * D + n], inv(U[xn * D + m])), inv(U[x * D + n]));
      long xb = dn[x * D + n];
      long xmb = up[xb * D + m];
      Q b = mul(mul(inv(U[xmb * D + n]), inv(U[xb * D + m])), U[xb * D + n]);
      A.w += a.w + b.w;
      A.x += a.x + b.x;
      A.y += a.y + b.y;
      A.z += a.z + b.z;
    }
  double n = sqrt(A.w * A.w + A.x * A.x + A.y * A.y + A.z * A.z);
  Q Ah = {A.w / n, A.x / n, A.y / n, A.z / n};
  double w = samp_w(B * n);
  double c = 2 * uni() - 1, ph = 2 * M_PI * uni(), st = sqrt(1 - c * c), sr = sqrt(1 - w * w > 0 ? 1 - w * w : 0);
  Q g = {w, sr * st * cos(ph), sr * st * sin(ph), sr * c};
  U[x * D + m] = mul(g, inv(Ah));
}
int main(int argc, char **argv) {
  D = atoi(argv[1]);
  L = atoi(argv[2]);
  B = atof(argv[3]);
  int therm = atoi(argv[4]), ns = atoi(argv[5]), Rm = atoi(argv[6]);
  seedr(atoll(argv[7]));
  V = 1;
  for (int i = 0; i < D; i++) V *= L;
  U = malloc(sizeof(Q) * V * D);
  up = malloc(sizeof(int) * V * D);
  dn = malloc(sizeof(int) * V * D);
  int *par = malloc(sizeof(int) * V * D);
  for (long x = 0; x < V; x++) {
    long y = x, st = 1;
    int c[8];
    int tot = 0;
    for (int i = 0; i < D; i++) {
      c[i] = y % L;
      y /= L;
      tot += c[i];
    }
    st = 1;
    for (int i = 0; i < D; i++) {
      up[x * D + i] = x + ((c[i] + 1) % L - c[i]) * st;
      dn[x * D + i] = x + ((c[i] + L - 1) % L - c[i]) * st;
      par[x * D + i] = (tot - c[i]) % 2;
      st *= L;
    }
  }
  for (long i = 0; i < V * D; i++) {
    Q o = {1, 0, 0, 0};
    U[i] = o;
  }
  int nc = 2 * D;
  Q *ln = malloc(sizeof(Q) * V * D), *ln2 = malloc(sizeof(Q) * V * D);
  for (int t = -therm; t < ns; t++) {
    for (int k = 0; k < 2 * nc - 1; k++) {
      int c = k < nc ? k : 2 * nc - 2 - k;
      int m = c / 2, p = c % 2;
      for (long x = 0; x < V; x++)
        if (par[x * D + m] == p) upd(x, m);
    }
    if (t >= 0) {
      memcpy(ln, U, sizeof(Q) * V * D);
      // far[x*D+n] = x + R n
      static int *far = 0;
      if (!far) far = malloc(sizeof(int) * V * D);
      memcpy(far, up, sizeof(int) * V * D);
      for (int R = 1; R <= Rm; R++) {
        double tot = 0;
        for (long x = 0; x < V; x++)
          for (int m = 0; m < D; m++)
            for (int n = m + 1; n < D; n++) {
              Q a = mul(ln[x * D + m], ln[(long)far[x * D + m] * D + n]);
              Q b = mul(ln[x * D + n], ln[(long)far[x * D + n] * D + m]);
              tot += a.w * b.w + a.x * b.x + a.y * b.y + a.z * b.z;
            }
        printf("%.10g ", tot / (V * D * (D - 1) / 2));
        if (R < Rm) {
          for (long x = 0; x < V; x++)
            for (int m = 0; m < D; m++) ln2[x * D + m] = mul(ln[x * D + m], U[(long)far[x * D + m] * D + m]);
          Q *tp = ln;
          ln = ln2;
          ln2 = tp;
          for (long x = 0; x < V; x++)
            for (int m = 0; m < D; m++) far[x * D + m] = up[(long)far[x * D + m] * D + m];
        }
      }
      printf("\n");
    }
  }
}
