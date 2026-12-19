-- MMK 20.18: scope separation, not a proof of the verse.
namespace MMK.Ch20V18

theorem blocksOnlyUnderBridge {Intrinsic Rise Fall : Prop}
    (absent : ¬ Intrinsic) (forRise : Rise → Intrinsic)
    (forFall : Fall → Intrinsic) : ¬ Rise ∧ ¬ Fall :=
  ⟨fun h => absent (forRise h), fun h => absent (forFall h)⟩

theorem twoBranchesNeedTheirOwnBridges {E Change : Prop}
    (cover : E ∨ ¬ E) (left : E → ¬ Change)
    (right : ¬ E → ¬ Change) : ¬ Change :=
  cover.elim left right

inductive Tick where | before | middle | after

def conditionA : Tick → Bool
  | .before => false | .middle => true | .after => true

def conditionB : Tick → Bool
  | .before => true | .middle => true | .after => false

def available (t : Tick) : Bool := conditionA t && conditionB t

-- A separate assumption in this synthetic model, not a definition of emptiness.
def IntrinsicInExample : Prop := False

theorem notUniformlyAvailable : ¬ (∀ t, available t = true) :=
  fun h => Bool.noConfusion (h .before)

theorem conditionalRise : available .before = false ∧ available .middle = true :=
  ⟨rfl, rfl⟩

theorem conditionalFall : available .middle = true ∧ available .after = false :=
  ⟨rfl, rfl⟩

theorem absenceIsNotTotal : ¬ (∀ t, available t = false) :=
  fun h => Bool.noConfusion (h .middle)

theorem noIntrinsicWithBothChanges :
    ¬ IntrinsicInExample ∧
    (available .before = false ∧ available .middle = true) ∧
    (available .middle = true ∧ available .after = false) :=
  ⟨id, conditionalRise, conditionalFall⟩

theorem conventionalRiseDoesNotSupplyBridge :
    ¬ ((available .before = false ∧ available .middle = true) → IntrinsicInExample) :=
  fun h => h conditionalRise

#print axioms blocksOnlyUnderBridge
#print axioms twoBranchesNeedTheirOwnBridges
#print axioms notUniformlyAvailable
#print axioms conditionalRise
#print axioms conditionalFall
#print axioms absenceIsNotTotal
#print axioms noIntrinsicWithBothChanges
#print axioms conventionalRiseDoesNotSupplyBridge
end MMK.Ch20V18
