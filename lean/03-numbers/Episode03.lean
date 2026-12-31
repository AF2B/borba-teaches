/-! Episode 03: numbers. -/

def boxSize : Nat := 6

/-- Full boxes, and what is left over. -/
def pack (items : Nat) : Nat × Nat :=
  (items / boxSize, items % boxSize)

/-- Subtraction that says when it does not fit. -/
def subtract? (a b : Nat) : Option Nat :=
  if b ≤ a then some (a - b) else none

/-- The difference as a whole number with a sign. -/
def difference (a b : Nat) : Int := (a : Int) - (b : Int)

#eval pack 20
#eval subtract? 3 5
#eval difference 3 5
