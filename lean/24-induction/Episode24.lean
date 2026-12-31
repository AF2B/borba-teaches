/-! Episode 24: induction. -/

/-- The sum `n + ... + 2 + 1`. -/
def sumTo : Nat → Nat
  | 0 => 0
  | n + 1 => (n + 1) + sumTo n

/-- Calculation alone does not prove this one. -/
theorem zero_add_left (n : Nat) : 0 + n = n := by
  induction n with
  | zero => rfl
  | succ n ih => rw [← Nat.add_assoc, ih]

/-- The formula of the sum, without a division. -/
theorem two_mul_sumTo (n : Nat) : 2 * sumTo n = n * (n + 1) := by
  induction n with
  | zero => rfl
  | succ n ih =>
    calc 2 * sumTo (n + 1)
      _ = 2 * (n + 1) + 2 * sumTo n := by rw [sumTo, Nat.mul_add]
      _ = 2 * (n + 1) + n * (n + 1) := by rw [ih]
      _ = (2 + n) * (n + 1) := by rw [Nat.add_mul]
      _ = (n + 1) * (n + 2) := by rw [Nat.add_comm 2 n, Nat.mul_comm]

/-- Induction is recursion: the proof for `n + 1` calls the proof for `n`. -/
theorem zero_add_left' : (n : Nat) → 0 + n = n
  | 0 => rfl
  | n + 1 => congrArg Nat.succ (zero_add_left' n)

#eval sumTo 100
#check two_mul_sumTo
