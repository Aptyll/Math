-- A true statement with a real proof, by counting up on `b`.
theorem add_flip (a b : Nat) : a + b = b + a := by
  induction b with
  | zero => simp
  | succ n ih => rw [Nat.add_succ, ih, Nat.succ_add]
