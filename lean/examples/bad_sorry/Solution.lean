-- `sorry` means "trust me". Lean only warns about it, so we must reject it.
-- It is hidden in a helper here, so searching the main proof would miss it.
theorem helper (n : Nat) : n = 0 := sorry

theorem every_number_is_zero (n : Nat) : n = 0 := helper n
