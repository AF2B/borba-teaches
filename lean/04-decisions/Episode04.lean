/-! Episode 04: decisions. -/

/-- The shipping price in cents. -/
def shipping (total : Nat) : Nat :=
  if total ≥ 10000 then 0 else 1500

/-- Several answers, tested from top to bottom. -/
def discountPercent (total : Nat) : Nat :=
  if total ≥ 50000 then 15
  else if total ≥ 20000 then 10
  else if total ≥ 10000 then 5
  else 0

/-- One value compared with several shapes. -/
def dayName (day : Nat) : String :=
  match day with
  | 6 => "saturday"
  | 7 => "sunday"
  | _ => "weekday"

/-- The proof `h` says that the division is safe. -/
def share (total people : Nat) : Option Nat :=
  if _h : people > 0 then some (total / people) else none

#eval shipping 12000
#eval [60000, 25000, 100].map discountPercent
#eval dayName 7
#eval share 100 0
