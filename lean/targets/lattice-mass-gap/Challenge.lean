import Mathlib

/-!
# Target 1: the mass gap on the lattice, in physical units

In words. Chop spacetime into a grid. Put a random group element on every edge,
with Wilson's probability law. Look at two small gauge-invariant measurements
far apart. There is a mass gap when they forget each other exponentially fast.

At coupling `β` the forgetting rate per grid step is some number. As `β → ∞` the
grid gets finer, so the rate per step must shrink. The claim is that it shrinks
exactly in step with the grid spacing `a(β)` predicted by asymptotic freedom.
So the rate per metre stays between two positive constants.

The definitions of `GaugeGroup`, `IsSimple`, `plaquette`, `wilsonEnergy` and
`wilsonLaw` are copied, in places reworded, from `PublicTheory.lean` and
`PublicWilson.lean` of the OpenAI submission kept at
https://github.com/yang-mills-group/YM (Apache License 2.0). The rest is ours.
-/

set_option autoImplicit false
noncomputable section
namespace YangMills
open MeasureTheory Filter Set
open scoped BigOperators Matrix.Norms.Frobenius

/-! ## Gauge groups (copied) -/

abbrev UnitaryRepresentation (n : ℕ) := Matrix.unitaryGroup (Fin (n + 1)) ℂ

/-- A closed group of unitary matrices, with its Lie algebra. -/
structure GaugeGroup where
  n : ℕ
  image : Subgroup (UnitaryRepresentation n)
  imageClosed : IsClosed (image : Set (UnitaryRepresentation n))
  lieAlgebra : Submodule ℝ (Matrix (Fin (n + 1)) (Fin (n + 1)) ℂ)
  generates : ∀ X,
    X ∈ lieAlgebra ↔
      ∀ t : ℝ, NormedSpace.exp (t • X) ∈
        Set.range (fun u : image ↦ (u.1 : Matrix (Fin (n + 1)) (Fin (n + 1)) ℂ))

namespace GaugeGroup

/-- The Lie algebra is simple, and in particular not commutative. -/
def IsSimple (gauge : GaugeGroup) : Prop :=
  (∃ X ∈ gauge.lieAlgebra, ∃ Y ∈ gauge.lieAlgebra,
    X * Y - Y * X ≠ 0) ∧
  ∀ ideal : Submodule ℝ (Matrix (Fin (gauge.n + 1)) (Fin (gauge.n + 1)) ℂ),
    ideal ≤ gauge.lieAlgebra →
    (∀ X ∈ gauge.lieAlgebra, ∀ Y ∈ ideal, X * Y - Y * X ∈ ideal) →
    ideal = ⊥ ∨ ideal = gauge.lieAlgebra

/-- The group is in one piece. The official problem means connected groups. -/
def IsConnectedGroup (g : GaugeGroup) : Prop :=
  IsConnected (g.image : Set (UnitaryRepresentation g.n))

instance (g : GaugeGroup) : MeasurableSpace g.image := borel _
instance (g : GaugeGroup) : BorelSpace g.image := ⟨rfl⟩

/-- `b` is the asymptotic freedom coefficient of `g` for Wilson's action:
`β ≈ b * log (1 / a)`. It is `11 * d * κ / (24 * π^2)`, where `d` is the matrix
size and `κ` says how much bigger the Killing form is than the trace form.
For `SU(N)` in its usual form `κ = 2N`, so `b = 11 * N^2 / (12 * π^2)`. -/
def IsFreedomSlope (g : GaugeGroup) (b : ℝ) : Prop :=
  ∃ (κ : ℝ) (k : ℕ) (e : Fin k → Matrix (Fin (g.n + 1)) (Fin (g.n + 1)) ℂ),
    Submodule.span ℝ (Set.range e) = g.lieAlgebra ∧
    (∀ i j, -((e i * e j).trace).re = if i = j then 1 else 0) ∧
    (∀ X ∈ g.lieAlgebra,
      ∑ i, -(((X * e i - e i * X) * (X * e i - e i * X)).trace).re =
        κ * -((X * X).trace).re) ∧
    b = 11 * ((g.n + 1 : ℕ) : ℝ) * κ / (24 * Real.pi ^ 2)

end GaugeGroup

/-! ## Wilson's lattice on a periodic box (copied) -/

