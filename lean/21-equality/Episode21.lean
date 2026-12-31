/-! Episode 21: equality. -/

/-- Equal things can replace each other. -/
theorem same_total {a b : Nat} (h : a = b) : a * 10 = b * 10 := by
  rw [h]

/-- Three rewrites, each with a theorem from the library. -/
theorem swap_last (a b c : Nat) : a + b + c = a + c + b := by
  rw [Nat.add_assoc, Nat.add_comm b c, ← Nat.add_assoc]

/-- The steps in sight, as on paper. -/
theorem double_sum (a b : Nat) : 2 * (a + b) = (a + a) + (b + b) :=
  calc 2 * (a + b)
    _ = 2 * a + 2 * b := Nat.mul_add 2 a b
    _ = (a + a) + 2 * b := by rw [Nat.two_mul a]
    _ = (a + a) + (b + b) := by rw [Nat.two_mul b]

/-- Two functions are equal when they agree on every value. -/
theorem same_function : (fun n : Nat => 0 + n) = (fun n => n) := by
  funext n
  exact Nat.zero_add n

#check @same_total
#check Nat.add_comm
