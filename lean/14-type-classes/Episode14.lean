/-! Episode 14: type classes. -/

/-- What a type must offer to be described. -/
class Describe (α : Type) where
  describe : α → String
  /-- Ready for every type, and each one may replace it. -/
  shout (value : α) : String := describe value ++ "!"

instance : Describe Bool where
  describe value := if value then "yes" else "no"

instance : Describe Nat where
  describe value := s!"number {value}"

/-- A list can be described when its items can. -/
instance {α : Type} [Describe α] : Describe (List α) where
  describe values := ", ".intercalate (values.map Describe.describe)

/-- Any type, as long as it has an instance. -/
def label {α : Type} [Describe α] (value : α) : String :=
  "[" ++ Describe.describe value ++ "]"

/-- An amount in cents. -/
structure Cents where
  amount : Nat
  deriving Repr, BEq

/-- Gives a meaning to `+`. -/
instance : Add Cents where
  add one other := { amount := one.amount + other.amount }

/-- Lets a literal such as `50` be an amount. -/
instance {n : Nat} : OfNat Cents n where
  ofNat := { amount := n }

/-- The largest of two values, for any type with an order that can be decided. -/
def largest {α : Type} [LT α] [DecidableLT α] (one other : α) : α :=
  if one < other then other else one

#eval label true
#eval label [1, 2]
#eval Describe.shout false
#eval ({ amount := 1250 } + 50 : Cents)
#eval largest 'a' 'z'
