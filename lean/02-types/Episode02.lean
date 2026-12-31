/-! Episode 02: types. -/

/-- A natural number: never negative, without a limit. -/
def stars : Nat := 2 ^ 100

/-- A whole number with a sign. -/
def balance : Int := -5

/-- True or false, as a value that a program calculates. -/
def isPaid : Bool := true

/-- One character. -/
def grade : Char := 'A'

/-- A text. -/
def city : String := "Recife"

/-- A number with a fraction, kept as an approximation. -/
def weight : Float := 1.5

/-- Takes a number and answers a question about it. -/
def isLarge (n : Nat) : Bool := n > 100

#eval stars
#eval balance
#eval isLarge 250
#eval city
