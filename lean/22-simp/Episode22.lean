/-! Episode 22: `simp`. -/

structure Cart where
  prices : List Nat

def Cart.empty : Cart := { prices := [] }

def Cart.add (cart : Cart) (price : Nat) : Cart :=
  { prices := price :: cart.prices }

def Cart.count (cart : Cart) : Nat := cart.prices.length

/-- An empty cart has no items. -/
@[simp]
theorem Cart.count_empty : Cart.empty.count = 0 := by
  simp [Cart.empty, Cart.count]

/-- Each addition counts one more. -/
@[simp]
theorem Cart.count_add (cart : Cart) (price : Nat) :
    (cart.add price).count = cart.count + 1 := by
  simp [Cart.add, Cart.count]

/-- The two rules above are enough, and `simp` finds them alone. -/
theorem three_items : (((Cart.empty.add 500).add 300).add 990).count = 3 := by
  simp

#check Cart.count_add
