// Pure SU(2) lattice gauge theory in D = 2, 3 or 4 dimensions (Wilson action).
//
//   S = beta * sum over plaquettes of (1 - 1/2 Re Tr U_p)
//
// Configurations are generated with Kennedy-Pendleton heatbath plus
// microcanonical overrelaxation. With "measure" on (D >= 3), the program also
// records correlators of
//   * 0++ glueball operators: smeared square Wilson loops, and
//   * smeared spatial Polyakov loops, whose decay gives the string tension.
//
// Direction D-1 is "time". Output is one text line per bin (see print_bin), so
// that analyze.py can do a jackknife. Usage:
//
//   lattice D L T beta therm nmeas bins sep nor seed [smear levels...]
//
// Leaving out the smear levels measures the plaquette only.
#include <algorithm>
#include <array>
#include <cmath>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <vector>

struct Rng {  // xoshiro256++, seeded with splitmix64
  uint64_t s[4];
  explicit Rng(uint64_t seed) {
    for (auto& w : s) {
      uint64_t z = (seed += 0x9e3779b97f4a7c15ULL);
      z = (z ^ (z >> 30)) * 0xbf58476d1ce4e5b9ULL;
      z = (z ^ (z >> 27)) * 0x94d049bb133111ebULL;
      w = z ^ (z >> 31);
    }
  }
  static uint64_t rotl(uint64_t x, int k) { return (x << k) | (x >> (64 - k)); }
  uint64_t next() {
    const uint64_t r = rotl(s[0] + s[3], 23) + s[0], t = s[1] << 17;
    s[2] ^= s[0]; s[3] ^= s[1]; s[1] ^= s[2]; s[0] ^= s[3];
    s[2] ^= t; s[3] = rotl(s[3], 45);
    return r;
  }
  double open01() { return ((next() >> 11) + 0.5) * 0x1.0p-53; }  // in (0,1)
};

// An SU(2) matrix a0 + i a.sigma stored as a quaternion. 1/2 Tr = a0.
struct Q { double a, b, c, d; };
static inline Q mul(const Q& x, const Q& y) {
  return {x.a * y.a - x.b * y.b - x.c * y.c - x.d * y.d,
          x.a * y.b + x.b * y.a - x.c * y.d + x.d * y.c,
          x.a * y.c + x.c * y.a - x.d * y.b + x.b * y.d,
          x.a * y.d + x.d * y.a - x.b * y.c + x.c * y.b};
}
static inline Q dag(const Q& x) { return {x.a, -x.b, -x.c, -x.d}; }
static inline Q add(const Q& x, const Q& y) { return {x.a + y.a, x.b + y.b, x.c + y.c, x.d + y.d}; }
static inline Q scale(double k, const Q& x) { return {k * x.a, k * x.b, k * x.c, k * x.d}; }
static inline double norm(const Q& x) { return std::sqrt(x.a * x.a + x.b * x.b + x.c * x.c + x.d * x.d); }

struct Lattice {
  int D, L, T, V, slice;       // slice = number of sites in one time slice
  std::vector<int> up, dn;     // neighbours, indexed [site * D + mu]
  std::vector<Q> U;            // links, indexed [site * D + mu]
  Rng rng;
  Lattice(int D_, int L_, int T_, uint64_t seed) : D(D_), L(L_), T(T_), rng(seed) {
    slice = 1;
    for (int i = 0; i < D - 1; i++) slice *= L;
    V = slice * T;
    up.resize(V * D); dn.resize(V * D);
    for (int x = 0; x < V; x++) {
      int stride = 1;
      for (int mu = 0; mu < D; mu++) {
        const int n = mu == D - 1 ? T : L, c = (x / stride) % n;
        up[x * D + mu] = x + (c == n - 1 ? 1 - n : 1) * stride;
        dn[x * D + mu] = x + (c == 0 ? n - 1 : -1) * stride;
        stride *= n;
      }
    }
    U.assign(V * D, Q{1, 0, 0, 0});  // cold start
  }

  Q staples(int x, int mu) const {  // sum A such that the action holds -beta/2 Tr(U A)
    Q A{0, 0, 0, 0};
    const int xm = up[x * D + mu];
    for (int nu = 0; nu < D; nu++) {
      if (nu == mu) continue;
      const int xn = up[x * D + nu], y = dn[x * D + nu], ym = up[y * D + mu];
      A = add(A, mul(mul(U[xm * D + nu], dag(U[xn * D + mu])), dag(U[x * D + nu])));
      A = add(A, mul(mul(dag(U[ym * D + nu]), dag(U[y * D + mu])), U[y * D + nu]));
    }
    return A;
  }

