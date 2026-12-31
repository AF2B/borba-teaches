/-! Episode 09: functions that receive and return functions. -/

/-- Applies a function two times. -/
def twice (f : Nat → Nat) (n : Nat) : Nat := f (f n)

/-- Receives the rule and gives back a function. -/
def discount (percent : Nat) : Nat → Nat :=
  fun price => price - price * percent / 100

/-- What `List.map` does, written by hand. -/
def mapList (f : Nat → Nat) : List Nat → List Nat
  | [] => []
  | first :: rest => f first :: mapList f rest

/-- The steps read from top to bottom. -/
def report (prices : List Nat) : Nat :=
  prices
    |>.filter (· ≥ 500)
    |>.map (discount 10)
    |>.foldl (· + ·) 0

#eval twice (· * 3) 2
#eval discount 10 1250
#eval mapList (· + 1) [3, 7]
#eval report [1250, 300, 990]
