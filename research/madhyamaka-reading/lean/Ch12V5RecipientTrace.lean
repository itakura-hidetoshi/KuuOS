namespace Ch12V5

structure Trace where
  priorID : Option Nat
  deliveryRecord : Option Nat
  experienced : Bool

def publicView (t : Trace) : Option Nat × Option Nat :=
  (t.priorID, t.deliveryRecord)

def recordedOnly : Trace := ⟨some 7, some 7, false⟩
def experiencedToo : Trace := ⟨some 7, some 7, true⟩

theorem sameView : publicView recordedOnly = publicView experiencedToo := rfl

theorem differentExperience : recordedOnly.experienced ≠ experiencedToo.experienced :=
  Bool.noConfusion

theorem noUniversalDecoder :
    ¬ ∃ decode : (Option Nat × Option Nat) → Bool,
      ∀ t : Trace, decode (publicView t) = t.experienced := by
  rintro ⟨decode, hd⟩
  exact differentExperience ((hd recordedOnly).symm.trans
    ((congrArg decode sameView).trans (hd experiencedToo)))

theorem priorIDWithExperience :
    experiencedToo.priorID = some 7 ∧ experiencedToo.experienced = true :=
  ⟨rfl, rfl⟩

#print axioms sameView
#print axioms differentExperience
#print axioms noUniversalDecoder
#print axioms priorIDWithExperience

end Ch12V5