  void heatbath(double beta) {
    for (int x = 0; x < V; x++)
      for (int mu = 0; mu < D; mu++) {
        const Q A = staples(x, mu);
        const double k = norm(A), alpha = beta * k;
        double delta, r;
        do {
          const double c = std::cos(2 * M_PI * rng.open01());
          delta = -(std::log(rng.open01()) + c * c * std::log(rng.open01())) / alpha;
          r = rng.open01();
        } while (r * r > 1 - 0.5 * delta);
        const double a0 = 1 - delta, rad = std::sqrt(std::max(0.0, 1 - a0 * a0));
        const double cz = 2 * rng.open01() - 1, sz = std::sqrt(1 - cz * cz), ph = 2 * M_PI * rng.open01();
        const Q X{a0, rad * sz * std::cos(ph), rad * sz * std::sin(ph), rad * cz};
        const Q u = mul(X, scale(1 / k, dag(A)));
        U[x * D + mu] = scale(1 / norm(u), u);
      }
  }

  void overrelax() {  // U -> V^dag U^dag V^dag keeps the action exactly
    for (int x = 0; x < V; x++)
      for (int mu = 0; mu < D; mu++) {
        const Q A = staples(x, mu);
        const Q Vd = scale(1 / norm(A), dag(A));
        const Q u = mul(mul(Vd, dag(U[x * D + mu])), Vd);
        U[x * D + mu] = scale(1 / norm(u), u);
      }
  }

  double plaquette() const {
    double s = 0;
    for (int x = 0; x < V; x++)
      for (int mu = 0; mu < D; mu++)
        for (int nu = mu + 1; nu < D; nu++)
          s += mul(mul(U[x * D + mu], U[up[x * D + mu] * D + nu]),
                   mul(dag(U[up[x * D + nu] * D + mu]), dag(U[x * D + nu]))).a;
    return s / (V * (D * (D - 1) / 2.0));
  }

  // One APE smearing step on spatial links, using spatial staples only, so that
  // operators stay inside one time slice and the transfer-matrix picture holds.
  void smear(std::vector<Q>& W, std::vector<Q>& tmp, double weight) const {
    for (int x = 0; x < V; x++)
      for (int mu = 0; mu < D - 1; mu++) {
        Q A{0, 0, 0, 0};
        const int xm = up[x * D + mu];
        for (int nu = 0; nu < D - 1; nu++) {
          if (nu == mu) continue;
          const int xn = up[x * D + nu], y = dn[x * D + nu], ym = up[y * D + mu];
          A = add(A, mul(mul(W[x * D + nu], W[xn * D + mu]), dag(W[xm * D + nu])));
          A = add(A, mul(mul(dag(W[y * D + nu]), W[y * D + mu]), W[ym * D + nu]));
        }
        const Q u = add(W[x * D + mu], scale(weight, A));
        tmp[x * D + mu] = scale(1 / norm(u), u);
      }
    std::swap(W, tmp);
  }
};

constexpr int kSizes[] = {1, 2, 3};  // sides of the square loops used for the glueball
constexpr int kNsize = 3;
constexpr double kSmearWeight = 0.4;
constexpr int kTmax = 10;            // correlators are kept for t = 0 .. kTmax

