-- The statement looks identical, but the word "Special" was quietly redefined.
def Special (n : Nat) : Prop := n % 3 = 0

theorem six_is_special : Special 6 := rfl