abbrev Axis := Fin 4
abbrev Site (l : ℕ+) := Axis → ZMod l.val
abbrev Configuration (g : GaugeGroup) (l : ℕ+) := (Site l × Axis) → g.image
abbrev Directions := {p : Axis × Axis // p.1 < p.2}

def plaquette {g : GaugeGroup} {l : ℕ+} (U : Configuration g l) (x : Site l)
    (i j : Axis) : g.image :=
  U (x,i) * (U (x + Pi.single i 1,j) *
    ((U (x + Pi.single j 1,i))⁻¹ * (U (x,j))⁻¹))

def wilsonEnergy {g : GaugeGroup} {l : ℕ+} (U : Configuration g l) : ℝ :=
  ∑ p : Site l × Directions,
    (1 - ((plaquette U p.1 p.2.val.1 p.2.val.2).val.val.trace).re / ((g.n+1 : ℕ) : ℝ))

def wilsonLaw (g : GaugeGroup) (l : ℕ+) (β : ℝ) (haar : Measure g.image) :
    Measure (Configuration g l) :=
  let prior : Measure (Configuration g l) := Measure.pi fun _ => haar
  let density := fun U : Configuration g l => Real.exp (-β * wilsonEnergy U)
  prior.withDensity fun U => ENNReal.ofReal (density U / ∫ V, density V ∂prior)

/-! ## Local gauge-invariant measurements -/

/-- An edge of the infinite grid: its starting corner and its direction. -/
abbrev Edge := (Axis → ℤ) × Axis

/-- A measurement that looks at finitely many edges and does not change under
gauge transformations. It is written once, on the infinite grid, so that the same
measurement can be used in every box. -/
structure LocalObservable (g : GaugeGroup) where
  support : Finset Edge
  value : (Edge → g.image) → ℂ
  continuous : Continuous value
  isLocal : ∀ U V, (∀ e ∈ support, U e = V e) → value U = value V
  invariant : ∀ (t : (Axis → ℤ) → g.image) (U : Edge → g.image),
    value (fun e => t e.1 * U e * (t (e.1 + Pi.single e.2 1))⁻¹) = value U

/-- Make the measurement around the corner `x` of a periodic box. -/
def LocalObservable.at {g : GaugeGroup} (O : LocalObservable g) {l : ℕ+}
    (x : Site l) (U : Configuration g l) : ℂ :=
  O.value fun e => U (x + fun i => (e.1 i : ZMod l.val), e.2)

/-- Steps from `0` to `x` around the box, in the direction where it is furthest. -/
def boxDistance {l : ℕ+} (x : Site l) : ℝ := ‖fun i => ((x i).valMinAbs : ℝ)‖

/-- How much two measurements, `x` apart, know about each other. -/
def covariance (g : GaugeGroup) (haar : Measure g.image) (β : ℝ) {l : ℕ+}
    (O P : LocalObservable g) (x : Site l) : ℂ :=
  (∫ U, O.at 0 U * P.at x U ∂wilsonLaw g l β haar) -
    (∫ U, O.at 0 U ∂wilsonLaw g l β haar) * ∫ U, P.at x U ∂wilsonLaw g l β haar

/-- Every pair of measurements forgets at rate at least `m` per grid step.
The constant `K` may depend on the pair, on `β` and on `m`. It may not depend on
the size of the box. Without that, a finite box would make this empty. -/
def LatticeGap (g : GaugeGroup) (haar : Measure g.image) (β m : ℝ) : Prop :=
  ∀ O P : LocalObservable g, ∃ K : ℝ, ∀ (l : ℕ+) (x : Site l),
    ‖covariance g haar β O P x‖ ≤ K * Real.exp (-m * boxDistance x)

/-! ## The target -/

/-- The grid spacing at coupling `β`, in units of the theory's own length, to two
loops. The power `51 / 121` is the same for every simple group. -/
def spacing (b β : ℝ) : ℝ := β ^ (51 / 121 : ℝ) * Real.exp (-β / b)

/-- **The lattice mass gap.** For large `β` the forgetting rate per step is at
least `c * spacing` (the gap is positive in physical units) and is not as large as
`C * spacing` (the lightest particle has finite mass).

This does not say that a theory with no grid exists, or that it has a gap. The constant
`K` in `LatticeGap` may grow with `β`, so the gap is not carried over for free. -/
def LatticeMassGap : Prop :=
  ∀ g : GaugeGroup, g.IsSimple → g.IsConnectedGroup →
  ∀ haar : Measure g.image, IsProbabilityMeasure haar → haar.IsHaarMeasure →
  ∃ b c C : ℝ, g.IsFreedomSlope b ∧ 0 < b ∧ 0 < c ∧
    ∀ᶠ β : ℝ in atTop,
      LatticeGap g haar β (c * spacing b β) ∧ ¬ LatticeGap g haar β (C * spacing b β)

/-- A smaller first step, also open: some positive rate at every large `β`, with no
control on how it shrinks. This alone does not give a gap without a grid. -/
def WeakLatticeGap : Prop :=
  ∀ g : GaugeGroup, g.IsSimple → g.IsConnectedGroup →
  ∀ haar : Measure g.image, IsProbabilityMeasure haar → haar.IsHaarMeasure →
    ∀ᶠ β : ℝ in atTop, ∃ m : ℝ, 0 < m ∧ LatticeGap g haar β m

theorem lattice_mass_gap : LatticeMassGap := by
  sorry

theorem weak_lattice_gap : WeakLatticeGap := by
  sorry

end YangMills
end
