/-! Episode 23: "there is". -/

/-- An even number is the double of some number. -/
def Even (n : Nat) : Prop := ∃ half, n = 2 * half

/-- To prove it, show the number. -/
theorem even_ten : Even 10 := ⟨5, rfl⟩

/-- To use it, open and take the number inside. -/
theorem even_add {a b : Nat} (ha : Even a) (hb : Even b) : Even (a + b) := by
  obtain ⟨x, hx⟩ := ha
  obtain ⟨y, hy⟩ := hb
  exact ⟨x + y, by rw [hx, hy, Nat.mul_add]⟩

/-- For every number there is a larger one. -/
theorem no_largest : ∀ n : Nat, ∃ m, m > n := by
  intro n
  exact ⟨n + 1, Nat.lt_succ_self n⟩

/-- One counterexample is enough to refute "for all". -/
theorem not_all_small : ¬ ∀ n : Nat, n < 100 := by
  intro all
  exact absurd (all 100) (by decide)

#check @even_add
#check no_largest
