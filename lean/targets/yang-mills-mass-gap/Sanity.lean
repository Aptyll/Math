/-! # Sanity checks: small true facts about the definitions in Challenge.lean

This is not a complete file. `lean/targets/sanity.sh` glues it to the end of the
definitions in `Challenge.lean`, so there is only one copy of them, and checks it. -/

theorem measurable_window (c : ℝ) :
    MeasurableSet {p : Spacetime | 0 < time p ∧ time p < c} := by
  have ht : Continuous time := by unfold time; fun_prop
  exact (show IsOpen ({p : Spacetime | 0 < time p} ∩ {p | time p < c}) from
    (isOpen_lt continuous_const ht).inter (isOpen_lt ht continuous_const)).measurableSet

/-- A smaller gap is easier. -/
theorem WightmanTheory.HasGap.mono {H : HilbertSpace} {L : FieldLabels}
    {T : WightmanTheory H L} {a b : ℝ} (h : T.HasGap b) (ha : 0 < a) (hab : a ≤ b) :
    T.HasGap a := by
  refine ⟨ha, ?_⟩
  have := T.energyMomentum.intersection (measurable_window b) (measurable_window a)
  rw [h.2, ContinuousLinearMap.zero_comp] at this
  rw [this]
  congr 1
  ext p
  simp only [mem_inter_iff, mem_ofPred_eq]
  constructor
  · exact fun hp => ⟨⟨hp.1, hp.2.trans_le hab⟩, hp⟩
  · exact fun hp => hp.2

theorem target_of_existence_and_every
    (exist : ∀ g : GaugeGroup, g.IsSimple → g.IsConnectedGroup →
      ∃ C : WilsonFamily g, WilsonRegularity C ∧ C.IsAsymptoticallyFree ∧
      ∃ order : ℕ → ℕ, StrictMono order ∧
      ∃ T : Hierarchy C, T.Properties order ∧ T.HasAllLocalFields)
    (every : EveryTheoryHasGap) : ExistenceAndMassGap := by
  intro g hs hc
  obtain ⟨C, hr, hf, o, ho, T, hp, hl⟩ := exist g hs hc
  exact ⟨C, hr, hf, o, ho, T, hp, hl, every g hs hc C hr hf o ho T hp hl⟩

section Vacuum
variable {H : HilbertSpace} {L : FieldLabels} (T : WightmanTheory H L)

theorem normSq_projection {A : Set Spacetime} (hA : MeasurableSet A) (ψ : H.carrier) :
    ((‖T.energyMomentum.projection A ψ‖ ^ 2 : ℝ) : ℂ) =
      ((T.energyMomentum.diagonal ψ).real A : ℂ) := by
  have h1 := T.energyMomentum.intersection hA hA
  rw [inter_self] at h1
  rw [T.energyMomentum.diagonalIdentity hA]
  nth_rewrite 2 [← h1]
  rw [ContinuousLinearMap.comp_apply, ← ContinuousLinearMap.adjoint_inner_left,
    T.energyMomentum.selfAdjoint hA, inner_self_eq_norm_sq_to_K]
  norm_cast

theorem projection_union {A B : Set Spacetime} (hA : MeasurableSet A) (hB : MeasurableSet B)
    (hd : Disjoint A B) (ψ : H.carrier) :
    T.energyMomentum.projection (A ∪ B) ψ =
      T.energyMomentum.projection A ψ + T.energyMomentum.projection B ψ := by
  let R : ℕ → Set Spacetime := fun n => if n = 0 then A else if n = 1 then B else ∅
  have hu : (⋃ n, R n) = A ∪ B := by
    ext x
    simp only [mem_iUnion, mem_union]
    constructor
    · rintro ⟨n, hn⟩
      by_cases h0 : n = 0
      · left; simpa [R, h0] using hn
      · by_cases h1 : n = 1
        · right; simpa [R, h1] using hn
        · simp [R, h0, h1] at hn
    · rintro (h | h)
      · exact ⟨0, by simpa [R] using h⟩
      · exact ⟨1, by simpa [R] using h⟩
  have hs := T.energyMomentum.countablyAdditive R
    (fun n => by dsimp only [R]; split_ifs <;> first | assumption | exact MeasurableSet.empty)
    (fun i j hij => by
      dsimp only [Function.onFun, R]
      split_ifs <;> first | (exfalso; omega) | exact hd | exact hd.symm | simp) ψ
  rw [hu] at hs
  have h2 : HasSum (fun n => T.energyMomentum.projection (R n) ψ)
      (∑ n ∈ Finset.range 2, T.energyMomentum.projection (R n) ψ) := by
    apply hasSum_sum_of_ne_finset_zero
    intro n hn
    simp only [Finset.mem_range, not_lt] at hn
    have h0 : n ≠ 0 := by omega
    have h1 : n ≠ 1 := by omega
    simp [R, h0, h1, T.energyMomentum.empty]
  have := hs.unique h2
  simpa [Finset.sum_range_succ, R] using this

