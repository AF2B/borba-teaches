/-! Episode 29: what a proof guarantees, and what it does not. -/

def Sorted (values : List Nat) : Prop := values.Pairwise (· ≤ ·)

/-- A useless function. -/
def badSort (_values : List Nat) : List Nat := []

/-- The proof is right. The statement is too weak. -/
theorem badSort_sorted (values : List Nat) : Sorted (badSort values) := by
  simp [Sorted, badSort]

/-- What was missing: the same elements, in any order. -/
def SortsWell (sort : List Nat → List Nat) : Prop :=
  ∀ values, Sorted (sort values) ∧ (sort values).Perm values

/-- With the complete statement, the useless function fails. -/
theorem badSort_is_bad : ¬SortsWell badSort := by
  intro h
  have same := (h [1]).2
  simp [badSort] at same

#eval badSort [3, 1, 2]
#print axioms badSort_is_bad
