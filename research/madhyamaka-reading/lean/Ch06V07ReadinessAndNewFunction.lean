namespace Madhyamaka.Ch06V07

structure State where
  leftReady : Bool
  rightReady : Bool
  connected : Bool

def Ready (s : State) : Prop := s.leftReady = true ∧ s.rightReady = true
def Works (s : State) : Prop := Ready s ∧ s.connected = true
def withLink (s : State) (b : Bool) : State := { s with connected := b }

theorem readyUnchanged (s : State) (b : Bool) : Ready (withLink s b) ↔ Ready s :=
  Iff.rfl

theorem linkCanEnableWork (s : State) (h : Ready s) :
    Works (withLink s true) ∧ ¬ Works (withLink s false) := by
  refine ⟨⟨h, rfl⟩, ?_⟩
  intro hw
  have bad : false = true := hw.2
  cases bad

theorem linkCannotRepairReadiness (s : State) (h : ¬ Ready s) :
    ¬ Works (withLink s true) := fun w => h w.1

structure Trace where
  connectedNow : Bool
  readyNow : Bool
  readyAfterRemoval : Bool
  deriving DecidableEq

structure History where
  trace : Trace
  formedWithLink : Bool

def independentHistory : History := ⟨⟨true, true, true⟩, false⟩
def linkedHistory : History := ⟨⟨true, true, true⟩, true⟩

theorem sameRemovalTrace : independentHistory.trace = linkedHistory.trace := rfl

theorem traceDoesNotIdentifyFormation (inferFrom : Trace → Bool)
    (sound : ∀ h : History, inferFrom h.trace = h.formedWithLink) : False := by
  have bad : false = true := (sound independentHistory).symm.trans
    ((congrArg inferFrom sameRemovalTrace).trans (sound linkedHistory))
  cases bad

-- Revisit the same subject at a later stage, without rewriting its past.
def survives (initiallyReady supported : Bool) : Bool := initiallyReady && supported

theorem sameSubjectNeedsSupportLater :
    survives true true = true ∧ survives true false = false := ⟨rfl, rfl⟩

-- Two histories under one formation rule; neither requires a new rule.
def forms (backing linked : Bool) : Bool := backing || linked

def afterFormation (backing initialLink : Bool) : Trace :=
  ⟨true, forms backing initialLink, forms backing initialLink⟩

theorem commonRuleSameTrace : afterFormation true false = afterFormation false true := rfl

theorem commonRuleLinkNotUniformlyNecessary :
    forms true false = true ∧ forms false false = false := ⟨rfl, rfl⟩

end Madhyamaka.Ch06V07

#print axioms Madhyamaka.Ch06V07.readyUnchanged
#print axioms Madhyamaka.Ch06V07.linkCanEnableWork
#print axioms Madhyamaka.Ch06V07.linkCannotRepairReadiness
#print axioms Madhyamaka.Ch06V07.sameRemovalTrace
#print axioms Madhyamaka.Ch06V07.traceDoesNotIdentifyFormation
#print axioms Madhyamaka.Ch06V07.sameSubjectNeedsSupportLater
#print axioms Madhyamaka.Ch06V07.commonRuleSameTrace
#print axioms Madhyamaka.Ch06V07.commonRuleLinkNotUniformlyNecessary
