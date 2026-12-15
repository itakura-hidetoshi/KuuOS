namespace MMK15V5

structure History where
  prior : Prop
  current : Prop
  changed : Prop

def ScopedLoss (h : History) : Prop :=
  h.prior ∧ h.changed ∧ ¬ h.current

theorem lossRequiresPrior (h : History) (l : ScopedLoss h) : h.prior :=
  l.1

theorem noLossWithoutPrior (h : History) (np : ¬ h.prior) : ¬ ScopedLoss h :=
  fun l => np (lossRequiresPrior h l)

theorem currentNegationDoesNotShowLoss :
    ∃ h : History, ¬ h.current ∧ ¬ ScopedLoss h :=
  ⟨⟨False, False, False⟩, id, noLossWithoutPrior _ id⟩

theorem currentNegationCanAccompanyLoss :
    ∃ h : History, ¬ h.current ∧ ScopedLoss h :=
  ⟨⟨True, False, True⟩, id, ⟨trivial, trivial, id⟩⟩

structure Snapshot where
  key : Nat
  criterion : Nat
  tick : Nat
  holds : Prop

def LinkedLoss (a b : Snapshot) (witnessed : Prop) : Prop :=
  a.key = b.key ∧ a.criterion = b.criterion ∧ a.tick < b.tick ∧
  a.holds ∧ ¬ b.holds ∧ witnessed

theorem endpointsDoNotCertifyLoss :
    ∃ a b : Snapshot, a.key = b.key ∧ a.criterion = b.criterion ∧
      a.tick < b.tick ∧ a.holds ∧ ¬ b.holds ∧ ¬ LinkedLoss a b False := by
  refine ⟨⟨0, 0, 0, True⟩, ⟨0, 0, 1, False⟩, rfl, rfl, ?_, trivial, id, ?_⟩
  · exact Nat.zero_lt_succ 0
  · intro h
    exact h.2.2.2.2.2

theorem linkedLossRequiresWitness (a b : Snapshot) (W : Prop)
    (h : LinkedLoss a b W) : W :=
  h.2.2.2.2.2

end MMK15V5

#print axioms MMK15V5.lossRequiresPrior
#print axioms MMK15V5.noLossWithoutPrior
#print axioms MMK15V5.currentNegationDoesNotShowLoss
#print axioms MMK15V5.currentNegationCanAccompanyLoss
#print axioms MMK15V5.endpointsDoNotCertifyLoss
#print axioms MMK15V5.linkedLossRequiresWitness
