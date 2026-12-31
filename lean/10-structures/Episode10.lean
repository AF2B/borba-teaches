/-! Episode 10: structures. -/

/-- Three values with names. The last one has a default. -/
structure Product where
  name : String
  price : Nat
  inStock : Bool := true
  deriving Repr, BEq

def coffee : Product := { name := "coffee", price := 1250 }

/-- A copy with another price. -/
def Product.withPrice (product : Product) (price : Nat) : Product :=
  { product with price := price }

/-- A field may be a proof. A value above 100 cannot be built. -/
structure Percent where
  value : Nat
  valid : value ≤ 100
  deriving Repr

def half : Percent := { value := 50, valid := by decide }

/-- Checks a number from outside, and keeps the proof. -/
def Percent.of? (value : Nat) : Option Percent :=
  if h : value ≤ 100 then some { value := value, valid := h } else none

/-- Everything a product has, and a message. -/
structure Gift extends Product where
  message : String
  deriving Repr

#eval coffee
#eval (coffee.withPrice 990).price
#eval (Percent.of? 150).isNone
#eval half.value
