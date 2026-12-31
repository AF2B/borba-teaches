/-! Episode 05: pairs, lists and arrays. -/

/-- A pair: two values, each with its type. -/
def item : String × Nat := ("coffee", 1250)

/-- A list: linked cells, good for proofs and for small data. -/
def prices : List Nat := [1250, 300, 990]

/-- An array: one block of memory, good for programs. -/
def stock : Array Nat := #[10, 3, 0]

/-- A new list with one value at the front. -/
def withDelivery (values : List Nat) : List Nat := 500 :: values

#eval item.1
#eval withDelivery prices
#eval prices.sum
#eval stock.push 7
#eval stock[1]
