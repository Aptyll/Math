-- Inventing a new rule of math, then using it. Lean gives no warning at all.
axiom wishful_thinking : ∀ n : Nat, n = 0

theorem every_number_is_zero (n : Nat) : n = 0 := wishful_thinking n