/-- A state that translations leave alone has all of its energy-momentum at `0`. -/
theorem projection_zero_of_invariant (hT : T.Axioms) (ψ : H.carrier)
    (h : ∀ x, T.translations.operator x ψ = ψ) :
    T.energyMomentum.projection {0} ψ = ψ := by
  have hd : T.energyMomentum.diagonal ψ =
      (ENNReal.ofReal (‖ψ‖ ^ 2)) • Measure.dirac (0 : Spacetime) := by
    have : IsFiniteMeasure ((ENNReal.ofReal (‖ψ‖ ^ 2)) • Measure.dirac (0 : Spacetime)) :=
      Measure.smul_finite _ ENNReal.ofReal_ne_top
    apply Measure.ext_of_charFun
    ext x
    rw [hT.w0.spectralRepresentation, h x, inner_self_eq_norm_sq_to_K, charFun_apply,
      integral_smul_measure, integral_dirac]
    simp
  have h0 : T.energyMomentum.projection {0}ᶜ ψ = 0 := by
    have := normSq_projection T (measurableSet_singleton (0 : Spacetime)).compl ψ
    rw [hd] at this
    simp [measureReal_def] at this
    exact this
  have hs := projection_union T (measurableSet_singleton (0 : Spacetime))
    (measurableSet_singleton (0 : Spacetime)).compl disjoint_compl_right ψ
  rw [h0, add_zero, union_compl_self, T.energyMomentum.univ] at hs
  exact hs.symm

theorem vacuum_translation (hT : T.Axioms) (x : Spacetime) :
    T.translations.operator x T.fields.vacuum.1 = T.fields.vacuum.1 := by
  rw [← T.translationCompatibility]
  exact hT.w2.vacuumInvariant _

