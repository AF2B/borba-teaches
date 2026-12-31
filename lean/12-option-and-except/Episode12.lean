/-! Episode 12: values that may be missing, and work that may fail. -/

inductive Problem where
  | missingName
  | notANumber (text : String)
  | outOfRange (value : Nat)
  deriving Repr

/-- The product may not exist. -/
def findPrice (name : String) : Option Nat :=
  [("coffee", 1250), ("tea", 300)].lookup name

/-- Stops with `none` when there is no price. -/
def totalOf (name : String) (quantity : Nat) : Option Nat := do
  let price ← findPrice name
  return price * quantity

def maximumQuantity : Nat := 999

/-- Every failure says its reason. -/
def parseQuantity (text : String) : Except Problem Nat := do
  let some value := text.toNat? | throw (.notANumber text)
  if value = 0 ∨ value > maximumQuantity then
    throw (.outOfRange value)
  return value

/-- The first failure ends the work. -/
def parseLine (name text : String) : Except Problem (String × Nat) := do
  if name.isEmpty then
    throw .missingName
  let quantity ← parseQuantity text
  return (name, quantity)

#eval totalOf "coffee" 2
#eval totalOf "cake" 2
#eval parseLine "tea" "2"
#eval parseLine "tea" "two"
