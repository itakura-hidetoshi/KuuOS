namespace Ch12V6

structure Trace where
  senderBasis : Option Nat
  recipientBasis : Option Nat

def sourceID (t : Trace) : Option Nat := t.senderBasis

def eraseRecipient (t : Trace) : Trace := { t with recipientBasis := none }
def eraseSender (t : Trace) : Trace := { t with senderBasis := none }

def sample : Trace := ⟨some 4, some 9⟩

theorem sourceUnaffectedByRecipient (t : Trace) :
    sourceID (eraseRecipient t) = sourceID t := rfl

theorem senderErasureRemovesSource (t : Trace) :
    sourceID (eraseSender t) = none := rfl

theorem recipientErasureNotSenderErasure :
    sourceID (eraseRecipient sample) ≠ sourceID (eraseSender sample) :=
  fun impossible => nomatch impossible

theorem recipientEvidenceDoesNotRecoverSource :
    ¬ ∃ recover : Option Nat → Option Nat,
      ∀ t : Trace, recover t.recipientBasis = sourceID t := by
  rintro ⟨recover, h⟩
  exact recipientErasureNotSenderErasure ((h sample).symm.trans (h (eraseSender sample)))

#print axioms sourceUnaffectedByRecipient
#print axioms senderErasureRemovesSource
#print axioms recipientErasureNotSenderErasure
#print axioms recipientEvidenceDoesNotRecoverSource

end Ch12V6
