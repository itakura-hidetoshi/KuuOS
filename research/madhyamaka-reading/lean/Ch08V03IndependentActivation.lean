/-!
MMK / T1564 08.03: alternative supports in a closed evidence model.
The constructors enumerate supported routes in this model, not causes in the world.
-/
namespace Madhyamaka.Ch08V03

structure Record where
  listed : Bool
  localLink : Bool
  otherLink : Bool

inductive Supported (r : Record) : Prop where
  | primary (h : r.localLink = true) : Supported r
  | other (h : r.otherLink = true) : Supported r

def alternativeOnly : Record := ⟨true, false, true⟩
def noListedSupport : Record := ⟨true, false, false⟩

theorem withoutLocalStillSupported :
    alternativeOnly.localLink = false ∧ Supported alternativeOnly :=
  ⟨rfl, Supported.other rfl⟩

theorem neitherListedRoute (r : Record) (a : r.localLink = false)
    (b : r.otherLink = false) : ¬ Supported r := by
  intro h
  cases h with
  | primary h => cases a.symm.trans h
  | other h => cases b.symm.trans h

theorem listingNotEnough :
    noListedSupport.listed = true ∧ ¬ Supported noListedSupport :=
  ⟨rfl, neitherListedRoute _ rfl rfl⟩

theorem closedLocalRequiresLink (r : Record) (h : Supported r)
    (b : r.otherLink = false) : r.localLink = true := by
  cases h with
  | primary h => exact h
  | other h => cases b.symm.trans h

theorem unlistedCanBeSupported :
    ∃ r : Record, r.listed = false ∧ Supported r :=
  ⟨⟨false, true, false⟩, rfl, Supported.primary rfl⟩

theorem closedClaimsOnlyWithOwnEvidence (a w : Record) (actorClaim workClaim : Prop)
    (coverActor : actorClaim → Supported a) (coverWork : workClaim → Supported w)
    (a0 : a.localLink = false) (a1 : a.otherLink = false)
    (w0 : w.localLink = false) (w1 : w.otherLink = false) :
    (¬ actorClaim) ∧ (¬ workClaim) :=
  ⟨fun ha => neitherListedRoute a a0 a1 (coverActor ha),
   fun hw => neitherListedRoute w w0 w1 (coverWork hw)⟩

theorem actorAndWorkEvidenceCanDiffer :
    ¬ Supported noListedSupport ∧ Supported alternativeOnly :=
  ⟨neitherListedRoute _ rfl rfl, Supported.other rfl⟩

#print axioms withoutLocalStillSupported
#print axioms neitherListedRoute
#print axioms listingNotEnough
#print axioms closedLocalRequiresLink
#print axioms unlistedCanBeSupported
#print axioms closedClaimsOnlyWithOwnEvidence
#print axioms actorAndWorkEvidenceCanDiffer
end Madhyamaka.Ch08V03
