import Mathlib

/-!
# Target 2: Yang-Mills existence and mass gap, with no grid

This file has two halves.

**Part A is copied.** It is `PublicTheory.lean`, `PublicWilson.lean` and
`ChallengeSpec.lean` from the OpenAI submission of October 2026, kept at
https://github.com/yang-mills-group/YM (folder `submissions/openai-20261028`),
Apache License 2.0. Changes: the three files are joined into one, one
renamed Mathlib lemma is updated, their `import`
and `set_option` lines are removed, and the last definition, `JointExistence`, is
left out because Part B replaces it.

**Part B is ours.** It adds what the copied statement does not say: the mass gap,
the leading speed of asymptotic freedom, that every phase is a real theory, that every
local field is present, and the stress tensor.
Start reading at "Part B".
-/

set_option autoImplicit false

/-! # Part A, copied -/


/-! Public gauge and Wightman definitions adapted from an earlier challenge,
commit eea94292e31734d46498be7836d7e8fa50ca8cd2. The symmetry
coordinates cover every proper orthochronous Lorentz transformation and
translation. Their affine action fixes the transformation of test functions. -/

noncomputable section

namespace YangMills

open MeasureTheory Set Function
open scoped Topology InnerProductSpace Matrix.Norms.Frobenius

/-! ## Compact simple matrix gauge groups -/

/-- The fixed faithful unitary representation used to describe a gauge
group. -/
abbrev UnitaryRepresentation (n : ℕ) := Matrix.unitaryGroup (Fin (n + 1)) ℂ

/-- A compact matrix gauge group together with its one-parameter Lie
algebra.  The last field prevents the Lie algebra from being arbitrary: it
consists exactly of the matrices whose exponentials stay in the group. -/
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

/-- Real simplicity of the Lie algebra, including the nonabelian
condition. -/
def IsSimple (gauge : GaugeGroup) : Prop :=
  (∃ X ∈ gauge.lieAlgebra, ∃ Y ∈ gauge.lieAlgebra,
    X * Y - Y * X ≠ 0) ∧
  ∀ ideal : Submodule ℝ (Matrix (Fin (gauge.n + 1)) (Fin (gauge.n + 1)) ℂ),
    ideal ≤ gauge.lieAlgebra →
    (∀ X ∈ gauge.lieAlgebra, ∀ Y ∈ ideal, X * Y - Y * X ∈ ideal) →
    ideal = ⊥ ∨ ideal = gauge.lieAlgebra

end GaugeGroup

/-! ## Spacetime and test functions -/

abbrev Axis := Fin 4
abbrev SpaceAxis := Fin 3
abbrev timeAxis : Axis := Fin.last 3
abbrev Spacetime := EuclideanSpace ℝ Axis
abbrev Space := EuclideanSpace ℝ SpaceAxis

def time (x : Spacetime) : ℝ := x timeAxis

def spatial (x : Spacetime) : Space :=
  WithLp.toLp 2 fun i ↦ x i.castSucc

/-- The closed forward light cone in the convention where time is the final
coordinate. -/
def forwardCone : Set Spacetime := {x | ‖spatial x‖ ≤ time x}

def minkowskiSquare (x : Spacetime) : ℝ := time x ^ 2 - ‖spatial x‖ ^ 2

def spacelike : Set Spacetime := {x | minkowskiSquare x < 0}

abbrev TestFunction := SchwartzMap Spacetime ℂ

/-- Pointwise complex conjugation of a Schwartz test function. -/
def conjugateTest : TestFunction →L[ℝ] TestFunction :=
  SchwartzMap.postcompCLM (Complex.conjCLE : ℂ →L[ℝ] ℂ)

/-! ## Basic quantum-field structures -/

/-- A bundled complex Hilbert space. -/
structure HilbertSpace where
  carrier : Type
  [normedAddCommGroup : NormedAddCommGroup carrier]
  [innerProductSpace : InnerProductSpace ℂ carrier]
  [completeSpace : CompleteSpace carrier]

attribute [instance] HilbertSpace.normedAddCommGroup
attribute [instance] HilbertSpace.innerProductSpace
attribute [instance] HilbertSpace.completeSpace

namespace HilbertSpace

abbrev Operator (H : HilbertSpace) := H.carrier →L[ℂ] H.carrier

end HilbertSpace

/-- A bundled complex vector space of field labels. -/
structure FieldLabels where
  carrier : Type
  [addCommGroup : AddCommGroup carrier]
  [module : Module ℂ carrier]

attribute [instance] FieldLabels.addCommGroup
attribute [instance] FieldLabels.module

/-- Operator-valued tempered fields on one common invariant domain. -/
structure FieldSystem (H : HilbertSpace) (Labels : FieldLabels) where
  domain : Submodule ℂ H.carrier
  vacuum : domain
  field : Labels.carrier →ₗ[ℂ]
    TestFunction →ₗ[ℂ] (domain →ₗ[ℂ] domain)

namespace FieldSystem

variable {H : HilbertSpace} {Labels : FieldLabels}

def vector (fields : FieldSystem H Labels) :
    List (Labels.carrier × TestFunction) → fields.domain
  | [] => fields.vacuum
  | letter :: word => fields.field letter.1 letter.2 (fields.vector word)

/-- The vacuum expectation of an ordered product of smeared fields. -/
def vacuumExpectation (fields : FieldSystem H Labels) {n : ℕ}
    (labels : Fin n → Labels.carrier) (tests : Fin n → TestFunction) : ℂ :=
  inner ℂ fields.vacuum.1
    (fields.vector (List.ofFn fun i ↦ (labels i, tests i))).1

/-- W1's common-domain, temperedness, and cyclic-vacuum requirements. -/
structure DomainAxioms (fields : FieldSystem H Labels) : Prop where
  normalizedVacuum : ‖fields.vacuum.1‖ = 1
  denseDomain : Dense (fields.domain : Set H.carrier)
  cyclicVacuum : fields.domain =
    Submodule.span ℂ (Set.range fun word ↦ (fields.vector word).1)
  tempered (label : Labels.carrier) (state : fields.domain) :
    Continuous fun test ↦ (fields.field label test state).1

