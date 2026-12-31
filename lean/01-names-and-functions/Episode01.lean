/-! Episode 01: names and functions. -/

/-- A name for a value. -/
def price : Nat := 10

/-- A name built from another one. -/
def total : Nat :=
  let shipping := 2
  price + shipping

/-- A function: name, parameter with its type, type of the answer, body. -/
def double (n : Nat) : Nat := n * 2

/-- Two parameters of the same type share the parentheses. -/
def add (a b : Nat) : Nat := a + b

/-- The function `add` with only the first value filled in. -/
def addThree : Nat → Nat := add 3

/-- Two functions joined: `addThree` runs first. -/
def addThenDouble : Nat → Nat := double ∘ addThree

#eval total
#eval double 5
#eval add 3 4
#eval addThenDouble 4
