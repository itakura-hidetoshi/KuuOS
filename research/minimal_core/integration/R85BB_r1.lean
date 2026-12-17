import Init
namespace R85BB

-- false is flexible, true needs the false slot.
def edge (i p : Bool) : Prop := i = false ∨ p = false
def before (i : Bool) : Option Bool := if i then none else some false
def exchanged (i : Bool) : Option Bool := some (!i)

theorem firstValid : edge false false ∧ before false = some false ∧
    before true = none := ⟨Or.inl rfl, rfl, rfl⟩

theorem unusedAlternative (i : Bool) : before i ≠ some true := by
  cases i <;> intro e <;> cases e

theorem noDirect (p : Bool) (ok : edge true p) : before false = some p := by
  cases ok with
  | inl h => cases h
  | inr h => rw [h]; rfl

theorem exchangedValid (i : Bool) : edge i (!i) := by
  cases i
  · exact Or.inl rfl
  · exact Or.inr rfl

theorem exchangedDistinct : exchanged false ≠ exchanged true := by
  intro e
  have bad : true = false := Option.some.inj e
  cases bad

theorem oldKept (i : Bool) : (∃ p, before i = some p) → ∃ p, exchanged i = some p :=
  fun _ => ⟨!i, rfl⟩

theorem newServed : before true = none ∧ exchanged true = some false :=
  ⟨rfl, rfl⟩

variable {I P : Type}

def Handoff (allowed : I → P → Prop) (retired : P) (f : I → P) : Prop :=
  (∀ i, allowed i (f i) ∧ f i ≠ retired) ∧ (∀ i j, f i = f j → i = j)

theorem handoffExists (allowed : I → P → Prop) (retired : P) (f : I → P)
    (compat : ∀ i, allowed i (f i)) (live : ∀ i, f i ≠ retired)
    (unique : ∀ i j, f i = f j → i = j) :
    ∃ g, Handoff allowed retired g :=
  ⟨f, fun i => ⟨compat i, live i⟩, unique⟩

theorem needsOption {allowed : I → P → Prop} {retired : P} {f : I → P}
    (h : Handoff allowed retired f) (i : I) :
    ∃ p, allowed i p ∧ p ≠ retired := ⟨f i, h.1 i⟩

theorem collision {allowed : I → P → Prop} {retired : P}
    (x y : I) (distinct : x ≠ y) (sole : P)
    (hx : ∀ p, allowed x p → p ≠ retired → p = sole)
    (hy : ∀ p, allowed y p → p ≠ retired → p = sole) :
    ¬ ∃ f, Handoff allowed retired f := by
  rintro ⟨f, h⟩
  have a := hx (f x) (h.1 x).1 (h.1 x).2
  have b := hy (f y) (h.1 y).1 (h.1 y).2
  exact distinct (h.2 x y (a.trans b.symm))

def count (a : Bool → Bool) : Nat :=
  (if a false then 1 else 0) + (if a true then 1 else 0)

theorem sameCount : count (fun b => !b) = count (fun b => b) ∧
    (fun b : Bool => !b) false ≠ (fun b : Bool => b) false := by
  constructor
  · rfl
  · intro e
    cases e

end R85BB
#print axioms R85BB.firstValid
#print axioms R85BB.unusedAlternative
#print axioms R85BB.noDirect
#print axioms R85BB.exchangedValid
#print axioms R85BB.exchangedDistinct
#print axioms R85BB.oldKept
#print axioms R85BB.newServed
#print axioms R85BB.handoffExists
#print axioms R85BB.needsOption
#print axioms R85BB.collision
#print axioms R85BB.sameCount
