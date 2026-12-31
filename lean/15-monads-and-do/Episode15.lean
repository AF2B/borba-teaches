/-! Episode 15: functors, monads and the `do` notation. -/

/-- Takes money out, if there is enough. -/
def withdraw (balance amount : Nat) : Option Nat :=
  if amount ≤ balance then some (balance - amount) else none

/-- Each step uses the result of the one before. -/
def twoWithdrawals (balance : Nat) : Option Nat := do
  let afterRent ← withdraw balance 700
  withdraw afterRent 200

/-- The same function, without the `do` notation. -/
def twoWithdrawals' (balance : Nat) : Option Nat :=
  withdraw balance 700 >>= fun afterRent => withdraw afterRent 200

/-- Looks like a loop that changes a variable, but it is a pure function. -/
def sumPositive (values : List Int) : Int := Id.run do
  let mut total := 0
  for value in values do
    if value > 0 then
      total := total + value
  return total

/-- Leaves the loop at the first value that fits. -/
def firstAbove (limit : Nat) (values : List Nat) : Option Nat := do
  for value in values do
    if value > limit then
      return value
  none

/-- Gives the current number and moves to the next. -/
def ticket : StateM Nat Nat :=
  modifyGet fun count => (count, count + 1)

/-- Numbers each name, with no counter in sight. -/
def numbered (names : List String) : StateM Nat (List String) :=
  names.mapM fun name => do
    let number ← ticket
    return s!"{number}. {name}"

#eval [1000, 800].map twoWithdrawals
#eval sumPositive [3, -1, 4]
#eval firstAbove 10 [4, 12, 30]
#eval (numbered ["ana", "bia"]).run 1
