/-! Episode 13: polymorphism and implicit arguments. -/

/-- Works for any two types. The braces mean that Lean finds them. -/
def swap {α β : Type} (pair : α × β) : β × α :=
  (pair.2, pair.1)

/-- The type is an ordinary argument here, and the caller writes it. -/
def identity (α : Type) (value : α) : α := value

/-- A box for any type of content. -/
structure Box (α : Type) where
  label : String
  content : α
  deriving Repr

def Box.map {α β : Type} (f : α → β) (box : Box α) : Box β :=
  { label := box.label, content := f box.content }

/-- The same value, many times. -/
def copies {α : Type} (value : α) : Nat → List α
  | 0 => []
  | n + 1 => value :: copies value n

def priceBox : Box Nat := { label := "price", content := 1250 }

#eval swap (1, "one")
#eval identity Nat 5
#eval priceBox.map toString
#eval copies 'a' 3
