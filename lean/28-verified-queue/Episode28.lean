/-! Episode 28: a program and the proof that it is right. -/

/-- A queue made of two lists. New elements go to the front of `back`. -/
structure Queue (α : Type) where
  front : List α
  back : List α

namespace Queue

variable {α : Type}

def empty : Queue α := { front := [], back := [] }

/-- The model: a plain list, in the order the elements leave. -/
def toList (queue : Queue α) : List α := queue.front ++ queue.back.reverse

def enqueue (element : α) (queue : Queue α) : Queue α :=
  { queue with back := element :: queue.back }

def dequeue? (queue : Queue α) : Option (α × Queue α) :=
  match queue.front, queue.back.reverse with
  | first :: rest, _ => some (first, { queue with front := rest })
  | [], first :: rest => some (first, { front := rest, back := [] })
  | [], [] => none

/-- Entering the queue is entering at the end of the list. -/
theorem toList_enqueue (element : α) (queue : Queue α) :
    (queue.enqueue element).toList = queue.toList ++ [element] := by
  simp [enqueue, toList]

/-- Who leaves is the first of the list, and the others stay in order. -/
theorem toList_dequeue? {queue rest : Queue α} {element : α}
    (left : queue.dequeue? = some (element, rest)) :
    queue.toList = element :: rest.toList := by
  unfold dequeue? at left
  split at left <;> simp at left <;> obtain ⟨rfl, rfl⟩ := left <;> simp_all [toList]

/-- The answer `none` means empty, and nothing else. -/
theorem dequeue?_eq_none (queue : Queue α) :
    queue.dequeue? = none ↔ queue.toList = [] := by
  unfold dequeue?
  split <;> simp_all [toList]

end Queue

#eval ((Queue.empty.enqueue 1).enqueue 2).toList
#eval (((Queue.empty.enqueue 1).enqueue 2).dequeue?).map (·.1)
