/-! Episode 06: text. -/

/-- Puts values inside a text with `s!`. -/
def greeting (name : String) (orders : Nat) : String :=
  s!"hello, {name}: {orders} orders"

/-- Works on the characters one by one. -/
def shout (text : String) : String :=
  text.map Char.toUpper ++ "!"

/-- True when there is a digit in every position, and at least one. -/
def isCode (text : String) : Bool :=
  !text.isEmpty && text.all Char.isDigit

/-- Joins the parts with a separator. -/
def path (parts : List String) : String :=
  "/".intercalate parts

#eval greeting "Ana" 3
#eval shout "hello"
#eval isCode "00123"
#eval path ["home", "docs", "readme"]