/-- The smeared adjoint identity on the common domain. -/
def AdjointAxiom (fields : FieldSystem H Labels)
    (adjointLabel : Labels.carrier →ₛₗ[starRingEnd ℂ] Labels.carrier) : Prop :=
  ∀ label test (left right : fields.domain),
    inner ℂ (fields.field label test left).1 right.1 =
      inner ℂ left.1
        (fields.field (adjointLabel label) (conjugateTest test) right).1

/-- Two test functions are causally disjoint when every difference of
points in their supports is spacelike. -/
def SpacelikeSeparated (left right : TestFunction) : Prop :=
  ∀ x ∈ tsupport left, ∀ y ∈ tsupport right, x - y ∈ spacelike

/-- W3's local commutativity condition. -/
def LocalCommutativity (fields : FieldSystem H Labels) : Prop :=
  ∀ leftLabel rightLabel leftTest rightTest,
    SpacelikeSeparated leftTest rightTest →
    ∀ state : fields.domain,
      fields.field leftLabel leftTest
          (fields.field rightLabel rightTest state) =
        fields.field rightLabel rightTest
          (fields.field leftLabel leftTest state)

/-- Each nonzero label has a nonzero smeared field operator. -/
def Faithful (fields : FieldSystem H Labels) : Prop :=
  ∀ label : Labels.carrier, label ≠ 0 →
    ∃ test : TestFunction, fields.field label test ≠ 0

end FieldSystem

/-! ## Translations, spectrum, and Poincaré covariance -/

/-- A strongly continuous unitary representation of spacetime
translations. -/
structure TranslationAction (H : HilbertSpace) where
  operator : Spacetime → H.Operator
  identity : operator 0 = ContinuousLinearMap.id ℂ _
  add (x y : Spacetime) :
    (operator x).comp (operator y) = operator (x + y)
  unitary (x : Spacetime) (state : H.carrier) :
    ‖operator x state‖ = ‖state‖
  stronglyContinuous (state : H.carrier) :
    Continuous fun x ↦ operator x state

/-- A projection-valued joint energy–momentum measure. -/
structure EnergyMomentumMeasure (H : HilbertSpace) where
  projection : Set Spacetime → H.Operator
  empty : projection ∅ = 0
  univ : projection Set.univ = ContinuousLinearMap.id ℂ _
  intersection {left right : Set Spacetime} :
    MeasurableSet left → MeasurableSet right →
      (projection left).comp (projection right) = projection (left ∩ right)
  selfAdjoint {region : Set Spacetime} :
    MeasurableSet region →
      (projection region).adjoint = projection region
  countablyAdditive (regions : ℕ → Set Spacetime)
      (measurable : ∀ i, MeasurableSet (regions i))
      (disjoint : Pairwise (Disjoint on regions)) (state : H.carrier) :
    HasSum (fun i ↦ projection (regions i) state)
      (projection (⋃ i, regions i) state)
  diagonal : H.carrier → Measure Spacetime
  finite (state : H.carrier) : IsFiniteMeasure (diagonal state)
  diagonalIdentity {region : Set Spacetime} (measurable : MeasurableSet region)
      (state : H.carrier) :
    ↑((diagonal state).real region) =
      inner ℂ state (projection region state)

namespace EnergyMomentumMeasure

attribute [instance] finite

end EnergyMomentumMeasure

/-- Proper, time-orientation-preserving linear transformations of Minkowski space. -/
abbrev ProperLorentz := {g : (Spacetime →L[ℝ] Spacetime)ˣ //
  LinearMap.det g.val.toLinearMap = 1 ∧
  (∀ x, minkowskiSquare (g.val x) = minkowskiSquare x) ∧
  (∀ x, g.val x ∈ forwardCone ↔ x ∈ forwardCone)}

/-- Standard coordinates on the full proper orthochronous Poincaré group. -/
abbrev PoincareCoordinates := ProperLorentz × Spacetime

/-- An action in any homeomorphic coordinate system, with its group law and
pullback of tests fixed by the ordinary affine action on spacetime. -/
structure PoincareAction (H : HilbertSpace) (Labels : FieldLabels) where
  Symmetry : Type
  [one : One Symmetry]
  [mul : Mul Symmetry]
  [topology : TopologicalSpace Symmetry]
  onStates : Symmetry → H.Operator
  onLabels : Symmetry → Labels.carrier ≃ₗ[ℂ] Labels.carrier
  onTests : Symmetry → TestFunction → TestFunction
  pureTranslation : Spacetime → Symmetry
  identity : onStates 1 = ContinuousLinearMap.id ℂ _
  composition (g h : Symmetry) :
    onStates (g * h) = (onStates g).comp (onStates h)
  unitary (g : Symmetry) (state : H.carrier) :
    ‖onStates g state‖ = ‖state‖
  stronglyContinuous (state : H.carrier) :
    Continuous fun g ↦ onStates g state
  coordinates : Symmetry ≃ₜ PoincareCoordinates
  identityCoordinates : (coordinates 1).1.val = 1 ∧ (coordinates 1).2 = 0
  productCoordinates (g h : Symmetry) :
    (coordinates (g * h)).1.val = (coordinates g).1.val * (coordinates h).1.val ∧
    (coordinates (g * h)).2 = (coordinates g).1.val.val (coordinates h).2 + (coordinates g).2
  translationCoordinates (x : Spacetime) :
    (coordinates (pureTranslation x)).1.val = 1 ∧ (coordinates (pureTranslation x)).2 = x
  pullback (g : Symmetry) (f : TestFunction) (x : Spacetime) :
    onTests g f x = f (((coordinates g).1.val⁻¹).val (x - (coordinates g).2))
  translationZero : pureTranslation 0 = 1
  translationAdd (x y : Spacetime) :
    pureTranslation (x + y) = pureTranslation x * pureTranslation y

