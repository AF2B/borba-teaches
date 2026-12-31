/-! Episode 18: the first proofs. -/

def double (n : Nat) : Nat := n + n

/-- Both sides calculate to the same value. -/
theorem double_three : double 3 = 6 := rfl

/-- The same proof, written with tactics. -/
theorem double_three' : double 3 = 6 := by
  rfl

/-- True for every `n`, by the definition of `+`. -/
theorem add_zero_right (n : Nat) : n + 0 = n := by
  rfl

/-- Lean tests all the ten cases. -/
theorem small_doubles : ∀ n : Fin 10, double n.val < 20 := by
  decide

/-- Uses a theorem from the library. -/
theorem double_comm (a b : Nat) : double (a + b) = double (b + a) := by
  unfold double
  rw [Nat.add_comm a b]

#check double_three
#check add_zero_right
