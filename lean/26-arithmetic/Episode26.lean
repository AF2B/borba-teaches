/-! Episode 26: automatic arithmetic. -/

/-- Splits an amount in three. The last part takes what is left. -/
def splitInThree (amount : Nat) : Nat × Nat × Nat :=
  let part := amount / 3
  (part, part, amount - 2 * part)

/-- No cent appears or disappears. -/
theorem split_conserves (amount : Nat) :
    let (a, b, c) := splitInThree amount
    a + b + c = amount := by
  simp only [splitInThree]
  omega

/-- The last part is at most two cents larger. -/
theorem split_is_fair (amount : Nat) :
    let (a, _, c) := splitInThree amount
    a ≤ c ∧ c ≤ a + 2 := by
  simp only [splitInThree]
  omega

#eval splitInThree 100
#check split_conserves
