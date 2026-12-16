namespace MMK17V05

structure Trace where
  initiating : Bool
  downstream : Bool
  linked : Bool
  accrued : Bool
  ripened : Bool
  intrinsic : Bool

def Attributed (x : Trace) : Prop :=
  x.initiating = true ∧ x.downstream = true ∧ x.linked = true

def firstOnly : Trace := ⟨true, false, false, false, false, false⟩
def bothUnlinked : Trace := ⟨true, true, false, false, false, false⟩
def linkedNoIntrinsic : Trace := ⟨true, true, true, false, false, false⟩

theorem first_not_second : firstOnly.initiating = true ∧ ¬ Attributed firstOnly := by
  refine ⟨rfl, ?_⟩
  intro h
  have hb : false = true := h.2.1
  cases hb

theorem cooccurrence_not_attribution :
    bothUnlinked.initiating = true ∧ bothUnlinked.downstream = true ∧ ¬ Attributed bothUnlinked := by
  refine ⟨rfl, rfl, ?_⟩
  intro h
  have hb : false = true := h.2.2
  cases hb

theorem attributed_without_intrinsic_flag :
    Attributed linkedNoIntrinsic ∧ linkedNoIntrinsic.intrinsic = false :=
  ⟨⟨rfl, rfl, rfl⟩, rfl⟩

theorem bridge_needed (x : Trace)
    (bridge : Attributed x → x.intrinsic = true) (h : Attributed x) :
    x.intrinsic = true := bridge h

def accruedWithoutFruit : Trace := ⟨true, true, true, true, false, false⟩

theorem attribution_not_accrual :
    Attributed linkedNoIntrinsic ∧ linkedNoIntrinsic.accrued = false :=
  ⟨⟨rfl, rfl, rfl⟩, rfl⟩

theorem accrual_not_ripening :
    Attributed accruedWithoutFruit ∧ accruedWithoutFruit.accrued = true ∧
      accruedWithoutFruit.ripened = false :=
  ⟨⟨rfl, rfl, rfl⟩, rfl, rfl⟩

theorem attribution_does_not_force_intrinsic :
    ¬ (∀ x : Trace, Attributed x → x.intrinsic = true) := by
  intro bridge
  have bad : false = true := bridge linkedNoIntrinsic ⟨rfl, rfl, rfl⟩
  cases bad

#print axioms attribution_not_accrual
#print axioms accrual_not_ripening
#print axioms attribution_does_not_force_intrinsic
#print axioms first_not_second
#print axioms cooccurrence_not_attribution
#print axioms attributed_without_intrinsic_flag
#print axioms bridge_needed

end MMK17V05
