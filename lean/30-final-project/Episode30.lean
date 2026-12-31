/-! Episode 30: a sorting program, proved from end to end. -/

/-- Puts a value in its place, in a list that is already in order. -/
def place (value : Nat) : List Nat → List Nat
  | [] => [value]
  | first :: rest =>
    if value ≤ first then value :: first :: rest
    else first :: place value rest

def sort : List Nat → List Nat
  | [] => []
  | first :: rest => place first (sort rest)

/-- Each value is at most every value after it. -/
def Sorted (values : List Nat) : Prop := values.Pairwise (· ≤ ·)

/-- Inserting does not lose, repeat or invent a value. -/
theorem place_perm (value : Nat) (values : List Nat) :
    (place value values).Perm (value :: values) := by
  induction values with
  | nil => exact List.Perm.refl _
  | cons first rest ih =>
    unfold place
    split
    · exact List.Perm.refl _
    · exact (ih.cons first).trans (List.Perm.swap value first rest)

/-- Sorting keeps the same values. -/
theorem sort_perm (values : List Nat) : (sort values).Perm values := by
  induction values with
  | nil => exact List.Perm.refl _
  | cons first rest ih => exact (place_perm first (sort rest)).trans (ih.cons first)

/-- Inserting keeps the order. -/
theorem place_sorted (value : Nat) (values : List Nat) (h : Sorted values) :
    Sorted (place value values) := by
  induction values with
  | nil => simp [place, Sorted]
  | cons first rest ih =>
    obtain ⟨smallest, restSorted⟩ := List.pairwise_cons.mp h
    unfold place
    split
    · refine List.pairwise_cons.mpr ⟨?_, h⟩
      intro other member
      cases List.mem_cons.mp member with
      | inl same => omega
      | inr later => have := smallest other later; omega
    · refine List.pairwise_cons.mpr ⟨?_, ih restSorted⟩
      intro other member
      cases List.mem_cons.mp ((place_perm value rest).mem_iff.mp member) with
      | inl same => omega
      | inr later => exact smallest other later

/-- The answer is always in order. -/
theorem sort_sorted (values : List Nat) : Sorted (sort values) := by
  induction values with
  | nil => exact List.Pairwise.nil
  | cons first rest ih => exact place_sorted first (sort rest) ih

/-- The whole specification, for every list. -/
theorem sort_correct (values : List Nat) :
    Sorted (sort values) ∧ (sort values).Perm values :=
  ⟨sort_sorted values, sort_perm values⟩

/-- The border: reads the numbers and leaves out the lines that are not numbers. -/
def main : IO Unit := do
  let lines ← IO.FS.lines "prices.txt"
  let prices := lines.toList.filterMap String.toNat?
  IO.println s!"{prices.length} of {lines.size} lines are numbers"
  IO.println s!"{sort prices}"

#eval main

/-- info: 'sort_correct' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms sort_correct
