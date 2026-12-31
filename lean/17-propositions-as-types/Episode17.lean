/-! Episode 17: propositions are types, and proofs are values. -/

/-- A statement. Nobody said that it holds. -/
def statement : Prop := 2 + 2 = 4

/-- A proof: a value whose type is the statement. -/
theorem two_plus_two : 2 + 2 = 4 := rfl

/-- To use an implication is to call a function. -/
theorem use_rule {p q : Prop} (rule : p → q) (fact : p) : q :=
  rule fact

/-- A function on pairs of data. -/
def swapPair {α β : Type} (pair : α × β) : β × α :=
  ⟨pair.2, pair.1⟩

/-- The same function, on pairs of proofs. -/
theorem swap_and {p q : Prop} (both : p ∧ q) : q ∧ p :=
  ⟨both.2, both.1⟩

#check statement
#check two_plus_two
#check @swap_and