attribute [instance] PoincareAction.one
attribute [instance] PoincareAction.mul
attribute [instance] PoincareAction.topology

/-! ## Wightman axioms W0–W3 -/

/-- The observable data of a relativistic quantum field theory. -/
structure WightmanTheory (H : HilbertSpace) (Labels : FieldLabels) where
  fields : FieldSystem H Labels
  adjointLabel : Labels.carrier →ₛₗ[starRingEnd ℂ] Labels.carrier
  translations : TranslationAction H
  energyMomentum : EnergyMomentumMeasure H
  poincare : PoincareAction H Labels
  translationCompatibility (x : Spacetime) :
    poincare.onStates (poincare.pureTranslation x) = translations.operator x

namespace WightmanTheory

variable {H : HilbertSpace} {Labels : FieldLabels}

/-- W0: Hilbert-space covariance, the spectrum condition, and uniqueness of
the invariant vacuum. -/
structure W0 (theory : WightmanTheory H Labels) : Prop where
  spectralRepresentation : ∀ state : H.carrier, ∀ momentum : Spacetime,
    charFun (theory.energyMomentum.diagonal state) momentum =
      inner ℂ state (theory.translations.operator momentum state)
  positiveEnergy :
    theory.energyMomentum.projection forwardConeᶜ = 0
  uniqueVacuum (state : H.carrier) :
    (∀ x, theory.translations.operator x state = state) →
      ∃ scalar : ℂ, scalar • theory.fields.vacuum.1 = state

/-- W1: fields are tempered operator-valued distributions on a common dense
invariant domain, with the vacuum cyclic. -/
structure W1 (theory : WightmanTheory H Labels) : Prop where
  domain : theory.fields.DomainAxioms
  adjoint : theory.fields.AdjointAxiom theory.adjointLabel

/-- W2: Poincaré covariance of the fields and their common domain. -/
structure W2 (theory : WightmanTheory H Labels) : Prop where
  labelIdentity (label : Labels.carrier) :
    theory.poincare.onLabels 1 label = label
  labelComposition (g h : theory.poincare.Symmetry)
      (label : Labels.carrier) :
    theory.poincare.onLabels (g * h) label =
      theory.poincare.onLabels g (theory.poincare.onLabels h label)
  domainInvariant (g : theory.poincare.Symmetry) :
    Set.MapsTo (theory.poincare.onStates g)
      (theory.fields.domain : Set H.carrier) theory.fields.domain
  vacuumInvariant (g : theory.poincare.Symmetry) :
    theory.poincare.onStates g theory.fields.vacuum.1 =
      theory.fields.vacuum.1
  fieldCovariance (g : theory.poincare.Symmetry)
      (label : Labels.carrier) (test : TestFunction)
      (state : theory.fields.domain) :
    theory.poincare.onStates g (theory.fields.field label test state).1 =
      (theory.fields.field (theory.poincare.onLabels g label)
        (theory.poincare.onTests g test)
        ⟨theory.poincare.onStates g state.1,
          domainInvariant g state.2⟩).1

/-- W3: local commutativity at spacelike separation. -/
structure W3 (theory : WightmanTheory H Labels) : Prop where
  locality : theory.fields.LocalCommutativity

/-- The four Wightman axioms are separate fields so the Comparator checks
each one explicitly. -/
structure Axioms (theory : WightmanTheory H Labels) : Prop where
  w0 : W0 theory
  w1 : W1 theory
  w2 : W2 theory
  w3 : W3 theory

end WightmanTheory

end YangMills

end


/-! Four-dimensional periodic Wilson lattice and its ordered continuum limit. -/
noncomputable section
namespace YangMills
open MeasureTheory TopologicalSpace Filter Set
open scoped Topology BigOperators Distributions Matrix.Norms.Frobenius

