/-! Episode 19: "if... then" and "for all". -/

/-- Two rules in sequence make one. -/
theorem chain {p q r : Prop} (first : p → q) (second : q → r) : p → r := by
  intro hp
  apply second
  apply first
  exact hp

/-- The same proof, as the function that it is. -/
theorem chain' {p q r : Prop} (first : p → q) (second : q → r) : p → r :=
  fun hp => second (first hp)

/-- A statement about every number. -/
theorem next_positive : ∀ n : Nat, 0 < n + 1 := by
  intro n
  exact Nat.succ_pos n

/-- A general rule used in one case. -/
theorem use_limit (f : Nat → Nat) (limit : ∀ n, f n ≤ 100) : f 7 ≤ 100 :=
  limit 7

/-- A middle step, with a name. -/
theorem still_small (a b : Nat) (ha : a ≤ 5) (hb : b ≤ a) : b ≤ 10 := by
  have small : b ≤ 5 := Nat.le_trans hb ha
  exact Nat.le_trans small (by decide)

#check @chain
#check next_positive 41