/-- Zero energy-momentum happens only in the vacuum. -/
theorem projection_zero_of_orthogonal (hT : T.Axioms) (ψ : H.carrier)
    (h : inner ℂ T.fields.vacuum.1 ψ = 0) : T.energyMomentum.projection {0} ψ = 0 := by
  have m0 := measurableSet_singleton (0 : Spacetime)
  set φ := T.energyMomentum.projection {0} ψ with hφ
  have hid : T.energyMomentum.projection {0} φ = φ := by
    have := T.energyMomentum.intersection m0 m0
    rw [inter_self] at this
    rw [hφ, ← ContinuousLinearMap.comp_apply, this]
  have hc : T.energyMomentum.projection {0}ᶜ φ = 0 := by
    have := T.energyMomentum.intersection m0.compl m0
    rw [compl_inter_self, T.energyMomentum.empty] at this
    rw [hφ, ← ContinuousLinearMap.comp_apply, this]
    rfl
  have hae : ∀ᵐ p ∂T.energyMomentum.diagonal φ, p = 0 := by
    have := normSq_projection T m0.compl φ
    rw [hc] at this
    rw [ae_iff]
    have h' : (T.energyMomentum.diagonal φ).real {0}ᶜ = 0 := by
      have : (((T.energyMomentum.diagonal φ).real {0}ᶜ : ℝ) : ℂ) = 0 := by rw [← this]; simp
      exact_mod_cast this
    rw [measureReal_eq_zero_iff] at h'
    exact h'
  have hchar (x : Spacetime) :
      inner ℂ φ (T.translations.operator x φ) = inner ℂ φ φ := by
    rw [← hT.w0.spectralRepresentation φ x]
    have h0 : T.translations.operator (0 : Spacetime) φ = φ := by
      rw [T.translations.identity]; rfl
    nth_rewrite 3 [← h0]
    rw [← hT.w0.spectralRepresentation φ 0, charFun_apply, charFun_apply]
    apply integral_congr_ae
    filter_upwards [hae] with p hp
    simp [hp]
  have hfix (x : Spacetime) : T.translations.operator x φ = φ := by
    rw [← sub_eq_zero, ← norm_eq_zero, ← sq_eq_zero_iff]
    have h1 := @norm_sub_sq ℂ _ _ _ _ (T.translations.operator x φ) φ
    rw [h1, T.translations.unitary]
    have h2 : RCLike.re (inner ℂ (T.translations.operator x φ) φ) = ‖φ‖ ^ 2 := by
      rw [← inner_conj_symm, hchar, inner_self_eq_norm_sq_to_K]
      norm_cast
    rw [h2]; ring
  obtain ⟨c, hcφ⟩ := hT.w0.uniqueVacuum φ hfix
  have horth : inner ℂ T.fields.vacuum.1 φ = 0 := by
    rw [hφ, ← ContinuousLinearMap.adjoint_inner_left, T.energyMomentum.selfAdjoint m0,
      projection_zero_of_invariant T hT _ (vacuum_translation T hT), h]
  have : inner ℂ φ φ = (0 : ℂ) := by
    nth_rewrite 1 [← hcφ]
    rw [inner_smul_left, horth, mul_zero]
  exact inner_self_eq_zero.mp this

theorem measurable_below (c : ℝ) : MeasurableSet {p : Spacetime | time p < c} := by
  have ht : Continuous time := by unfold time; fun_prop
  exact (isOpen_lt ht continuous_const).measurableSet

theorem projection_mono_zero {A B : Set Spacetime} (hA : MeasurableSet A)
    (hB : MeasurableSet B) (hAB : A ⊆ B) {ψ : H.carrier}
    (h : T.energyMomentum.projection B ψ = 0) : T.energyMomentum.projection A ψ = 0 := by
  have := T.energyMomentum.intersection hA hB
  rw [inter_eq_self_of_subset_left hAB] at this
  rw [← this, ContinuousLinearMap.comp_apply, h, map_zero]

