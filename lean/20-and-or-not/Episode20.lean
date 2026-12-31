/-! Episode 20: and, or, not. -/

/-- To prove "and", prove both. -/
theorem swap_and {p q : Prop} (both : p ∧ q) : q ∧ p := by
  constructor
  · exact both.2
  · exact both.1

/-- To use "or", answer for each case. -/
theorem swap_or {p q : Prop} (either : p ∨ q) : q ∨ p := by
  cases either with
  | inl hp => exact Or.inr hp
  | inr hq => exact Or.inl hq

/-- "Not p" is a function from `p` to `False`. -/
theorem contrapositive {p q : Prop} (rule : p → q) (notQ : ¬q) : ¬p := by
  intro hp
  exact notQ (rule hp)

/-- Nothing holds together with its opposite. -/
theorem no_contradiction {p : Prop} : ¬(p ∧ ¬p) := by
  intro both
  exact both.2 both.1

/-- "If and only if" is a pair of implications. -/
theorem and_comm_iff {p q : Prop} : p ∧ q ↔ q ∧ p :=
  ⟨swap_and, swap_and⟩

/-- Needs the classical rule: every statement holds or does not. -/
theorem double_negation {p : Prop} (h : ¬¬p) : p := by
  by_cases hp : p
  · exact hp
  · exact absurd hp h

#print axioms swap_or
#print axioms double_negation