int main(int argc, char** argv) {
  if (argc < 11) {
    std::fprintf(stderr, "usage: lattice D L T beta therm nmeas bins sep nor seed [smear levels...]\n");
    return 1;
  }
  const int D = std::atoi(argv[1]), L = std::atoi(argv[2]), T = std::atoi(argv[3]);
  const double beta = std::atof(argv[4]);
  const int therm = std::atoi(argv[5]), nmeas = std::atoi(argv[6]), bins = std::atoi(argv[7]);
  const int sep = std::atoi(argv[8]), nor = std::atoi(argv[9]);
  std::vector<int> levels;
  for (int i = 11; i < argc; i++) levels.push_back(std::atoi(argv[i]));
  if (D < 2 || D > 4 || L < 3 || T < 3 || bins < 1 || nmeas % bins || (!levels.empty() && (D < 3 || T <= 2 * kTmax))) {
    std::fprintf(stderr, "bad arguments (need 2<=D<=4, bins dividing nmeas, and D>=3, T>%d to measure)\n", 2 * kTmax);
    return 1;
  }

  Lattice lat(D, L, T, std::strtoull(argv[10], nullptr, 10));
  const auto sweep = [&] { lat.heatbath(beta); for (int i = 0; i < nor; i++) lat.overrelax(); };
  for (int i = 0; i < therm; i++) sweep();

  const int nl = levels.size(), ng = nl * kNsize, np = nl, S = D - 1;
  std::printf("# D %d L %d T %d beta %.6f therm %d nmeas %d bins %d sep %d nor %d ng %d np %d tmax %d levels",
              D, L, T, beta, therm, nmeas, bins, sep, nor, ng, np, nl ? kTmax : -1);
  for (int l : levels) std::printf(" %d", l);
  std::printf("\n");

  // g[i][t] and p[i][dir][t]: operator i summed over time slice t.
  std::vector<double> g(ng * T), p(np * S * T);
  std::vector<double> vac(ng), cg(ng * ng * (kTmax + 1)), cp(np * np * (kTmax + 1));
  const int per_bin = nmeas / bins;
  for (int b = 0; b < bins; b++) {
    double plaq = 0;
    std::fill(vac.begin(), vac.end(), 0.0);
    std::fill(cg.begin(), cg.end(), 0.0);
    std::fill(cp.begin(), cp.end(), 0.0);
    for (int m = 0; m < per_bin; m++) {
      for (int i = 0; i < sep; i++) sweep();
      plaq += lat.plaquette();
      if (!nl) continue;

      std::fill(g.begin(), g.end(), 0.0);
      std::fill(p.begin(), p.end(), 0.0);
      std::vector<Q> W = lat.U, tmp = lat.U;
      int done = 0;
      for (int l = 0; l < nl; l++) {
        for (; done < levels[l]; done++) lat.smear(W, tmp, kSmearWeight);
        // Straight lines of length R from every site, grown one link at a time.
        std::vector<Q> line(W);
        std::vector<int> end(lat.V * D);
        for (int i = 0; i < lat.V * D; i++) end[i] = lat.up[i];
        for (int R = 1; R <= L; R++) {
          if (R > 1)
            for (int x = 0; x < lat.V; x++)
              for (int mu = 0; mu < S; mu++) {
                int& e = end[x * D + mu];
                line[x * D + mu] = mul(line[x * D + mu], W[e * D + mu]);
                e = lat.up[e * D + mu];
              }
          for (int k = 0; k < kNsize; k++)
            if (kSizes[k] == R)
              for (int x = 0; x < lat.V; x++)
                for (int mu = 0; mu < S; mu++)
                  for (int nu = mu + 1; nu < S; nu++)
                    g[(l * kNsize + k) * T + x / lat.slice] +=
                        mul(mul(line[x * D + mu], line[end[x * D + mu] * D + nu]),
                            mul(dag(line[end[x * D + nu] * D + mu]), dag(line[x * D + nu]))).a;
          if (R == L)  // closed around the box: a Polyakov loop
            for (int x = 0; x < lat.V; x++)
              for (int mu = 0; mu < S; mu++) p[(l * S + mu) * T + x / lat.slice] += line[x * D + mu].a;
        }
      }
      const double ns = 1.0 / std::sqrt((double)lat.slice);  // keeps numbers of order one
      for (auto& v : g) v *= ns;
      for (auto& v : p) v *= ns / L;
      for (int i = 0; i < ng; i++)
        for (int t = 0; t < T; t++) vac[i] += g[i * T + t] / T;
      for (int dt = 0; dt <= kTmax; dt++)
        for (int t = 0; t < T; t++) {
          const int t2 = (t + dt) % T;
          for (int i = 0; i < ng; i++)
            for (int j = 0; j < ng; j++) cg[(dt * ng + i) * ng + j] += g[i * T + t] * g[j * T + t2] / T;
          for (int mu = 0; mu < S; mu++)
            for (int i = 0; i < np; i++)
              for (int j = 0; j < np; j++)
                cp[(dt * np + i) * np + j] += p[(i * S + mu) * T + t] * p[(j * S + mu) * T + t2] / (T * S);
        }
    }
    // One bin per line: plaquette, <O_i>, C_ij(t) for glueballs, C_ij(t) for Polyakov loops.
    std::printf("%.12g", plaq / per_bin);
    for (double v : vac) std::printf(" %.15g", v / per_bin);
    for (double v : cg) std::printf(" %.15g", v / per_bin);
    for (double v : cp) std::printf(" %.15g", v / per_bin);
    std::printf("\n");
    std::fflush(stdout);
  }
}
