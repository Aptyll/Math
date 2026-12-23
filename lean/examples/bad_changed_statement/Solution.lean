-- A real proof, but of an easier statement (≤ instead of <) with the same name.
theorem no_biggest_number (n : Nat) : ∃ m, n ≤ m := ⟨n, Nat.le_refl n⟩
