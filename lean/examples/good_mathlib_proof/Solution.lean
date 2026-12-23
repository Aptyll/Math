import Mathlib

-- The square root of 2 is not a fraction, because 2 is a prime number.
theorem root_two_is_irrational : Irrational (√2) := by
  simpa using Nat.prime_two.irrational_sqrt
