/-! # Sanity checks: small true facts about the definitions in Challenge.lean

This is not a complete file. `lean/targets/sanity.sh` glues it to the end of the
definitions in `Challenge.lean`, so there is only one copy of them, and checks it. -/

/-- Forgetting faster implies forgetting slower. -/
theorem LatticeGap.mono {g : GaugeGroup} {haar : Measure g.image} {β m m' : ℝ}
    (h : LatticeGap g haar β m) (hm : m' ≤ m) : LatticeGap g haar β m' := by
  intro O P
  obtain ⟨K, hK⟩ := h O P
  refine ⟨|K|, fun l x => (hK l x).trans ?_⟩
  have hd : 0 ≤ boxDistance x := norm_nonneg _
  calc K * Real.exp (-m * boxDistance x) ≤ |K| * Real.exp (-m * boxDistance x) := by
        gcongr; exact le_abs_self K
    _ ≤ |K| * Real.exp (-m' * boxDistance x) := by gcongr

/-- The strong target really is stronger than the weak one. -/
theorem weak_of_strong (h : LatticeMassGap) : WeakLatticeGap := by
  intro g hs hc haar hp hh
  obtain ⟨b, c, C, _, _, hcpos, hev⟩ := h g hs hc haar hp hh
  filter_upwards [hev, eventually_gt_atTop 0] with β hβ hpos
  exact ⟨c * spacing b β, mul_pos hcpos (mul_pos (Real.rpow_pos_of_pos hpos _) (Real.exp_pos _)), hβ.1⟩

instance (g : GaugeGroup) : CompactSpace g.image :=
  isCompact_iff_compactSpace.mp (g.imageClosed.isCompact)

instance (g : GaugeGroup) : SecondCountableTopology g.image := by
  have : SecondCountableTopology (Matrix (Fin (g.n + 1)) (Fin (g.n + 1)) ℂ) :=
    inferInstanceAs (SecondCountableTopology (Fin (g.n + 1) → Fin (g.n + 1) → ℂ))
  exact (Topology.IsEmbedding.subtypeVal.comp
    Topology.IsEmbedding.subtypeVal).secondCountableTopology

theorem LocalObservable.bounded {g : GaugeGroup} (O : LocalObservable g) :
    ∃ B : ℝ, 0 ≤ B ∧ ∀ U, ‖O.value U‖ ≤ B := by
  obtain ⟨B, hB⟩ := (isCompact_range O.continuous).isBounded.exists_norm_le
  refine ⟨max B 0, le_max_right _ _, fun U => (hB _ ⟨U, rfl⟩).trans (le_max_left _ _)⟩

theorem wilsonEnergy_continuous {g : GaugeGroup} {l : ℕ+} :
    Continuous (fun U : Configuration g l => wilsonEnergy U) := by
  unfold wilsonEnergy plaquette
  fun_prop

theorem wilsonLaw_probability (g : GaugeGroup) (l : ℕ+) (β : ℝ) (haar : Measure g.image)
    [IsProbabilityMeasure haar] : IsProbabilityMeasure (wilsonLaw g l β haar) := by
  have hc : Continuous fun U : Configuration g l => Real.exp (-β * wilsonEnergy U) :=
    Real.continuous_exp.comp (continuous_const.mul wilsonEnergy_continuous)
  have hi : Integrable (fun U : Configuration g l => Real.exp (-β * wilsonEnergy U))
      (Measure.pi fun _ => haar) := by
    obtain ⟨B, hB⟩ := (isCompact_range hc).isBounded.exists_norm_le
    exact Integrable.of_bound hc.aestronglyMeasurable B (ae_of_all _ fun U => hB _ ⟨U, rfl⟩)
  have hpos : 0 < ∫ U : Configuration g l, Real.exp (-β * wilsonEnergy U)
      ∂(Measure.pi fun _ => haar) := integral_exp_pos hi
  constructor
  simp only [wilsonLaw]
  rw [withDensity_apply _ MeasurableSet.univ, Measure.restrict_univ,
    ← ofReal_integral_eq_lintegral_ofReal (hi.div_const _)
      (ae_of_all _ fun U => div_nonneg (Real.exp_pos _).le hpos.le), integral_div,
    div_self hpos.ne', ENNReal.ofReal_one]

/-- Rate zero is free: it holds for every group at every coupling. So all of the
content of a gap is in the rate being positive. -/
theorem latticeGap_zero (g : GaugeGroup) (haar : Measure g.image)
    [IsProbabilityMeasure haar] (β : ℝ) : LatticeGap g haar β 0 := by
  intro O P
  obtain ⟨A, hA, hO⟩ := O.bounded
  obtain ⟨B, hB, hP⟩ := P.bounded
  refine ⟨A * B + A * B, fun l x => ?_⟩
  have := wilsonLaw_probability g l β haar
  have h1 : ‖∫ U, O.at 0 U * P.at x U ∂wilsonLaw g l β haar‖ ≤ A * B := by
    simpa using norm_integral_le_of_norm_le_const (μ := wilsonLaw g l β haar)
      (ae_of_all _ fun U => (norm_mul_le (O.at 0 U) (P.at x U)).trans
        (mul_le_mul (hO _) (hP _) (norm_nonneg _) hA))
  have h2 : ‖∫ U, O.at 0 U ∂wilsonLaw g l β haar‖ ≤ A := by
    simpa using norm_integral_le_of_norm_le_const (μ := wilsonLaw g l β haar)
      (f := fun U => O.at 0 U) (ae_of_all _ fun U => hO _)
  have h3 : ‖∫ U, P.at x U ∂wilsonLaw g l β haar‖ ≤ B := by
    simpa using norm_integral_le_of_norm_le_const (μ := wilsonLaw g l β haar)
      (f := fun U => P.at x U) (ae_of_all _ fun U => hP _)
  simp only [neg_zero, zero_mul, Real.exp_zero, mul_one]
  refine (norm_sub_le _ _).trans (add_le_add h1 ?_)
  rw [norm_mul]
  exact mul_le_mul h2 h3 (norm_nonneg _) hA

/-- The random group elements at `β = 0` do not know about each other at all, so the
gap holds at every rate. A world like that has infinitely heavy particles. This is why
the target also asks for an upper bound on the rate. -/
theorem latticeGap_at_zero_coupling (g : GaugeGroup) (haar : Measure g.image)
    [IsProbabilityMeasure haar] (m : ℝ) : LatticeGap g haar 0 m := by
  classical
  by_cases hm : m ≤ 0
  · exact (latticeGap_zero g haar 0).mono hm
  push Not at hm
  intro O P
  obtain ⟨A, hA, hO⟩ := O.bounded
  obtain ⟨B, hB, hP⟩ := P.bounded
  -- `R` is so large that measurements further apart than `R` share no edge.
  obtain ⟨R, hR⟩ : ∃ R : ℝ, ∀ e ∈ O.support, ∀ f ∈ P.support, ∀ i, |((e.1 i - f.1 i : ℤ) : ℝ)| ≤ R := by
    refine ⟨∑ e ∈ O.support, ∑ f ∈ P.support, ∑ i, |((e.1 i - f.1 i : ℤ) : ℝ)|, ?_⟩
    intro e he f hf i
    refine (Finset.single_le_sum (f := fun i => |((e.1 i - f.1 i : ℤ) : ℝ)|)
      (fun _ _ => abs_nonneg _) (Finset.mem_univ i)).trans ?_
    refine (Finset.single_le_sum (f := fun f : Edge => ∑ i, |((e.1 i - f.1 i : ℤ) : ℝ)|)
      (fun _ _ => Finset.sum_nonneg fun _ _ => abs_nonneg _) hf).trans ?_
    exact Finset.single_le_sum (f := fun e : Edge => ∑ f ∈ P.support, ∑ i, |((e.1 i - f.1 i : ℤ) : ℝ)|)
      (fun _ _ => Finset.sum_nonneg fun _ _ => Finset.sum_nonneg fun _ _ => abs_nonneg _) he
  refine ⟨(A * B + A * B) * Real.exp (m * R), fun l x => ?_⟩
  have := wilsonLaw_probability g l 0 haar
  have hlaw : wilsonLaw g l 0 haar = Measure.pi fun _ => haar := by
    simp [wilsonLaw]
  by_cases hx : boxDistance x ≤ R
  · obtain h0 : ‖covariance g haar 0 O P x‖ ≤ A * B + A * B := by
      have h1 : ‖∫ U, O.at 0 U * P.at x U ∂wilsonLaw g l 0 haar‖ ≤ A * B := by
        simpa using norm_integral_le_of_norm_le_const (μ := wilsonLaw g l 0 haar)
          (ae_of_all _ fun U => (norm_mul_le (O.at 0 U) (P.at x U)).trans
            (mul_le_mul (hO _) (hP _) (norm_nonneg _) hA))
      have h2 : ‖∫ U, O.at 0 U ∂wilsonLaw g l 0 haar‖ ≤ A := by
        simpa using norm_integral_le_of_norm_le_const (μ := wilsonLaw g l 0 haar)
          (f := fun U => O.at 0 U) (ae_of_all _ fun U => hO _)
      have h3 : ‖∫ U, P.at x U ∂wilsonLaw g l 0 haar‖ ≤ B := by
        simpa using norm_integral_le_of_norm_le_const (μ := wilsonLaw g l 0 haar)
          (f := fun U => P.at x U) (ae_of_all _ fun U => hP _)
      refine (norm_sub_le _ _).trans (add_le_add h1 ?_)
      rw [norm_mul]
      exact mul_le_mul h2 h3 (norm_nonneg _) hA
    refine h0.trans ?_
    rw [mul_assoc, ← Real.exp_add]
    refine le_mul_of_one_le_right (by positivity) (Real.one_le_exp ?_)
    nlinarith
  · push Not at hx
    have hzero : covariance g haar 0 O P x = 0 := by
      let S : Finset (Site l × Axis) :=
        O.support.image fun e => (0 + fun i => (e.1 i : ZMod l.val), e.2)
      let T : Finset (Site l × Axis) :=
        P.support.image fun e => (x + fun i => (e.1 i : ZMod l.val), e.2)
      have hST : Disjoint S T := by
        rw [Finset.disjoint_left]
        intro z hz hz'
        obtain ⟨e, he, rfl⟩ := Finset.mem_image.mp hz
        obtain ⟨f, hf, hfe⟩ := Finset.mem_image.mp hz'
        refine absurd ?_ (not_le.mpr hx)
        have hR0 : 0 ≤ R := (abs_nonneg _).trans (hR e he f hf 0)
        rw [boxDistance, pi_norm_le_iff_of_nonneg hR0]
        intro i
        have hi : x i = ((e.1 i - f.1 i : ℤ) : ZMod l.val) := by
          have := congrFun (congrArg Prod.fst hfe) i
          simp only [Pi.add_apply, Pi.zero_apply, zero_add] at this
          push_cast
          rw [← this]; ring
        refine le_trans ?_ (hR e he f hf i)
        rw [Real.norm_eq_abs, hi, ← Int.cast_abs, ← Int.cast_abs, Int.cast_le,
          Int.abs_eq_natAbs, Int.abs_eq_natAbs, Int.ofNat_le]
        exact ZMod.natAbs_min_of_le_div_two l.val _ _ (ZMod.coe_valMinAbs _)
          (ZMod.natAbs_valMinAbs_le _)
      have hind := (ProbabilityTheory.iIndepFun_pi (𝓧 := fun _ : Site l × Axis => g.image)
        (μ := fun _ => haar) (X := fun _ u => u) (fun _ => aemeasurable_id)).indepFun_finset
          S T hST (fun i => measurable_pi_apply i)
      let ext (F : Finset (Site l × Axis)) (w : F → g.image) : Configuration g l :=
        fun e => if h : e ∈ F then w ⟨e, h⟩ else 1
      have hext (F : Finset (Site l × Axis)) : Continuous (ext F) := by
        refine continuous_pi fun e => ?_
        by_cases h : e ∈ F
        · simpa [ext, h] using continuous_apply (⟨e, h⟩ : F)
        · simpa [ext, h] using continuous_const
      have hatc (Q : LocalObservable g) (y : Site l) : Continuous (fun U => Q.at y U) :=
        Q.continuous.comp (continuous_pi fun e => continuous_apply _)
      have hOeq (U : Configuration g l) : O.at 0 U = O.at 0 (ext S fun i => U i) := by
        refine O.isLocal _ _ fun e he => ?_
        have : ((0 + fun i => (e.1 i : ZMod l.val), e.2) : Site l × Axis) ∈ S :=
          Finset.mem_image_of_mem _ he
        simp only [ext, dite_eq_left this]
      have hPeq (U : Configuration g l) : P.at x U = P.at x (ext T fun i => U i) := by
        refine P.isLocal _ _ fun e he => ?_
        have : ((x + fun i => (e.1 i : ZMod l.val), e.2) : Site l × Axis) ∈ T :=
          Finset.mem_image_of_mem _ he
        simp only [ext, dite_eq_left this]
      have h2 := hind.comp (φ := fun w => O.at 0 (ext S w)) (ψ := fun w => P.at x (ext T w))
        ((hatc O 0).comp (hext S)).measurable ((hatc P x).comp (hext T)).measurable
      have hrS : Continuous fun (U : Configuration g l) (i : S) => U i :=
        continuous_pi fun i => continuous_apply _
      have hrT : Continuous fun (U : Configuration g l) (i : T) => U i :=
        continuous_pi fun i => continuous_apply _
      have h3 := h2.integral_mul_eq_mul_integral
        (((hatc O 0).comp (hext S)).comp hrS).aestronglyMeasurable
        (((hatc P x).comp (hext T)).comp hrT).aestronglyMeasurable
      have e1 : (fun U : Configuration g l => O.at 0 U) =
          (fun w => O.at 0 (ext S w)) ∘ fun U (i : S) => U i := funext hOeq
      have e2 : (fun U : Configuration g l => P.at x U) =
          (fun w => P.at x (ext T w)) ∘ fun U (i : T) => U i := funext hPeq
      have e3 : (fun U : Configuration g l => O.at 0 U * P.at x U) =
          ((fun w => O.at 0 (ext S w)) ∘ fun U (i : S) => U i) *
          ((fun w => P.at x (ext T w)) ∘ fun U (i : T) => U i) := by
        rw [← e1, ← e2]; rfl
      rw [covariance, hlaw, sub_eq_zero, e1, e2, e3]
      exact h3
    rw [hzero, norm_zero]
    positivity

/-- The list of measurements is not empty: the trace around one square is one. -/
def squareTrace (g : GaugeGroup) (i j : Axis) : LocalObservable g where
  support := {(0, i), (Pi.single i 1, j), (Pi.single j 1, i), (0, j)}
  value U := ((U (0,i) * (U (Pi.single i 1,j) *
    ((U (Pi.single j 1,i))⁻¹ * (U (0,j))⁻¹))).val.val).trace
  continuous := by fun_prop
  isLocal U V h := by
    rw [h (0,i) (by simp), h (Pi.single i 1,j) (by simp), h (Pi.single j 1,i) (by simp),
      h (0,j) (by simp)]
  invariant t U := by
    have e : (t 0 * U (0,i) * (t (0 + Pi.single i 1))⁻¹) *
        ((t (Pi.single i 1) * U (Pi.single i 1,j) * (t (Pi.single i 1 + Pi.single j 1))⁻¹) *
        ((t (Pi.single j 1) * U (Pi.single j 1,i) * (t (Pi.single j 1 + Pi.single i 1))⁻¹)⁻¹ *
          (t 0 * U (0,j) * (t (0 + Pi.single j 1))⁻¹)⁻¹)) =
        t 0 * (U (0,i) * (U (Pi.single i 1,j) *
          ((U (Pi.single j 1,i))⁻¹ * (U (0,j))⁻¹))) * (t 0)⁻¹ := by
      rw [zero_add, zero_add, add_comm (Pi.single j 1) (Pi.single i 1)]
      group
    dsimp only
    rw [e]
    simp only [Subgroup.coe_mul, Submonoid.coe_mul, Subgroup.coe_inv]
    rw [Matrix.trace_mul_comm, ← mul_assoc, ← Submonoid.coe_mul, inv_mul_cancel]
    simp

/-- On a periodic box this is exactly the square used in Wilson's energy. -/
theorem squareTrace_at (g : GaugeGroup) (i j : Axis) {l : ℕ+} (x : Site l)
    (U : Configuration g l) :
    (squareTrace g i j).at x U = ((plaquette U x i j).val.val).trace := by
  have h (k : Axis) : (fun n => (((Pi.single k 1 : Axis → ℤ) n : ℤ) : ZMod l.val)) =
      Pi.single k 1 := by
    ext n; by_cases hn : n = k
    · subst hn; simp
    · simp [hn]
  have h0 : (x + fun n => (((0 : Axis → ℤ) n : ℤ) : ZMod l.val)) = x := by ext n; simp
  simp only [LocalObservable.at, squareTrace, plaquette, h, h0]

#print axioms LatticeGap.mono
#print axioms weak_of_strong
#print axioms LocalObservable.bounded
#print axioms wilsonEnergy_continuous
#print axioms wilsonLaw_probability
#print axioms latticeGap_zero
#print axioms latticeGap_at_zero_coupling
#print axioms squareTrace_at

end YangMills
end
