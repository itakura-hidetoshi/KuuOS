namespace Madhyamaka.Ch06V06

structure Observation where
  distinct : Bool
  distinguishedEarlier : Bool
  relatedNow : Bool
  deriving DecidableEq

structure Model where
  trace : Observation
  roleWithoutRelation : Bool

def positive : Model := ⟨⟨true, true, true⟩, true⟩
def negative : Model := ⟨⟨true, true, true⟩, false⟩

theorem sameTrace : positive.trace = negative.trace := rfl

theorem relationIsRetained :
    positive.trace.relatedNow = true ∧ negative.trace.relatedNow = true :=
  ⟨rfl, rfl⟩

theorem oppositeComparisons :
    positive.roleWithoutRelation = true ∧ negative.roleWithoutRelation = false :=
  ⟨rfl, rfl⟩

theorem traceCannotDecideComparison (f : Observation → Bool)
    (sound : ∀ m : Model, f m.trace = m.roleWithoutRelation) : False := by
  have h : true = false := (sound positive).symm.trans
    ((congrArg f sameTrace).trans (sound negative))
  cases h

-- A fixed-role model separates constitutive evidence from an external link.
structure Context where
  episodeEvidence : Bool
  externalLink : Bool

def HasRole (c : Context) : Prop := c.episodeEvidence = true

theorem fixedRoleIgnoresExternalLink (b x y : Bool) :
    HasRole ⟨b, x⟩ ↔ HasRole ⟨b, y⟩ := Iff.rfl

theorem externalLinkCannotReplaceEvidence (x : Bool) :
    ¬ HasRole ⟨false, x⟩ := by
  intro h
  change false = true at h
  cases h

end Madhyamaka.Ch06V06

#print axioms Madhyamaka.Ch06V06.sameTrace
#print axioms Madhyamaka.Ch06V06.relationIsRetained
#print axioms Madhyamaka.Ch06V06.oppositeComparisons
#print axioms Madhyamaka.Ch06V06.traceCannotDecideComparison
#print axioms Madhyamaka.Ch06V06.fixedRoleIgnoresExternalLink
#print axioms Madhyamaka.Ch06V06.externalLinkCannotReplaceEvidence
