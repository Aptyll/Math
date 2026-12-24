import Mathlib

/-!
# One good box makes every bigger box good

Fill a box with a field and let `f` be the log of its total weight. Compare 16 small boxes with one
box twice as wide. If the difference is at most 1/80, then it shrinks very fast each time the box
doubles again.

This is only the arithmetic. It holds for any `f` that has a positive transfer matrix along every
side (`HasTransfer`). That Wilson's rule has one is a textbook fact, and it is NOT proved here.

The idea is not ours. See content/proofs/one-good-box-makes-bigger-boxes-good.md for credits.
-/

namespace OneBox

/-- The four whole-number side lengths of a box. -/
abbrev Sides := Fin 4 → ℕ

/-- `f` is the log of a total weight that can be computed by a positive transfer matrix along
every side. Fix a box and one of its sides. There are nonnegative numbers `w j` with a finite sum
(the eigenvalues) so that when that side has length `n`, the total weight is `∑ j, w j ^ n`. -/
def HasTransfer (f : Sides → ℝ) : Prop :=
  ∀ (x : Sides) (i : Fin 4), (∀ k, 1 ≤ x k) →
    ∃ w : ℕ → ℝ, (∀ j, 0 ≤ w j) ∧ Summable w ∧
      ∀ n : ℕ, 1 ≤ n → Real.exp (f (Function.update x i n)) = ∑' j, w j ^ n

/-- The box with four equal sides. -/
def cube (t : ℕ) : Sides := fun _ => t

/-- The one-box number: 16 small boxes against one box twice as wide. -/
def defect (f : Sides → ℝ) (t : ℕ) : ℝ := 16 * f (cube t) - f (cube (2 * t))

