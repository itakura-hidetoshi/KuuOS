namespace KuuOS.Madhyamaka.Ch01V08

structure Trace where
  ranAt0 : Bool
  runningAt1 : Bool
  receipt : Bool
  savedInput : Option Nat
  requested : Nat

def observe (t : Trace) : Bool × Bool × Bool :=
  (t.ranAt0, t.runningAt1, t.receipt)

def accepts (t : Trace) : Bool :=
  match t.savedInput with
  | none => false
  | some source => decide (source = t.requested)

def matched : Trace := ⟨true, false, true, some 7, 7⟩
def mismatched : Trace := ⟨true, false, true, some 8, 7⟩
def noPayload : Trace := ⟨true, false, true, none, 7⟩

theorem sameHistoryDifferentRead :
    observe matched = observe mismatched ∧
    accepts matched = true ∧ accepts mismatched = false := by
  exact ⟨rfl, rfl, rfl⟩

theorem stoppedWithSuccess :
    matched.runningAt1 = false ∧ accepts matched = true := by
  exact ⟨rfl, rfl⟩

theorem receiptWithoutPayload :
    noPayload.receipt = true ∧ accepts noPayload = false := by
  exact ⟨rfl, rfl⟩

theorem noObserverOnlyClassifier :
    ¬ ∃ f : (Bool × Bool × Bool) → Bool, ∀ t, f (observe t) = accepts t := by
  intro h
  obtain ⟨f, hf⟩ := h
  have he : accepts matched = accepts mismatched :=
    (hf matched).symm.trans ((congrArg f sameHistoryDifferentRead.1).trans (hf mismatched))
  have hf' : true = false :=
    sameHistoryDifferentRead.2.1.symm.trans (he.trans sameHistoryDifferentRead.2.2)
  cases hf'

/-- Receiver readiness is a separate input, not inferred from the receipt. -/
def canRead (t : Trace) (receiverReady : Bool) : Bool :=
  receiverReady && accepts t

theorem samePayloadNotEnough :
    canRead matched true = true ∧ canRead matched false = false := by
  exact ⟨rfl, rfl⟩

#print axioms samePayloadNotEnough
#print axioms sameHistoryDifferentRead
#print axioms stoppedWithSuccess
#print axioms receiptWithoutPayload
#print axioms noObserverOnlyClassifier

end KuuOS.Madhyamaka.Ch01V08
