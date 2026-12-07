namespace KuuOS.Madhyamaka.Ch01V11

inductive Item where
  | inputA | inputB | finished
  deriving BEq

structure Layout where
  first : Item
  second : Item

def stock : List Item := [.inputA, .inputB]
def forward : Layout := ⟨.inputA, .inputB⟩
def backward : Layout := ⟨.inputB, .inputA⟩

def assemble (l : Layout) : Option Item :=
  if l.first == .inputA && l.second == .inputB then some .finished else none

theorem notAnItemInStock : stock.contains Item.finished = false := rfl

theorem orderedConnectionMatters :
    assemble forward = some .finished ∧ assemble backward = none :=
  ⟨rfl, rfl⟩

theorem noPrecontainedProductYetConstructible :
    stock.contains Item.finished = false ∧ assemble forward = some .finished :=
  ⟨notAnItemInStock, rfl⟩

/-- Counts omit the placement of the inputs, not their multiplicity. -/
def inventory (xs : List Item) : Nat × Nat × Nat :=
  ((xs.filter (· == .inputA)).length, (xs.filter (· == .inputB)).length,
    (xs.filter (· == .finished)).length)

def parts (l : Layout) : List Item := [l.first, l.second]

theorem identicalStockDifferentAssembly :
    inventory (parts forward) = inventory stock ∧
    inventory (parts backward) = inventory stock ∧
    assemble forward = some .finished ∧ assemble backward = none :=
  ⟨rfl, rfl, rfl, rfl⟩

/-- The ability to use an assembly rule is separate from layout. -/
def withSupport (supported : Bool) (l : Layout) : Option Item :=
  if supported then assemble l else none

theorem layoutAloneDoesNotSuffice :
    withSupport true forward = some .finished ∧
    withSupport false forward = none :=
  ⟨rfl, rfl⟩

#print axioms layoutAloneDoesNotSuffice
#print axioms identicalStockDifferentAssembly
#print axioms notAnItemInStock
#print axioms orderedConnectionMatters
#print axioms noPrecontainedProductYetConstructible

end KuuOS.Madhyamaka.Ch01V11
