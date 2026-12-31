/-! Episode 25: induction on lists. -/

def total : List Nat → Nat
  | [] => 0
  | first :: rest => first + total rest

/-- The fast version, with an accumulator. -/
def totalFrom (sum : Nat) : List Nat → Nat
  | [] => sum
  | first :: rest => totalFrom (sum + first) rest

/-- The parts add up to the whole. -/
theorem total_append (xs ys : List Nat) :
    total (xs ++ ys) = total xs + total ys := by
  induction xs with
  | nil => simp [total]
  | cons first rest ih => simp [total, ih, Nat.add_assoc]

/-- What the accumulator does, for any starting value. -/
theorem totalFrom_eq (sum : Nat) (values : List Nat) :
    totalFrom sum values = sum + total values := by
  induction values generalizing sum with
  | nil => simp [totalFrom, total]
  | cons first rest ih => simp [totalFrom, total, ih, Nat.add_assoc]

/-- The fast version gives the same answer as the simple one. -/
theorem fast_is_right (values : List Nat) : totalFrom 0 values = total values := by
  simp [totalFrom_eq]

#eval totalFrom 0 [5, 3, 2]
#check fast_is_right