/-- **The gap means what it should.** If there is a gap `Δ`, then every state with no
vacuum in it has all of its energy at `Δ` or above. -/
theorem energy_at_least_gap (hT : T.Axioms) {Δ : ℝ} (hΔ : T.HasGap Δ) (ψ : H.carrier)
    (h : inner ℂ T.fields.vacuum.1 ψ = 0) :
    T.energyMomentum.projection {p | time p < Δ} ψ = 0 := by
  have mc : MeasurableSet forwardCone := by
    have h1 : Continuous fun x : Spacetime => ‖spatial x‖ := by
      unfold spatial
      exact ((PiLp.continuous_toLp 2 (fun _ : SpaceAxis => ℝ)).comp (by fun_prop)).norm
    have h2 : Continuous time := by unfold time; fun_prop
    exact (isClosed_le h1 h2).measurableSet
  have m0 := measurableSet_singleton (0 : Spacetime)
  have mw := measurable_window Δ
  have hw : T.energyMomentum.projection ({p | 0 < time p ∧ time p < Δ} \ {0}) ψ = 0 :=
    projection_mono_zero T (mw.diff m0) mw sdiff_subset (by rw [hΔ.2]; rfl)
  have hz := projection_zero_of_orthogonal T hT ψ h
  have hv : T.energyMomentum.projection (forwardConeᶜ \
      ({0} ∪ ({p | 0 < time p ∧ time p < Δ} \ {0}))) ψ = 0 :=
    projection_mono_zero T (mc.compl.diff (m0.union (mw.diff m0))) mc.compl sdiff_subset
      (by rw [hT.w0.positiveEnergy]; rfl)
  have hall : T.energyMomentum.projection (({0} ∪ ({p | 0 < time p ∧ time p < Δ} \ {0})) ∪
      (forwardConeᶜ \ ({0} ∪ ({p | 0 < time p ∧ time p < Δ} \ {0})))) ψ = 0 := by
    rw [projection_union T (m0.union (mw.diff m0)) (mc.compl.diff (m0.union (mw.diff m0)))
      disjoint_sdiff_right, projection_union T m0 (mw.diff m0) disjoint_sdiff_right, hz, hw, hv]
    simp
  refine projection_mono_zero T (measurable_below Δ)
    ((m0.union (mw.diff m0)).union (mc.compl.diff (m0.union (mw.diff m0)))) ?_ hall
  intro p hp
  rw [union_sdiff_self]
  by_cases hcone : p ∈ forwardCone
  · left
    have ht : 0 ≤ time p := (norm_nonneg _).trans hcone
    rcases ht.eq_or_lt with ht | ht
    · left
      have hs : spatial p = 0 := by
        rw [← norm_le_zero_iff]; exact (show ‖spatial p‖ ≤ time p from hcone).trans ht.symm.le
      rw [mem_singleton_iff]
      ext i
      refine Fin.lastCases ?_ (fun j => ?_) i
      · exact ht.symm
      · exact congrArg (fun v : Space => v j) hs
    · by_cases h0 : p = 0
      · left; exact h0
      · right; exact ⟨⟨ht, hp⟩, h0⟩
  · right; exact hcone

/-- **Why the mass must be finite.** If every `Δ` were a gap, there would be nothing in
the world but the vacuum. -/
theorem only_vacuum_of_every_gap (hT : T.Axioms) (h : ∀ Δ : ℝ, 0 < Δ → T.HasGap Δ)
    (ψ : H.carrier) (hψ : inner ℂ T.fields.vacuum.1 ψ = 0) : ψ = 0 := by
  have hlim : T.energyMomentum.diagonal ψ Set.univ = 0 := by
    have hu : (Set.univ : Set Spacetime) = ⋃ n : ℕ, {p | time p < (n : ℝ) + 1} := by
      ext p
      simp only [mem_univ, mem_iUnion, true_iff]
      obtain ⟨n, hn⟩ := exists_nat_gt (time p)
      exact ⟨n, hn.trans (lt_add_one _)⟩
    rw [hu, measure_iUnion_null_iff]
    intro n
    have h1 := energy_at_least_gap T hT (h ((n : ℝ) + 1) (by positivity)) ψ hψ
    have h2 := normSq_projection T (measurable_below ((n : ℝ) + 1)) ψ
    rw [h1] at h2
    have h3 : (((T.energyMomentum.diagonal ψ).real {p | time p < (n : ℝ) + 1} : ℝ) : ℂ) = 0 := by
      rw [← h2]; simp
    exact (measureReal_eq_zero_iff).mp (by exact_mod_cast h3)
  have h2 := normSq_projection T MeasurableSet.univ ψ
  rw [T.energyMomentum.univ, measureReal_def, hlim] at h2
  have h4 : ((‖ψ‖ ^ 2 : ℝ) : ℂ) = 0 := by simpa using h2
  have : ‖ψ‖ ^ 2 = 0 := by exact_mod_cast h4
  exact norm_eq_zero.mp (sq_eq_zero_iff.mp this)

end Vacuum
#print axioms measurable_window
#print axioms WightmanTheory.HasGap.mono
#print axioms target_of_existence_and_every
#print axioms normSq_projection
#print axioms projection_union
#print axioms projection_zero_of_invariant
#print axioms vacuum_translation
#print axioms projection_zero_of_orthogonal
#print axioms measurable_below
#print axioms projection_mono_zero
#print axioms energy_at_least_gap
#print axioms only_vacuum_of_every_gap

end YangMills
end