/-- sum of squares is at most the square of the sum -/
lemma sq_tsum_le {x : ℕ → ℝ} (h0 : ∀ j, 0 ≤ x j) (hs : Summable x) :
    Summable (fun j => x j ^ 2) ∧ ∑' j, x j ^ 2 ≤ (∑' j, x j) ^ 2 := by
  have hle : ∀ j, x j ≤ ∑' j, x j := fun j => hs.le_tsum j (fun i _ => h0 i)
  have hb : ∀ j, x j ^ 2 ≤ (∑' j, x j) * x j := fun j => by
    rw [sq]; exact mul_le_mul_of_nonneg_right (hle j) (h0 j)
  have hsq : Summable (fun j => x j ^ 2) :=
    Summable.of_nonneg_of_le (fun j => sq_nonneg _) hb (hs.mul_left _)
  refine ⟨hsq, ?_⟩
  calc ∑' j, x j ^ 2 ≤ ∑' j, (∑' j, x j) * x j := hsq.tsum_le_tsum hb (hs.mul_left _)
    _ = (∑' j, x j) ^ 2 := by rw [tsum_mul_left, sq]

/-- the same, leaving one term out -/
lemma sq_rest_le {x : ℕ → ℝ} (h0 : ∀ j, 0 ≤ x j) (hs : Summable x) (i : ℕ) :
    ∑' j, x j ^ 2 - x i ^ 2 ≤ (∑' j, x j - x i) ^ 2 := by
  classical
  let y : ℕ → ℝ := fun j => if j = i then 0 else x j
  have hy0 : ∀ j, 0 ≤ y j := fun j => by by_cases h : j = i <;> simp [y, h, h0 j]
  have hys : Summable y := Summable.of_nonneg_of_le hy0
    (fun j => by by_cases h : j = i <;> simp [y, h, h0]) hs
  have h1 : ∑' j, x j = x i + ∑' j, y j := hs.tsum_eq_add_tsum_ite i
  have h2 : ∑' j, x j ^ 2 = x i ^ 2 + ∑' j, y j ^ 2 := by
    rw [(sq_tsum_le h0 hs).1.tsum_eq_add_tsum_ite i]
    congr 1
    refine tsum_congr fun j => ?_
    by_cases h : j = i <;> simp [y, h]
  have := (sq_tsum_le hy0 hys).2
  rw [h1, h2]
  calc x i ^ 2 + ∑' j, y j ^ 2 - x i ^ 2 = ∑' j, y j ^ 2 := by ring
    _ ≤ (∑' j, y j) ^ 2 := this
    _ = _ := by ring

/-- The key inequality. Doubling the length squares the defect. -/
lemma key {x : ℕ → ℝ} (h0 : ∀ j, 0 ≤ x j) (hs : Summable x) :
    2 * ((∑' j, x j ^ 2) ^ 2 - ∑' j, x j ^ 4) ≤ ((∑' j, x j) ^ 2 - ∑' j, x j ^ 2) ^ 2 := by
  classical
  obtain ⟨hs2, h12⟩ := sq_tsum_le h0 hs
  have hs4 : Summable (fun j => x j ^ 4) := by
    have := (sq_tsum_le (fun j => sq_nonneg (x j)) hs2).1
    refine this.congr fun j => by ring
  set S := ∑' j, x j with hS
  set Q := ∑' j, x j ^ 2 with hQ
  have hle : ∀ j, x j ≤ S := fun j => hs.le_tsum j (fun i _ => h0 i)
  -- the defect as a single sum
  have hg : Summable (fun j => x j * (S - x j)) := by
    refine ((hs.mul_right S).sub hs2).congr fun j => by ring
  have hO : S ^ 2 - Q = ∑' j, x j * (S - x j) := by
    calc S ^ 2 - Q = (∑' j, x j * S) - ∑' j, x j ^ 2 := by rw [tsum_mul_right, sq]
      _ = ∑' j, (x j * S - x j ^ 2) := ((hs.mul_right S).tsum_sub hs2).symm
      _ = _ := tsum_congr fun j => by ring
  have hO0 : 0 ≤ S ^ 2 - Q := by linarith
  -- each term is at most half of it
  have hhalf : ∀ i, 2 * (x i * (S - x i)) ≤ S ^ 2 - Q := fun i => by
    rw [hO, hg.tsum_eq_add_tsum_ite i]
    have hy : Summable (fun j => if j = i then 0 else x j) := Summable.of_nonneg_of_le
      (fun j => by by_cases h : j = i <;> simp [h, h0 j])
      (fun j => by by_cases h : j = i <;> simp [h, h0]) hs
    have h1 : S - x i = ∑' j, if j = i then 0 else x j := by
      rw [hS, hs.tsum_eq_add_tsum_ite i]; ring
    have hg' : Summable (fun j => if j = i then 0 else x j * (S - x j)) := Summable.of_nonneg_of_le
      (fun j => by by_cases h : j = i <;> simp [h]; exact mul_nonneg (h0 j) (by linarith [hle j]))
      (fun j => by
        by_cases h : j = i
        · simp only [h, ite_true]; exact mul_nonneg (h0 i) (by linarith [hle i])
        · simp [h]) hg
    have h2 : x i * (S - x i) ≤ ∑' j, if j = i then 0 else x j * (S - x j) := by
      rw [h1, ← tsum_mul_left]
      refine (hy.mul_left _).tsum_le_tsum (fun j => ?_) hg'
      by_cases h : j = i
      · simp [h]
      · simp only [h, ite_false]
        have : x i + x j ≤ S := by
          have := hs.sum_le_tsum {i, j} (fun k _ => h0 k)
          rwa [Finset.sum_pair (Ne.symm h)] at this
        nlinarith [h0 j]
    linarith
  -- the next defect as a single sum
  have hn : Summable (fun j => x j ^ 2 * (Q - x j ^ 2)) := by
    refine ((hs2.mul_right Q).sub hs4).congr fun j => by ring
  have hN : Q ^ 2 - ∑' j, x j ^ 4 = ∑' j, x j ^ 2 * (Q - x j ^ 2) := by
    calc Q ^ 2 - ∑' j, x j ^ 4 = (∑' j, x j ^ 2 * Q) - ∑' j, x j ^ 4 := by rw [tsum_mul_right, sq]
      _ = ∑' j, (x j ^ 2 * Q - x j ^ 4) := ((hs2.mul_right Q).tsum_sub hs4).symm
      _ = _ := tsum_congr fun j => by ring
  have hterm : ∀ j, x j ^ 2 * (Q - x j ^ 2) ≤ (S ^ 2 - Q) / 2 * (x j * (S - x j)) := fun j => by
    have a := sq_rest_le h0 hs j
    have b : 0 ≤ x j * (S - x j) := mul_nonneg (h0 j) (by linarith [hle j])
    calc x j ^ 2 * (Q - x j ^ 2) ≤ x j ^ 2 * (S - x j) ^ 2 :=
          mul_le_mul_of_nonneg_left a (sq_nonneg _)
      _ = (x j * (S - x j)) * (x j * (S - x j)) := by ring
      _ ≤ (S ^ 2 - Q) / 2 * (x j * (S - x j)) :=
          mul_le_mul_of_nonneg_right (by linarith [hhalf j]) b
  have : Q ^ 2 - ∑' j, x j ^ 4 ≤ (S ^ 2 - Q) / 2 * (S ^ 2 - Q) := by
    rw [hN]
    calc _ ≤ ∑' j, (S ^ 2 - Q) / 2 * (x j * (S - x j)) := hn.tsum_le_tsum hterm (hg.mul_left _)
      _ = _ := by rw [tsum_mul_left, ← hO]
  nlinarith

/-- The box with side `i` doubled. -/
def double (x : Sides) (i : Fin 4) : Sides := Function.update x i (2 * x i)

lemma double_pos {x : Sides} (hx : ∀ k, 1 ≤ x k) (i : Fin 4) : ∀ k, 1 ≤ double x i k := by
  intro k
  by_cases h : k = i
  · subst h; have := hx k; simp [double]; omega
  · simp [double, h, hx k]

/-- What a transfer matrix says about one side: its loss is not negative, and doubling squares it. -/
lemma two_step {f : Sides → ℝ} (hf : HasTransfer f) {x : Sides} (hx : ∀ k, 1 ≤ x k) (i : Fin 4) :
    f (double x i) ≤ 2 * f x ∧
      2 * (1 - Real.exp (-(2 * f (double x i) - f (double (double x i) i)))) ≤
        (Real.exp (2 * f x - f (double x i)) - 1) ^ 2 := by
  obtain ⟨w, h0, -, hw⟩ := hf x i hx
  set n := x i with hn
  have hn1 : 1 ≤ n := hx i
  let y : ℕ → ℝ := fun j => w j ^ n
  have y0 : ∀ j, 0 ≤ y j := fun j => pow_nonneg (h0 j) _
  have e1 : Real.exp (f x) = ∑' j, y j := by
    rw [← hw n hn1, hn, Function.update_eq_self]
  have e2 : Real.exp (f (double x i)) = ∑' j, y j ^ 2 := by
    have := hw (2 * n) (by omega)
    rw [show double x i = Function.update x i (2 * n) from rfl, this]
    exact tsum_congr fun j => by simp only [y]; rw [← pow_mul, mul_comm]
  have e4 : Real.exp (f (double (double x i) i)) = ∑' j, y j ^ 4 := by
    have := hw (4 * n) (by omega)
    have hd : double (double x i) i = Function.update x i (4 * n) := by
      unfold double
      rw [Function.update_idem, Function.update_self]
      congr 1; omega
    rw [hd, this]
    exact tsum_congr fun j => by simp only [y]; rw [← pow_mul, mul_comm]
  have ys : Summable y := by
    by_contra h
    have := e1; rw [tsum_eq_zero_of_not_summable h] at this
    exact (Real.exp_pos _).ne' this
  have hk := key y0 ys
  have hs := (sq_tsum_le y0 ys).2
  rw [← e1, ← e2] at hk hs
  rw [← e4] at hk
  constructor
  · have : Real.exp (f (double x i)) ≤ Real.exp (2 * f x) := by
      rw [two_mul, Real.exp_add]; nlinarith
    exact Real.exp_le_exp.mp this
  · have hZ := Real.exp_pos (f (double x i))
    have a1 : Real.exp (-(2 * f (double x i) - f (double (double x i) i))) =
        Real.exp (f (double (double x i) i)) / Real.exp (f (double x i)) ^ 2 := by
      rw [eq_div_iff (by positivity), sq, ← Real.exp_add, ← Real.exp_add]; congr 1; ring
    have a2 : Real.exp (2 * f x - f (double x i)) =
        Real.exp (f x) ^ 2 / Real.exp (f (double x i)) := by
      rw [eq_div_iff (by positivity), sq, ← Real.exp_add, ← Real.exp_add]; congr 1; ring
    rw [a1, a2]
    have : (Real.exp (f x) ^ 2 / Real.exp (f (double x i)) - 1) ^ 2 =
        (Real.exp (f x) ^ 2 - Real.exp (f (double x i))) ^ 2 / Real.exp (f (double x i)) ^ 2 := by
      field_simp
    rw [this, le_div_iff₀ (by positivity)]
    calc _ = 2 * (Real.exp (f (double x i)) ^ 2 - Real.exp (f (double (double x i) i))) := by
          field_simp
      _ ≤ _ := hk

/-- The same in plain numbers: a loss `d` of at most 1/8 becomes at most `0.575 d²`. -/
lemma squares {d e : ℝ} (h0 : 0 ≤ d) (h1 : d ≤ 1 / 8)
    (h : 2 * (1 - Real.exp (-e)) ≤ (Real.exp d - 1) ^ 2) : e ≤ 0.575 * d ^ 2 := by
  have b := Real.exp_bound' h0 (by linarith) (n := 3) (by norm_num)
  norm_num [Finset.sum_range_succ, Nat.factorial] at b
  have a0 : 0 ≤ Real.exp d - 1 := by linarith [Real.add_one_le_exp d]
  have a1 : Real.exp d - 1 ≤ 1.066 * d := by nlinarith [sq_nonneg d, mul_nonneg h0 h0]
  set q := (Real.exp d - 1) ^ 2 / 2 with hq
  have q0 : 0 ≤ q := by positivity
  have q1 : q ≤ 0.5682 * d ^ 2 := by
    have := pow_le_pow_left₀ a0 a1 2
    rw [hq]; nlinarith
  have q2 : q ≤ 0.0089 := by nlinarith
  have hE : 1 - q ≤ Real.exp (-e) := by rw [hq]; linarith
  have hI : Real.exp e * Real.exp (-e) = 1 := by rw [← Real.exp_add]; simp
  have h2 : e + 1 ≤ Real.exp e := Real.add_one_le_exp e
  have h3 : Real.exp e * (1 - q) ≤ 1 := by
    calc _ ≤ Real.exp e * Real.exp (-e) := mul_le_mul_of_nonneg_left hE (Real.exp_pos e).le
      _ = 1 := hI
  have h4 : Real.exp e ≤ 1 + 1.01 * q := by
    by_contra hc
    rw [not_le] at hc
    nlinarith
  nlinarith

/-- **One good box makes the next one better.** -/
theorem doubling {f : Sides → ℝ} (hf : HasTransfer f) {t : ℕ} (ht : 1 ≤ t)
    (h : defect f t ≤ 1 / 80) :
    0 ≤ defect f t ∧ defect f (2 * t) ≤ 72 * defect f t ^ 2 := by
  -- boxes as lists of four sides
  have hp : ∀ {a b c d : ℕ}, 1 ≤ a → 1 ≤ b → 1 ≤ c → 1 ≤ d → ∀ k, 1 ≤ (![a, b, c, d] : Sides) k := by
    intro a b c d ha hb hc hd k; fin_cases k <;> simpa
  have d0 : ∀ a b c d : ℕ, double ![a, b, c, d] 0 = ![2 * a, b, c, d] := by
    intro a b c d; ext k; fin_cases k <;> simp [double]
  have d1 : ∀ a b c d : ℕ, double ![a, b, c, d] 1 = ![a, 2 * b, c, d] := by
    intro a b c d; ext k; fin_cases k <;> simp [double]
  have d2 : ∀ a b c d : ℕ, double ![a, b, c, d] 2 = ![a, b, 2 * c, d] := by
    intro a b c d; ext k; fin_cases k <;> simp [double]
  have d3 : ∀ a b c d : ℕ, double ![a, b, c, d] 3 = ![a, b, c, 2 * d] := by
    intro a b c d; ext k; fin_cases k <;> simp [double]
  have hc : ∀ s, cube s = ![s, s, s, s] := by
    intro s; ext k; fin_cases k <;> simp [cube]
  have t2 : 1 ≤ 2 * t := by omega
  have t4 : 1 ≤ 2 * (2 * t) := by omega
  -- one-side losses are never negative
  have l0 : ∀ a b c d : ℕ, 1 ≤ a → 1 ≤ b → 1 ≤ c → 1 ≤ d →
      f ![2 * a, b, c, d] ≤ 2 * f ![a, b, c, d] := fun a b c d ha hb hc hd => by
    have := (two_step hf (hp ha hb hc hd) 0).1; rwa [d0] at this
  have l1 : ∀ a b c d : ℕ, 1 ≤ a → 1 ≤ b → 1 ≤ c → 1 ≤ d →
      f ![a, 2 * b, c, d] ≤ 2 * f ![a, b, c, d] := fun a b c d ha hb hc hd => by
    have := (two_step hf (hp ha hb hc hd) 1).1; rwa [d1] at this
  have l2 : ∀ a b c d : ℕ, 1 ≤ a → 1 ≤ b → 1 ≤ c → 1 ≤ d →
      f ![a, b, 2 * c, d] ≤ 2 * f ![a, b, c, d] := fun a b c d ha hb hc hd => by
    have := (two_step hf (hp ha hb hc hd) 2).1; rwa [d2] at this
  have l3 : ∀ a b c d : ℕ, 1 ≤ a → 1 ≤ b → 1 ≤ c → 1 ≤ d →
      f ![a, b, c, 2 * d] ≤ 2 * f ![a, b, c, d] := fun a b c d ha hb hc hd => by
    have := (two_step hf (hp ha hb hc hd) 3).1; rwa [d3] at this
  -- the four squaring steps
  have s0 := (two_step hf (hp ht t2 t2 t2) 0).2
  have s1 := (two_step hf (hp t4 ht t2 t2) 1).2
  have s2 := (two_step hf (hp t4 t4 ht t2) 2).2
  have s3 := (two_step hf (hp t4 t4 t4 ht) 3).2
  rw [d0, d0] at s0
  rw [d1, d1] at s1
  rw [d2, d2] at s2
  rw [d3, d3] at s3
  -- losses compared with the small cube
  have y0 : f ![t, 2 * t, 2 * t, 2 * t] ≤ 8 * f ![t, t, t, t] := by
    linarith [l1 t t t t ht ht ht ht, l2 t (2 * t) t t ht t2 ht ht,
      l3 t (2 * t) (2 * t) t ht t2 t2 ht]
  have y1 : f ![2 * (2 * t), t, 2 * t, 2 * t] ≤ 16 * f ![t, t, t, t] := by
    linarith [l0 t t t t ht ht ht ht, l0 (2 * t) t t t t2 ht ht ht,
      l2 (2 * (2 * t)) t t t t4 ht ht ht, l3 (2 * (2 * t)) t (2 * t) t t4 ht t2 ht]
  have y2 : f ![2 * (2 * t), 2 * (2 * t), t, 2 * t] ≤ 32 * f ![t, t, t, t] := by
    linarith [l0 t t t t ht ht ht ht, l0 (2 * t) t t t t2 ht ht ht,
      l1 (2 * (2 * t)) t t t t4 ht ht ht, l1 (2 * (2 * t)) (2 * t) t t t4 t2 ht ht,
      l3 (2 * (2 * t)) (2 * (2 * t)) t t t4 t4 ht ht]
  have y3 : f ![2 * (2 * t), 2 * (2 * t), 2 * (2 * t), t] ≤ 64 * f ![t, t, t, t] := by
    linarith [l0 t t t t ht ht ht ht, l0 (2 * t) t t t t2 ht ht ht,
      l1 (2 * (2 * t)) t t t t4 ht ht ht, l1 (2 * (2 * t)) (2 * t) t t t4 t2 ht ht,
      l2 (2 * (2 * t)) (2 * (2 * t)) t t t4 t4 ht ht,
      l2 (2 * (2 * t)) (2 * (2 * t)) (2 * t) t t4 t4 t2 ht]
  have z0 := l0 t (2 * t) (2 * t) (2 * t) ht t2 t2 t2
  have z1 := l1 (2 * (2 * t)) t (2 * t) (2 * t) t4 ht t2 t2
  have z2 := l2 (2 * (2 * t)) (2 * (2 * t)) t (2 * t) t4 t4 ht t2
  have z3 := l3 (2 * (2 * t)) (2 * (2 * t)) (2 * (2 * t)) t t4 t4 t4 ht
  have w0 := l0 (2 * t) (2 * t) (2 * t) (2 * t) t2 t2 t2 t2
  have w1 := l1 (2 * (2 * t)) (2 * t) (2 * t) (2 * t) t4 t2 t2 t2
  have w2 := l2 (2 * (2 * t)) (2 * (2 * t)) (2 * t) (2 * t) t4 t4 t2 t2
  have w3 := l3 (2 * (2 * t)) (2 * (2 * t)) (2 * (2 * t)) (2 * t) t4 t4 t4 t2
  simp only [defect, hc] at h ⊢
  generalize f ![t, t, t, t] = c at *
  generalize f ![t, 2 * t, 2 * t, 2 * t] = a0 at *
  generalize f ![2 * (2 * t), t, 2 * t, 2 * t] = a1 at *
  generalize f ![2 * (2 * t), 2 * (2 * t), t, 2 * t] = a2 at *
  generalize f ![2 * (2 * t), 2 * (2 * t), 2 * (2 * t), t] = a3 at *
  generalize f ![2 * t, 2 * t, 2 * t, 2 * t] = r0 at *
  generalize f ![2 * (2 * t), 2 * t, 2 * t, 2 * t] = r1 at *
  generalize f ![2 * (2 * t), 2 * (2 * t), 2 * t, 2 * t] = r2 at *
  generalize f ![2 * (2 * t), 2 * (2 * t), 2 * (2 * t), 2 * t] = r3 at *
  generalize f ![2 * (2 * t), 2 * (2 * t), 2 * (2 * t), 2 * (2 * t)] = r4 at *
  have hδ : 0 ≤ 16 * c - r0 := by linarith
  refine ⟨hδ, ?_⟩
  set δ := 16 * c - r0 with hδe
  have u0 : 2 * a0 - r0 ≤ δ := by linarith
  have e0 := squares (by linarith) (by linarith) s0
  have e0' : 2 * r0 - r1 ≤ 0.575 * δ ^ 2 := by
    have := pow_le_pow_left₀ (by linarith : (0 : ℝ) ≤ 2 * a0 - r0) u0 2
    linarith
  have u1 : 2 * a1 - r1 ≤ 2.0072 * δ := by nlinarith
  have e1 := squares (by linarith) (by linarith) s1
  have e1' : 2 * r1 - r2 ≤ 2.3167 * δ ^ 2 := by
    have := pow_le_pow_left₀ (by linarith : (0 : ℝ) ≤ 2 * a1 - r1) u1 2
    nlinarith
  have u2 : 2 * a2 - r2 ≤ 4.0434 * δ := by nlinarith
  have e2 := squares (by linarith) (by linarith) s2
  have e2' : 2 * r2 - r3 ≤ 9.4009 * δ ^ 2 := by
    have := pow_le_pow_left₀ (by linarith : (0 : ℝ) ≤ 2 * a2 - r2) u2 2
    nlinarith
  have u3 : 2 * a3 - r3 ≤ 8.2043 * δ := by nlinarith
  have e3 := squares (by linarith) (by linarith) s3
  have e3' : 2 * r3 - r4 ≤ 38.704 * δ ^ 2 := by
    have := pow_le_pow_left₀ (by linarith : (0 : ℝ) ≤ 2 * a3 - r3) u3 2
    nlinarith
  nlinarith [sq_nonneg δ]

/-- **Every doubling after that is better still.** -/
theorem bigger_boxes {f : Sides → ℝ} (hf : HasTransfer f) {t : ℕ} (ht : 1 ≤ t)
    (h : defect f t ≤ 1 / 80) (k : ℕ) :
    0 ≤ defect f (2 ^ k * t) ∧
      72 * defect f (2 ^ k * t) ≤ (72 * defect f t) ^ (2 ^ k) := by
  have q0 : 0 ≤ 72 * defect f t := by linarith [(doubling hf ht h).1]
  have q1 : 72 * defect f t ≤ 0.9 := by linarith
  have small : ∀ m : ℕ, (72 * defect f t) ^ (2 ^ m) ≤ 0.9 := fun m =>
    (pow_le_of_le_one q0 (by linarith) (by positivity)).trans q1
  induction k with
  | zero => simpa using (doubling hf ht h).1
  | succ k ih =>
    obtain ⟨i0, i1⟩ := ih
    have hk : defect f (2 ^ k * t) ≤ 1 / 80 := by linarith [small k]
    have ht' : 1 ≤ 2 ^ k * t := Nat.one_le_iff_ne_zero.mpr (by positivity)
    have hd := (doubling hf ht' hk).2
    have he : 2 * (2 ^ k * t) = 2 ^ (k + 1) * t := by ring
    rw [he] at hd
    have up : 72 * defect f (2 ^ (k + 1) * t) ≤ (72 * defect f t) ^ (2 ^ (k + 1)) := by
      calc _ ≤ (72 * defect f (2 ^ k * t)) ^ 2 := by nlinarith
        _ ≤ ((72 * defect f t) ^ (2 ^ k)) ^ 2 := pow_le_pow_left₀ (by linarith) i1 2
        _ = _ := by rw [← pow_mul, pow_succ]
    refine ⟨(doubling hf (Nat.one_le_iff_ne_zero.mpr (by positivity)) ?_).1, up⟩
    linarith [small (k + 1)]

end OneBox