abbrev Points (n : ℕ) := PiLp 2 (fun _ : Fin n => Spacetime)
abbrev Site (l : ℕ+) := Axis → ZMod l.val
abbrev Configuration (g : GaugeGroup) (l : ℕ+) := (Site l × Axis) → g.image
abbrev Directions := {p : Axis × Axis // p.1 < p.2}

namespace GaugeGroup
instance (g : GaugeGroup) : MeasurableSpace g.image := borel _
instance (g : GaugeGroup) : BorelSpace g.image := ⟨rfl⟩
end GaugeGroup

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

structure WilsonFamily (g : GaugeGroup) where
  period : ℕ → ℕ+
  denominator : ℕ → ℕ+
  periodStrict : StrictMono fun p => (period p).val
  denominatorStrict : StrictMono fun N => (denominator N).val
  beta : ℕ → ℕ → ℝ
  haar : Measure g.image
  probability : IsProbabilityMeasure haar
  invariantHaar : haar.IsHaarMeasure
  Token : Type
  insertion (N p : ℕ) : Token → Site (period p * denominator N) →
    Configuration g (period p * denominator N) → ℂ

namespace WilsonFamily
variable {g : GaugeGroup} (C : WilsonFamily g)
def mesh (N : ℕ) := ((C.denominator N).val : ℝ)⁻¹
def place (N p : ℕ) (y : Site (C.period p * C.denominator N)) : Spacetime :=
  WithLp.toLp 2 fun i => C.mesh N * (ZMod.valMinAbs (y i) : ℝ)

def finiteMoment (N p : ℕ) {n : ℕ} (labels : Fin n → C.Token)
    (x : Fin n → Site (C.period p * C.denominator N)) : ℂ :=
  ∫ U, ∏ i, C.insertion N p (labels i) (x i) U
    ∂wilsonLaw g (C.period p * C.denominator N) (C.beta N p) C.haar

def separated (n : ℕ) : Opens (Points n) :=
  ⟨{x | Function.Injective x.ofLp}, by
    classical
    have eqSet : {x : Points n | Function.Injective x.ofLp} =
        ⋂ (i : Fin n) (j : Fin n) (_ : i ≠ j), {x : Points n | x i ≠ x j} := by
      ext x
      simp only [mem_ofPred_eq, mem_iInter]
      exact ⟨fun h i j hij => fun he => hij (h he), fun h i j he => by_contra fun hij => h i j hij he⟩
    rw [eqSet]
    apply isOpen_iInter_of_finite; intro i
    apply isOpen_iInter_of_finite; intro j
    apply isOpen_iInter_of_finite; intro _
    exact isOpen_ne_fun (PiLp.continuous_apply _ _ i) (PiLp.continuous_apply _ _ j)⟩

abbrev SeparatedTest (n : ℕ) := _root_.TestFunction (separated n) ℂ ⊤

def suitable (p : ℕ) {n : ℕ} (t : SeparatedTest n) : Prop :=
  tsupport t ⊆ {x : Points n | ∀ i a, -((C.period p).val / (2:ℝ)) < x i a ∧
    x i a < (C.period p).val / (2:ℝ)}

def smear (N p : ℕ) {n : ℕ} (v : Fin n → C.Token) (t : SeparatedTest n) : ℂ :=
  (C.mesh N : ℂ) ^ (4*n) * ∑ x : Fin n → Site (C.period p * C.denominator N),
    t (WithLp.toLp 2 fun i => C.place N p (x i)) * C.finiteMoment N p v x

/-- Full mesh limit at each suitable fixed physical volume; then the
infinite-volume limit along the indicated strictly increasing sequence. -/
def Converges (volumeOrder : ℕ → ℕ)
    (unselected : {n : ℕ} → (Fin n → C.Token) → Points n → ℂ) : Prop :=
  ∀ n (v : Fin n → C.Token) (t : SeparatedTest n),
    (∀ᶠ k : ℕ in atTop, C.suitable (volumeOrder k) t) ∧ ∃ row : ℕ → ℂ,
    (∀ p, C.suitable p t → Tendsto (fun N => C.smear N p v t) atTop (𝓝 (row p))) ∧
    Tendsto (fun k => row (volumeOrder k)) atTop (𝓝 (∫ x, t x * unselected v x))
end WilsonFamily
end YangMills
end


/-! The joint target. All correlation terms, including every spectator in the OPE,
are evaluations of one hierarchy. Finite lattice insertions precede every limit. -/
noncomputable section
namespace YangMills
open Function Filter Set MeasureTheory TopologicalSpace
open scoped Topology BigOperators InnerProductSpace Distributions Classical NNReal ContDiff

/-- A fixed finite lattice stencil for each insertion works at every spacing and volume. -/
structure WilsonRegularity {g : GaugeGroup} (C : WilsonFamily g) : Prop where
  running : ∃ slope : ℝ, 0 < slope ∧ ∀ ε : ℝ, 0 < ε →
    ∀ᶠ N : ℕ in atTop, ∀ p, |C.beta N p / Real.log (C.mesh N)⁻¹ - slope| < ε
  continuous (N p v x) : Continuous (C.insertion N p v x)
  invariant (N p v x) (t : Site (C.period p * C.denominator N) → g.image) (U) :
    C.insertion N p v x (fun e => t e.1 * U e * (t (e.1 + Pi.single e.2 1))⁻¹) =
      C.insertion N p v x U
  localSupport (v : C.Token) : ∃ stencil : Finset (Axis → ℤ), ∀ N p (x : Site (C.period p * C.denominator N)),
    let sites := stencil.image fun z => (fun i => (z i : ZMod (C.period p * C.denominator N).val)) + x
    ∀ U V, (∀ e, e.1 ∈ sites → e.1 + Pi.single e.2 1 ∈ sites → U e = V e) →
      C.insertion N p v x U = C.insertion N p v x V

structure Hierarchy {g : GaugeGroup} (C : WilsonFamily g) where
  H : HilbertSpace
  labels : FieldLabels
  theory : WightmanTheory H labels
  Field : ℕ → Type
  [fieldAdd (d : ℕ) : NormedAddCommGroup (Field d)]
  [fieldSpace (d : ℕ) : NormedSpace ℂ (Field d)]
  [fieldFinite (d : ℕ) : FiniteDimensional ℂ (Field d)]
  toLabel (d : ℕ) : Field d →ₗ[ℂ] labels.carrier
  project : C.Token → (Σ d, Field d)
  Character : Type
  [characterMetric : MetricSpace Character]
  [characterSets : MeasurableSpace Character]
  [characterBorel : BorelSpace Character]
  [characterCompact : CompactSpace Character]
  phaseMeasure : Measure Character
  selected : Character
  correlation {n : ℕ} : Option Character → (Fin n → Σ d, Field d) → Points n → ℂ
  continuation {n : ℕ} : (Fin n → Σ d, Field d) → (Fin n → ℂ) → (Fin n → Space) → ℂ
  Channel : ℕ → Type
  [finiteChannels (d : ℕ) : Fintype (Channel d)]
  actor (d : ℕ) : Channel d → Field d
  coefficient {I : Type} [Fintype I] (a : I → Σ d, Field d) (j : ℕ) :
    Channel j → (I → Spacetime) → Spacetime → ℂ
  centeredTrace : Field 4
attribute [instance] Hierarchy.fieldAdd Hierarchy.fieldSpace Hierarchy.fieldFinite
  Hierarchy.finiteChannels Hierarchy.characterMetric Hierarchy.characterSets
  Hierarchy.characterBorel Hierarchy.characterCompact

namespace Hierarchy
variable {g : GaugeGroup} {C : WilsonFamily g} (T : Hierarchy C)
abbrev Tag := Σ d, T.Field d

/-- Enumerate the union of the insertion and spectator slots once, then read the hierarchy. -/
def grouped {I J : Type} [Fintype I] [Fintype J] (s : Option T.Character)
    (a : I → T.Tag) (x : I → Spacetime) (b : J → T.Tag) (y : J → Spacetime) : ℂ :=
  let slots := (Fintype.equivFin (I ⊕ J)).symm
  T.correlation s ((Sum.elim a b) ∘ slots) (WithLp.toLp 2 ((Sum.elim x y) ∘ slots))

def weight {I : Type} [Fintype I] (a : I → T.Tag) : ℝ := ∑ i, ((a i).1 : ℝ)

def Within {I : Type} (r M η : ℝ) (x : I → Spacetime) (o : Spacetime) : Prop :=
  (∀ i, ‖x i - o‖ ≤ M*r) ∧ (∀ i j, i ≠ j → η*r ≤ ‖x i - x j‖)
def Clear {J : Type} (o : Spacetime) (y : J → Spacetime) (c : ℝ) : Prop :=
  (∀ i, c ≤ ‖o - y i‖) ∧ (∀ i j, i ≠ j → c ≤ ‖y i - y j‖)

structure OperatorProductExpansion : Prop where
  coefficients {I : Type} [Fintype I] (a : I → T.Tag) (M η ε : ℝ) :
    0 ≤ M → 0 < η → 0 < ε → ∀ j (i : T.Channel j), ∀ᶠ r : ℝ in 𝓝[>] 0,
    ∀ x o, Within r M η x o → ‖T.coefficient a j i x o‖ ≤ r ^ ((j:ℝ) - T.weight a - ε)
  remainder {I J : Type} [Fintype I] [Fintype J] (a : I → T.Tag) (b : J → T.Tag)
      (M η c ε : ℝ) : 0 ≤ M → 0 < η → 0 < c → 0 < ε → ∀ D : ℕ,
      ∀ᶠ r : ℝ in 𝓝[>] 0, ∀ x o y, Within r M η x o → Clear o y c → ∀ s,
      ‖T.grouped s a x b y -
        ∑ j : Fin (D+1), ∑ i : T.Channel j.val, T.coefficient a j.val i x o *
          T.grouped s (fun _ : Unit => ⟨j.val,T.actor j.val i⟩) (fun _ => o) b y‖
        ≤ r ^ ((D:ℝ) + 1 - T.weight a - ε)

/-- Four-dimensional Euclidean spacetime used by the OPE estimates. -/
abbrev OPEPoint := EuclideanSpace ℝ (Fin 4)

/-- Ordered configurations of `n` insertion points. -/
abbrev OPEPoints (n : ℕ) := PiLp 2 (fun _ : Fin n => OPEPoint)

/-- Complex time coordinates of an analytically continued correlation. -/
abbrev OPEComplexTimes (n : ℕ) := Fin n → ℂ

/-- Spatial coordinates of an analytically continued correlation. -/
abbrev OPESpacePoints (n : ℕ) := Fin n → YangMills.Space

/-- The tube of complex times with strictly ordered imaginary parts. -/
def orderedTube (n : ℕ) : Set (OPEComplexTimes n) :=
  {z | StrictMono fun i ↦ (z i).im}

/-- Continue a real configuration into ordered imaginary-time directions. -/
def complexShift {n : ℕ} (r : ℝ) (height : Fin n → ℝ)
    (x : OPEPoints n) : OPEComplexTimes n :=
  fun i ↦ (YangMills.time (x.ofLp i) : ℂ) +
    ((r * height i : ℝ) : ℂ) * Complex.I

/-- The purely imaginary times associated with a Euclidean configuration. -/
def imaginaryTimes {n : ℕ} (x : OPEPoints n) : OPEComplexTimes n :=
  fun i ↦ (YangMills.time (x.ofLp i) : ℂ) * Complex.I

/-- Spatial coordinates of a Euclidean configuration. -/
def spatialPoints {n : ℕ} (x : OPEPoints n) : OPESpacePoints n :=
  fun i ↦ YangMills.spatial (x.ofLp i)

/-- The product test used to smear an `n`-point correlation. -/
def tensorTest {n : ℕ} (tests : Fin n → YangMills.TestFunction)
    (x : OPEPoints n) : ℂ :=
  ∏ i, tests i (x.ofLp i)

structure Reconstructed : Prop where
  axioms : T.theory.Axioms
  faithful : T.theory.fields.Faithful
  injective (d : ℕ) : Injective (T.toLabel d)
  acts : ∃ (a : T.Tag) (f : YangMills.TestFunction), T.theory.fields.field (T.toLabel a.1 a.2) f ≠ 0
  covers : Surjective (fun a : T.Tag => T.toLabel a.1 a.2)
  represents : Surjective T.project
  normalized : IsProbabilityMeasure T.phaseMeasure
  fullSupport : T.phaseMeasure.IsOpenPosMeasure
  permutation (s : Option T.Character) {n : ℕ} (a : Fin n → T.Tag)
      (x : Points n) (hx : x ∈ WilsonFamily.separated n) (π : Equiv.Perm (Fin n)) :
    T.correlation s (a ∘ π) (WithLp.toLp 2 (x.ofLp ∘ π)) = T.correlation s a x
  smooth (s : Option T.Character) {n : ℕ} (a : Fin n → T.Tag) :
    ContDiffOn ℝ ∞ (T.correlation s a) (WilsonFamily.separated n)
  characterContinuity {n : ℕ} (a : Fin n → T.Tag) (x : Points n)
      (h : x ∈ WilsonFamily.separated n) : Continuous (fun i => T.correlation (some i) a x)
  mixture {n : ℕ} (a : Fin n → T.Tag) (x : Points n) (h : x ∈ WilsonFamily.separated n) :
    (∫ i, T.correlation (some i) a x ∂T.phaseMeasure) = T.correlation none a x
  analytic {n : ℕ} (v : Fin n → T.Tag) (space : OPESpacePoints n) :
    DifferentiableOn ℂ (fun z => T.continuation v z space) (orderedTube n)
  root {n : ℕ} (v : Fin n → T.Tag) (x : Points n) (h : StrictMono fun i => time (x i)) :
    T.continuation v (imaginaryTimes x) (spatialPoints x) = T.correlation (some T.selected) v x
  boundary {n : ℕ} (v : Fin n → T.Tag) (height : Fin n → ℝ) (h : StrictMono height)
      (tests : Fin n → YangMills.TestFunction) :
    Tendsto (fun r => ∫ x : Points n, T.continuation v (complexShift r height x) (spatialPoints x) *
      tensorTest tests x) (𝓝[>] 0)
      (𝓝 (T.theory.fields.vacuumExpectation (fun i => T.toLabel (v i).1 (v i).2) tests))

/-- Two insertions on the time axis at -r/2 and r/2. -/
def timePair (r : ℝ) : Points 2 :=
  WithLp.toLp 2 fun i => WithLp.toLp 2 (Fin.snoc (fun _ : Fin 3 => (0:ℝ))
    (Fin.append (fun _ : Fin 1 => -(r/2)) (fun _ : Fin 1 => r/2) i))
def traceTwo (r : ℝ) := T.correlation (some T.selected) (fun _ : Fin 2 => ⟨4,T.centeredTrace⟩) (timePair r)

/-- Elementary mass-shell kernels, including finite differential orders. -/
structure Mode where
  mass : ℝ≥0
  spatialOrder : ℕ
  timeOrder : ℕ
  numerator : Space → ℝ
  continuous : Continuous numerator
  homogeneous (p : Space) (r : ℝ) : 0 < r → numerator (r • p) = r^spatialOrder * numerator p
def Mode.kernel (m : Mode) (r : ℝ) (p : Space) : ℝ :=
  let E := Real.sqrt ((m.mass:ℝ)^2 + ‖p‖^2)
  1 / (2*E) * E^m.timeOrder * m.numerator p * Real.exp (-r*E)
structure Track where
  n : ℕ
  modes : Fin n → Mode
def wickProfile (terms : List (ℂ × Track)) (r : ℝ) : ℂ :=
  (terms.map fun (c,t) => c * ((∏ i, ∫ p : Space, (t.modes i).kernel r p : ℝ) : ℂ)).sum

structure TraceTest : Prop where
  centered (f : YangMills.TestFunction) :
    inner ℂ T.theory.fields.vacuum.1
      (T.theory.fields.field (T.toLabel 4 T.centeredTrace) f T.theory.fields.vacuum).1 = 0
  amplitudePositive : 0 < 3 * (Module.finrank ℝ g.lieAlgebra : ℝ) / Real.pi^4
  shortDistance : Tendsto (fun r : ℝ => (r^8 * (Real.log r⁻¹)^2) • T.traceTwo r)
    (𝓝[>] 0) (𝓝 ((3 * (Module.finrank ℝ g.lieAlgebra : ℝ) / Real.pi^4 : ℝ) : ℂ))
  excludes (terms : List (ℂ × Track)) : ¬ T.traceTwo =ᶠ[𝓝[>] 0] wickProfile terms

structure Properties (order : ℕ → ℕ) : Prop where
  wilson : C.Converges order (fun v => T.correlation none (T.project ∘ v))
  reconstruction : T.Reconstructed
  ope : T.OperatorProductExpansion
  nonfree : T.TraceTest
end Hierarchy


end YangMills
end

/-! # Part B, ours -/

noncomputable section
namespace YangMills
open MeasureTheory Filter Set
open scoped Topology BigOperators ContDiff Matrix.Norms.Frobenius

/-! ## The mass gap itself -/

namespace WightmanTheory
variable {H : HilbertSpace} {Labels : FieldLabels}

/-- No state has energy strictly between `0` and `Δ`. The last coordinate of the
energy-momentum vector is the energy, so this says that the Hamiltonian has no
spectrum in `(0, Δ)`, which is the wording of the official problem. -/
def HasGap (theory : WightmanTheory H Labels) (Δ : ℝ) : Prop :=
  0 < Δ ∧ theory.energyMomentum.projection {p | 0 < time p ∧ time p < Δ} = 0

/-- The official problem also asks that the mass, which is the supremum of all
such `Δ`, is finite. Without this a world with nothing but the vacuum would pass. -/
def HasMassGap (theory : WightmanTheory H Labels) : Prop :=
  {Δ | theory.HasGap Δ}.Nonempty ∧ BddAbove {Δ | theory.HasGap Δ}

end WightmanTheory

/-! ## The leading speed of asymptotic freedom

The copied condition `WilsonRegularity.running` accepts any positive slope. This fixes
the slope. It does not fix slower corrections. -/

namespace GaugeGroup

/-- The group is in one piece. The official problem means connected groups. -/
def IsConnectedGroup (g : GaugeGroup) : Prop :=
  IsConnected (g.image : Set (UnitaryRepresentation g.n))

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

/-- The coupling runs at the leading speed that asymptotic freedom predicts. -/
def WilsonFamily.IsAsymptoticallyFree {g : GaugeGroup} (C : WilsonFamily g) : Prop :=
  ∃ b : ℝ, 0 < b ∧ g.IsFreedomSlope b ∧ ∀ ε : ℝ, 0 < ε →
    ∀ᶠ N : ℕ in atTop, ∀ p, |C.beta N p / Real.log (C.mesh N)⁻¹ - b| < ε

/-! ## Classical local fields

The official problem asks for quantum fields "in correspondence with the
gauge-invariant local polynomials in the curvature `F` and its covariant
derivatives". We describe those polynomials without writing them out: they are
the numbers one can compute from finitely many derivatives of the potential at one
point, that do not change under gauge transformations, and that scale with a whole
number degree. Smooth functions that scale this way are polynomials. -/

abbrev MatrixOf (g : GaugeGroup) := Matrix (Fin (g.n + 1)) (Fin (g.n + 1)) ℂ

/-- A smooth classical gauge potential on spacetime. -/
structure Potential (g : GaugeGroup) where
  val : Axis → Spacetime → MatrixOf g
  smooth (i : Axis) : ContDiff ℝ ∞ (val i)
  inLieAlgebra (i : Axis) (x : Spacetime) : val i x ∈ g.lieAlgebra

/-- One step along axis `i`. -/
def unitStep (i : Axis) : Spacetime := EuclideanSpace.single i 1

/-- The derivative along axis `i`. -/
def partialD {g : GaugeGroup} (i : Axis) (f : Spacetime → MatrixOf g) (x : Spacetime) :
    MatrixOf g := fderiv ℝ f x (unitStep i)

/-- Look at a potential through a magnifying glass: `A(x)` becomes `r * A(r * x)`. -/
def Potential.zoom {g : GaugeGroup} (A : Potential g) (r : ℝ) : Potential g where
  val i := fun x => r • A.val i (r • x)
  smooth i := ((A.smooth i).comp (contDiff_id.const_smul r)).const_smul r
  inLieAlgebra i _ := g.lieAlgebra.smul_mem r (A.inLieAlgebra i _)

/-- `A'` is `A` seen after a smooth gauge transformation. -/
def GaugeRelated {g : GaugeGroup} (A A' : Potential g) : Prop :=
  ∃ t : Spacetime → MatrixOf g, ContDiff ℝ ∞ t ∧
    (∀ x, t x ∈ Set.range (fun u : g.image => (u.1 : MatrixOf g))) ∧
    ∀ i x, A'.val i x = t x * A.val i x * star (t x) + t x * partialD i (fun y => star (t y)) x

/-- `P` is a gauge-invariant local polynomial of degree `d`, evaluated at `0`. -/
structure IsClassicalField (g : GaugeGroup) (d : ℕ) (P : Potential g → ℂ) : Prop where
  isLocal : ∃ (k : ℕ)
    (p : ((j : Fin (k + 1)) → Axis → (Fin j.val → Axis) →
      Fin (g.n + 1) → Fin (g.n + 1) → ℂ) → ℂ),
    ContDiff ℝ ∞ p ∧ ∀ A : Potential g, P A = p fun j i along row column =>
      iteratedFDeriv ℝ j.val (A.val i) 0 (fun m => unitStep (along m)) row column
  invariant : ∀ A A', GaugeRelated A A' → P A = P A'
  degree : ∀ (A : Potential g) (r : ℝ), 0 < r → P (A.zoom r) = (r : ℂ) ^ d * P A

/-- The curvature `F`. -/
def curvature {g : GaugeGroup} (A : Potential g) (i j : Axis) (x : Spacetime) : MatrixOf g :=
  partialD i (A.val j) x - partialD j (A.val i) x + (A.val i x * A.val j x - A.val j x * A.val i x)

/-- `A` obeys the classical Yang-Mills equation near `0`. -/
def SolvesYangMills {g : GaugeGroup} (A : Potential g) : Prop :=
  ∀ᶠ x in 𝓝 (0 : Spacetime), ∀ j : Axis, ∑ i : Axis, (partialD i (curvature A i j) x +
    (A.val i x * curvature A i j x - curvature A i j x * A.val i x)) = 0

/-- Classical fields of degree at most `D`, where two count as the same when they
agree on every solution of the classical equation. -/
def onShellFields (g : GaugeGroup) (D : ℕ) :
    Submodule ℂ ({A : Potential g // SolvesYangMills A} → ℂ) :=
  Submodule.span ℂ {f | ∃ d ≤ D, ∃ P, IsClassicalField g d P ∧ f = fun A => P A.1}

/-! ## Classical fields as limits of lattice measurements -/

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

/-- `U` is what a grid of spacing `a` sees of the potential `A`: each edge carries
the parallel transport along that edge. -/
def IsTransport {g : GaugeGroup} (A : Potential g) (a : ℝ) (U : Edge → g.image) : Prop :=
  ∀ e : Edge, ∃ γ : ℝ → MatrixOf g, γ 0 = 1 ∧ γ 1 = (U e).val.val ∧
    ∀ s ∈ Set.Icc (0 : ℝ) 1, HasDerivWithinAt γ
      (γ s * (a • A.val e.2 (WithLp.toLp 2 (fun i => a * (e.1 i : ℝ)) + (s * a) • unitStep e.2)))
      (Set.Icc 0 1) s

/-- On a finer and finer grid, the measurement `O` turns into the classical field `P`. -/
def Represents {g : GaugeGroup} (O : LocalObservable g) (d : ℕ) (P : Potential g → ℂ) : Prop :=
  ∀ (A : Potential g) (U : ℝ → Edge → g.image), (∀ a, 0 < a → IsTransport A a (U a)) →
    Tendsto (fun a : ℝ => O.value (U a) / (a : ℂ) ^ d) (𝓝[>] 0) (𝓝 (P A))

/-- Every classical local field has a quantum partner. For each degree bound `D`:
the classical fields have a finite spanning list; each has a lattice measurement
that turns into it; the lattice measurements used by the theory are an invertible
mix of those (this is renormalization); and no quantum field is lost beyond what the
classical equation of motion already makes redundant. The list has no repeats or zeros,
so nothing of higher degree can hide behind an empty entry. `Field D` means degree at
most `D`, not exactly `D`. -/
def Hierarchy.HasAllLocalFields {g : GaugeGroup} {C : WilsonFamily g} (T : Hierarchy C) : Prop :=
  ∀ D : ℕ, ∃ (n : ℕ) (deg : Fin n → ℕ) (P : Fin n → Potential g → ℂ)
    (O : Fin n → LocalObservable g) (v : Fin n → C.Token) (q : Fin n → T.Field D)
    (mix : ℕ → ℕ → Matrix (Fin n) (Fin n) ℂ),
    (∀ k, deg k ≤ D ∧ IsClassicalField g (deg k) (P k) ∧ Represents (O k) (deg k) (P k)) ∧
    LinearIndependent ℂ P ∧
    (∀ d ≤ D, ∀ Q, IsClassicalField g d Q → Q ∈ Submodule.span ℂ (Set.range P)) ∧
    (∀ᶠ N : ℕ in atTop, ∀ p, IsUnit (mix N p).det ∧
      ∀ k x U, C.insertion N p (v k) x U = ∑ j, mix N p k j * (O j).at x U) ∧
    (∀ k, T.project (v k) = ⟨D, q k⟩) ∧
    Submodule.span ℂ (Set.range q) = ⊤ ∧
    Nonempty (T.Field D ≃ₗ[ℂ] onShellFields g D)

/-! ## Every phase is a real theory

The grid limit may be a blend of several phases, and the copied conditions ask only
the selected one to obey the axioms. A selected "phase" that is not a true part of the
blend would be a loophole, so we ask all of them. -/

/-- Each phase, not only the selected one, comes from a theory with all the axioms.
The last three conditions repeat `analytic`, `root` and `boundary` for that phase. -/
def Hierarchy.EveryPhaseIsATheory {g : GaugeGroup} {C : WilsonFamily g}
    (T : Hierarchy C) : Prop :=
  ∀ s : T.Character, ∃ (H : HilbertSpace) (L : FieldLabels) (theory : WightmanTheory H L)
    (label : ∀ d, T.Field d →ₗ[ℂ] L.carrier)
    (W : ∀ n : ℕ, (Fin n → T.Tag) → (Fin n → ℂ) → (Fin n → Space) → ℂ),
    theory.Axioms ∧
    (∀ n v space, DifferentiableOn ℂ (fun z => W n v z space) (Hierarchy.orderedTube n)) ∧
    (∀ n v (x : Points n), (StrictMono fun i => time (x i)) →
      W n v (Hierarchy.imaginaryTimes x) (Hierarchy.spatialPoints x) =
        T.correlation (some s) v x) ∧
    (∀ n v (height : Fin n → ℝ), StrictMono height → ∀ tests : Fin n → TestFunction,
      Tendsto (fun r => ∫ x : Points n, W n v (Hierarchy.complexShift r height x)
          (Hierarchy.spatialPoints x) * Hierarchy.tensorTest tests x) (𝓝[>] 0)
        (𝓝 (theory.fields.vacuumExpectation (fun i => label (v i).1 (v i).2) tests)))

/-! ## The stress tensor -/

/-- `f'` is the derivative of the test function `f` along axis `a`. -/
def IsDerivative (a : Axis) (f f' : TestFunction) : Prop :=
  ∀ x, f' x = fderiv ℝ f x (unitStep a)

/-- Among the fields of degree 4 there is a stress tensor `θ`: symmetric, conserved,
and adding it up over all of space gives energy and momentum. The last part is said
without infinite sums. `f` is `α(time)` on a ball of radius `R` and is anything
outside it; far-away parts commute with `φ(h)`, so they do not matter. The sign is `+`
for energy and `-` for momentum because `U(x) = exp(i(tH - x·P))`. Both indices of `θ`
are up, so conservation has no signs. With both down, the time-space entries flip. -/
def Hierarchy.HasStressTensor {g : GaugeGroup} {C : WilsonFamily g} (T : Hierarchy C) : Prop :=
  ∃ θ : Axis → Axis → T.Field 4,
    let Θ := fun a b => T.theory.fields.field (T.toLabel 4 (θ a b))
    (∀ a b, θ a b = θ b a) ∧
    (∀ b (f : TestFunction) (f' : Axis → TestFunction), (∀ a, IsDerivative a f (f' a)) →
      ∑ a, Θ a b (f' a) = 0) ∧
    (∀ b (h h' : TestFunction), HasCompactSupport h → IsDerivative b h h' →
      ∃ R : ℝ, ∀ (α : ℝ → ℂ) (f : TestFunction), ∫ t, α t = 1 →
        (∀ x, 1 ≤ |time x| → f x = 0) → (∀ x, ‖spatial x‖ ≤ R → f x = α (time x)) →
        ∀ (l : T.labels.carrier) (ψ : T.theory.fields.domain),
          Θ timeAxis b f (T.theory.fields.field l h ψ) -
            T.theory.fields.field l h (Θ timeAxis b f ψ) =
          ((if b = timeAxis then 1 else -1) * Complex.I) • T.theory.fields.field l h' ψ)

/-! ## The target -/

/-- Everything asked for except the gap. -/
structure Hierarchy.IsYangMills {g : GaugeGroup} {C : WilsonFamily g} (T : Hierarchy C)
    (order : ℕ → ℕ) : Prop where
  properties : T.Properties order
  phases : T.EveryPhaseIsATheory
  allFields : T.HasAllLocalFields
  stress : T.HasStressTensor

/-- **Yang-Mills existence and mass gap.** For every compact, connected, simple
gauge group there is a quantum field theory that obeys the Wightman axioms, is the
limit of Wilson's lattice theory with asymptotic freedom, is not free, contains all
the local fields and a stress tensor, and has a mass gap.

This asks for more than the official problem: the theory must come from Wilson's grid,
for every way of writing the group as matrices. A correct answer by another route would
not prove this exact statement. It asks for less in one place: the official text wants
the short-distance behavior to match perturbation theory, and only the leading part of
that is here. -/
def ExistenceAndMassGap : Prop :=
  ∀ g : GaugeGroup, g.IsSimple → g.IsConnectedGroup →
  ∃ C : WilsonFamily g, WilsonRegularity C ∧ C.IsAsymptoticallyFree ∧
  ∃ order : ℕ → ℕ, StrictMono order ∧
  ∃ T : Hierarchy C, T.IsYangMills order ∧ T.theory.HasMassGap

/-- A stronger form: every theory built this way has a gap, not only one of them.
Together with an existence proof for the same conditions it gives the target. -/
def EveryTheoryHasGap : Prop :=
  ∀ g : GaugeGroup, g.IsSimple → g.IsConnectedGroup →
  ∀ C : WilsonFamily g, WilsonRegularity C → C.IsAsymptoticallyFree →
  ∀ order : ℕ → ℕ, StrictMono order →
  ∀ T : Hierarchy C, T.IsYangMills order → T.theory.HasMassGap

theorem existence_and_mass_gap : ExistenceAndMassGap := by
  sorry

theorem every_theory_has_gap : EveryTheoryHasGap := by
  sorry

end YangMills
end
