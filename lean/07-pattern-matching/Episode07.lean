/-! Episode 07: pattern matching. -/

/-- One line for each shape of a list. -/
def summary : List String → String
  | [] => "nothing"
  | [only] => only
  | [one, other] => s!"{one} and {other}"
  | first :: rest => s!"{first} and {rest.length} more"

/-- Zero, or the next of some number. -/
def previous : Nat → Nat
  | 0 => 0
  | n + 1 => n

/-- Two values at the same time. -/
def sameSign (a b : Int) : Bool :=
  match a, b with
  | .ofNat _, .ofNat _ => true
  | .negSucc _, .negSucc _ => true
  | _, _ => false

/-- Takes a pair apart with `let`. -/
def lineTotal (line : Nat × Nat) : Nat :=
  let (price, quantity) := line
  price * quantity

#eval [[], ["ana"], ["ana", "bia", "caio"]].map summary
#eval previous 5
#eval sameSign (-2) (-7)
#eval lineTotal (300, 4)
