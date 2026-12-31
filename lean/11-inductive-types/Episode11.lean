/-! Episode 11: inductive types. -/

/-- One of three values, and nothing else. -/
inductive Size where
  | small
  | medium
  | large
  deriving Repr, DecidableEq

def Size.price : Size → Nat
  | .small => 500
  | .medium => 700
  | .large => 900

/-- Each case carries its own data. -/
inductive Payment where
  | cash
  | card (installments : Nat)
  | voucher (code : String) (amount : Nat)
  deriving Repr

def Payment.describe : Payment → String
  | .cash => "cash"
  | .card installments => s!"card, {installments}x"
  | .voucher code _ => s!"voucher {code}"

/-- An expression contains smaller expressions. -/
inductive Expr where
  | number (value : Nat)
  | add (left right : Expr)
  | times (left right : Expr)
  deriving Repr

def Expr.eval : Expr → Nat
  | .number value => value
  | .add left right => left.eval + right.eval
  | .times left right => left.eval * right.eval

/-- `2 + 3 * 4`. -/
def sample : Expr := .add (.number 2) (.times (.number 3) (.number 4))

#eval Size.medium.price
#eval (Payment.card 3).describe
#eval sample.eval
