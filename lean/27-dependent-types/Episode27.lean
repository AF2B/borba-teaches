/-! Episode 27: types that depend on values. -/

/-- The proof is an argument, so an empty list does not even compile. -/
def firstOf (values : List Nat) (notEmpty : values ≠ []) : Nat :=
  match values, notEmpty with
  | value :: _, _ => value

/-- Numbers that come with a proof about them. -/
def EvenNumber : Type := { n : Nat // n % 2 = 0 }

def eight : EvenNumber := ⟨8, by decide⟩

/-- The sum of two even numbers is even, and the type says it. -/
def EvenNumber.add (a b : EvenNumber) : EvenNumber :=
  ⟨a.val + b.val, by have := a.property; have := b.property; omega⟩

/-- A list whose type knows the length. -/
inductive Vect (α : Type) : Nat → Type where
  | nil : Vect α 0
  | cons {n : Nat} (first : α) (rest : Vect α n) : Vect α (n + 1)

/-- There is no case for the empty list: the type excludes it. -/
def Vect.head {α : Type} {n : Nat} : Vect α (n + 1) → α
  | .cons first _ => first

/-- Two lists of the same length. Nothing is left over. -/
def Vect.zip {α β : Type} {n : Nat} : Vect α n → Vect β n → Vect (α × β) n
  | .nil, .nil => .nil
  | .cons a as, .cons b bs => .cons (a, b) (as.zip bs)

def Vect.toList {α : Type} {n : Nat} : Vect α n → List α
  | .nil => []
  | .cons first rest => first :: rest.toList

def names : Vect String 2 := .cons "ana" (.cons "bia" .nil)

def prices : Vect Nat 2 := .cons 500 (.cons 300 .nil)

#eval firstOf [7, 8] (by decide)
#eval (eight.add eight).val
#eval names.head
#eval (names.zip prices).toList
