// 4D SU(2), Wilson weight exp(B/2 sum Tr U_p), periodic L^4. Heat bath, one symmetric sweep = two updates per link.
// Every "every" sweeps: cool a copy ncool sweeps, print Q (plaquette/clover definition) and mean plaquette after
// cooling, and mean plaquette before.
#include <math.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
typedef float R;
typedef struct {
  R w, x, y, z;
} Q;
static inline Q mul(Q a, Q b) {
  Q r = {a.w * b.w - a.x * b.x - a.y * b.y - a.z * b.z, a.w * b.x + a.x * b.w + a.y * b.z - a.z * b.y,
         a.w * b.y - a.x * b.z + a.y * b.w + a.z * b.x, a.w * b.z + a.x * b.y - a.y * b.x + a.z * b.w};
  return r;
}
static inline Q muli(Q a, Q b) { // a * b^-1
  Q r = {a.w * b.w + a.x * b.x + a.y * b.y + a.z * b.z, -a.w * b.x + a.x * b.w - a.y * b.z + a.z * b.y,
         -a.w * b.y + a.x * b.z + a.y * b.w - a.z * b.x, -a.w * b.z - a.x * b.y + a.y * b.x + a.z * b.w};
  return r;
}
static inline Q imul(Q a, Q b) { // a^-1 * b
  Q r = {a.w * b.w + a.x * b.x + a.y * b.y + a.z * b.z, a.w * b.x - a.x * b.w - a.y * b.z + a.z * b.y,
         a.w * b.y + a.x * b.z - a.y * b.w - a.z * b.x, a.w * b.z - a.x * b.y + a.y * b.x - a.z * b.w};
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
static int L;
static int V;
static int (*up)[4], (*dn)[4];
static unsigned char (*par)[4];
static double B;
static inline Q staple(Q *U, int x, int m) {
  R w = 0, X = 0, Y = 0, Z = 0;
  for (int n = 0; n < 4; n++)
    if (n != m) {
      int xm = up[x][m], xn = up[x][n], xb = dn[x][n], xmb = up[xb][m];
      Q a = muli(muli(U[4 * xm + n], U[4 * xn + m]), U[4 * x + n]);
      Q b = imul(U[4 * xmb + n], imul(U[4 * xb + m], U[4 * xb + n]));
      w += a.w + b.w;
      X += a.x + b.x;
      Y += a.y + b.y;
      Z += a.z + b.z;
    }
  Q r = {w, X, Y, Z};
  return r;
}
static inline double samp_w(double k) {
  for (;;) {
    double r1 = uni(), r2 = uni(), r3 = uni(), r4 = uni();
    double c = cos(2 * M_PI * r2);
    double l2 = -(log(r1) + c * c * log(r3)) / (2 * k);
    if (r4 * r4 <= 1 - l2) return 1 - 2 * l2;
  }
}
static void hbsweep(Q *U, int m, int p) {
  for (int x = 0; x < V; x++)
    if (par[x][m] == p) {
      Q A = staple(U, x, m);
      double n = sqrt(A.w * A.w + A.x * A.x + A.y * A.y + A.z * A.z);
      Q Ah = {A.w / n, A.x / n, A.y / n, A.z / n};
      double w = samp_w(B * n), c = 2 * uni() - 1, ph = 2 * M_PI * uni(), st = sqrt(1 - c * c), q = 1 - w * w,
             sr = q > 0 ? sqrt(q) : 0;
      Q g = {w, sr * st * cos(ph), sr * st * sin(ph), sr * c};
      Q u = muli(g, Ah);
      R nn = 1 / sqrtf(u.w * u.w + u.x * u.x + u.y * u.y + u.z * u.z);
      u.w *= nn;
      u.x *= nn;
      u.y *= nn;
      u.z *= nn;
      U[4 * x + m] = u;
    }
}
static void cool(Q *U) {
  for (int m = 0; m < 4; m++)
    for (int p = 0; p < 2; p++)
      for (int x = 0; x < V; x++)
        if (par[x][m] == p) {
          Q A = staple(U, x, m);
          R n = 1 / sqrtf(A.w * A.w + A.x * A.x + A.y * A.y + A.z * A.z);
          Q u = {A.w * n, -A.x * n, -A.y * n, -A.z * n};
          U[4 * x + m] = u;
        }
}
static double plaq(Q *U) {
  double t = 0;
  for (int x = 0; x < V; x++)
    for (int m = 0; m < 4; m++)
      for (int n = m + 1; n < 4; n++) {
        Q a = mul(U[4 * x + m], U[4 * up[x][m] + n]);
        Q b = mul(U[4 * x + n], U[4 * up[x][n] + m]);
        t += a.w * b.w + a.x * b.x + a.y * b.y + a.z * b.z;
      }
  return t / (6.0 * V);
}
static double topo(Q *U) { // clover: Q = -(1/(32 pi^2)) sum eps tr F F ; F from 4 leaves
  double q = 0;
  for (int x = 0; x < V; x++) {
    double F[4][4][3];
    for (int m = 0; m < 4; m++)
      for (int n = m + 1; n < 4; n++) {
        int xm = up[x][m], xn = up[x][n], xbm = dn[x][m], xbn = dn[x][n];
        Q a = mul(mul(U[4 * x + m], U[4 * xm + n]),
                  (Q){U[4 * xn + m].w, -U[4 * xn + m].x, -U[4 * xn + m].y, -U[4 * xn + m].z});
        a = muli(a, U[4 * x + n]);
        int xnbm = dn[xn][m];
        Q b = muli(U[4 * x + n], U[4 * xnbm + m]);
        b = muli(b, U[4 * xbm + n]);
        b = mul(b, U[4 * xbm + m]);
        int xbmbn = dn[xbm][n];
        Q c = imul(U[4 * xbm + m], imul(U[4 * xbmbn + n], U[4 * xbmbn + m]));
        c = mul(c, U[4 * xbn + n]);
        int xmbn = dn[xm][n];
        Q d = imul(U[4 * xbn + n], U[4 * xbn + m]);
        d = mul(d, U[4 * xmbn + n]);
        d = muli(d, U[4 * x + m]);
        F[m][n][0] = 0.25 * (a.x + b.x + c.x + d.x);
        F[m][n][1] = 0.25 * (a.y + b.y + c.y + d.y);
        F[m][n][2] = 0.25 * (a.z + b.z + c.z + d.z);
      }
    for (int k = 0; k < 3; k++) q += F[0][1][k] * F[2][3][k] - F[0][2][k] * F[1][3][k] + F[0][3][k] * F[1][2][k];
  }
  // F here is imaginary quaternion part: U = exp(i F^a sigma^a/2) -> part = F^a/2 ; Q = (1/(8 pi^2)) sum eps/4
  // F^aF^a... = (1/(32pi^2)) eps F^a F^a = (1/(4 pi^2)) sum F01F23.. = (1/pi^2)*parts
  return q / (M_PI * M_PI);
}
int main(int argc, char **argv) {
  L = atoi(argv[1]);
  B = atof(argv[2]);
  int therm = atoi(argv[3]);
  int ns = atoi(argv[4]);
  int every = atoi(argv[5]);
  int nc = atoi(argv[6]);
  seedr(atoll(argv[7]));
  V = L * L * L * L;
  Q *U = malloc(sizeof(Q) * 4 * V), *W = malloc(sizeof(Q) * 4 * V);
  up = malloc(sizeof(int) * 4 * V);
  dn = malloc(sizeof(int) * 4 * V);
  par = malloc(4 * V);
  for (int x = 0; x < V; x++) {
    int c[4], y = x, tot = 0;
    for (int i = 0; i < 4; i++) {
      c[i] = y % L;
      y /= L;
      tot += c[i];
    }
    int st = 1;
    for (int i = 0; i < 4; i++) {
      up[x][i] = x + ((c[i] + 1) % L - c[i]) * st;
      dn[x][i] = x + ((c[i] + L - 1) % L - c[i]) * st;
      par[x][i] = (tot - c[i]) % 2;
      st *= L;
    }
  }
  // parity must exclude links in same direction m sharing a plaquette: neighbours in n != m differ in parity of the
  // other coordinates. ok
  int hot = atoi(argv[7]) % 2;
  for (int i = 0; i < 4 * V; i++) {
    if (hot) {
      double a[4], n = 0;
      for (int j = 0; j < 4; j++) {
        a[j] = sqrt(-2 * log(uni())) * cos(2 * M_PI * uni());
        n += a[j] * a[j];
      }
      n = 1 / sqrt(n);
      U[i] = (Q){a[0] * n, a[1] * n, a[2] * n, a[3] * n};
    } else
      U[i] = (Q){1, 0, 0, 0};
  }
  for (int t = -therm; t < ns; t++) {
    for (int k = 0; k < 8; k++) hbsweep(U, k / 2, k % 2);
    if (t >= 0 && t % every == 0) {
      double p0 = plaq(U);
      memcpy(W, U, sizeof(Q) * 4 * V);
      for (int i = 0; i < nc; i++) cool(W);
      double q1 = topo(W), e1 = plaq(W);
      for (int i = 0; i < 2 * nc; i++) cool(W);
      printf("%d %.8f %.5f %.9f %.5f %.9f\n", t, p0, q1, 1 - e1, topo(W), 1 - plaq(W));
      fflush(stdout);
    }
  }
}
