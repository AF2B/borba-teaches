/-! Episode 08: recursion, and why it must end. -/

/-- The recursive call receives the rest of the list, which is smaller. -/
def total : List Nat → Nat
  | [] => 0
  | first :: rest => first + total rest

/-- Counts down. The call receives `n`, smaller than `n + 1`. -/
def countdown : Nat → List Nat
  | 0 => [0]
  | n + 1 => (n + 1) :: countdown n

/-- The remainder gets smaller, but Lean needs a hint to see it. -/
def gcd (a b : Nat) : Nat :=
  if h : b = 0 then a
  else
    have : a % b < b := Nat.mod_lt a (Nat.pos_of_ne_zero h)
    gcd b (a % b)
termination_by b

/-- An accumulator: the call is the last thing done, so the stack stays flat. -/
def fastTotal (values : List Nat) : Nat :=
  go 0 values
where
  go (partialSum : Nat) : List Nat → Nat
    | [] => partialSum
    | first :: rest => go (partialSum + first) rest

/-- No one knows if this always ends, so it is marked `partial`. -/
partial def collatz (n : Nat) (steps : Nat := 0) : Nat :=
  if n ≤ 1 then steps
  else if n % 2 = 0 then collatz (n / 2) (steps + 1)
  else collatz (3 * n + 1) (steps + 1)

#eval total [5, 3, 2]
#eval countdown 3
#eval gcd 48 36
#eval fastTotal (List.range 1001)
#eval collatz 27
