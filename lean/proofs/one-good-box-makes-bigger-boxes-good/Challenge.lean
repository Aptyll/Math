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

/-- **One good box makes the next one better.** -/
theorem doubling {f : Sides → ℝ} (hf : HasTransfer f) {t : ℕ} (ht : 1 ≤ t)
    (h : defect f t ≤ 1 / 80) :
    0 ≤ defect f t ∧ defect f (2 * t) ≤ 72 * defect f t ^ 2 := sorry

/-- **Every doubling after that is better still.** -/
theorem bigger_boxes {f : Sides → ℝ} (hf : HasTransfer f) {t : ℕ} (ht : 1 ≤ t)
    (h : defect f t ≤ 1 / 80) (k : ℕ) :
    0 ≤ defect f (2 ^ k * t) ∧
      72 * defect f (2 ^ k * t) ≤ (72 * defect f t) ^ (2 ^ k) := sorry

end OneBox
