/- Synthetic state-identity model; no claim concerning rebirth. -/
namespace MMK.Ch21V20

structure Mark where
  time : Nat
  actor : Nat
  parts : Nat
  phase : Nat
  lineage : Nat

def FullMatch (a b : Mark) : Prop :=
  a.time = b.time ∧ a.actor = b.actor ∧ a.parts = b.parts ∧ a.phase = b.phase

def Incompatible (ends starts : Mark → Prop) : Prop :=
  ∀ a b, FullMatch a b → ends a → starts b → False

def oldMark : Mark := ⟨1, 0, 2, 0, 7⟩
def newMark : Mark := ⟨1, 0, 3, 1, 7⟩
def otherPhase : Mark := ⟨1, 0, 2, 1, 7⟩
def otherLineage : Mark := ⟨1, 0, 2, 0, 8⟩

theorem timeActorLineage_notParts :
    oldMark.time = newMark.time ∧ oldMark.actor = newMark.actor ∧
    oldMark.lineage = newMark.lineage ∧ oldMark.parts ≠ newMark.parts := by
  decide

theorem composition_notPhase :
    oldMark.parts = otherPhase.parts ∧ ¬ FullMatch oldMark otherPhase := by
  unfold FullMatch
  decide

theorem matchingComposition_notLineage :
    FullMatch oldMark otherLineage ∧ oldMark.lineage ≠ otherLineage.lineage := by
  unfold FullMatch
  decide

theorem scopedConflict {ends starts : Mark → Prop} {a b : Mark}
    (rule : Incompatible ends starts) (ea : ends a) (sb : starts b)
    (ht : a.time = b.time) (ha : a.actor = b.actor)
    (hp : a.parts = b.parts) (hs : a.phase = b.phase) : False :=
  rule a b ⟨ht, ha, hp, hs⟩ ea sb

theorem distinctMarks_canCarryBoth :
    ∃ ends starts : Mark → Prop, Incompatible ends starts ∧
      ends oldMark ∧ starts newMark := by
  refine ⟨(· = oldMark), (· = newMark), ?_, rfl, rfl⟩
  intro a b h ea sb
  subst a
  subst b
  exact timeActorLineage_notParts.2.2.2 h.2.2.1

theorem sameSubject_of_sharedScope {a b scope : Nat} {member : Nat → Nat → Prop}
    (unique : ∀ s x y, member s x → member s y → x = y)
    (ha : member scope a) (hb : member scope b) : a = b :=
  unique scope a b ha hb

theorem uniquePerScope_notAcrossScopes :
    (∀ s x y : Nat, s = x → s = y → x = y) ∧
    (0 : Nat) = 0 ∧ (1 : Nat) = 1 ∧ (0 : Nat) ≠ 1 := by
  exact ⟨fun _ _ _ hx hy => hx.symm.trans hy, rfl, rfl, by decide⟩

theorem sameActor_partsOnlyWithBridge (a b : Mark) (partsAt : Nat → Nat → Nat)
    (ht : a.time = b.time) (ha : a.actor = b.actor)
    (pa : a.parts = partsAt a.actor a.phase)
    (pb : b.parts = partsAt b.actor b.phase)
    (hs : a.phase = b.phase) : FullMatch a b := by
  refine ⟨ht, ha, ?_, hs⟩
  rw [pa, pb, ha, hs]

#print axioms sameSubject_of_sharedScope
#print axioms uniquePerScope_notAcrossScopes
#print axioms sameActor_partsOnlyWithBridge
#print axioms timeActorLineage_notParts
#print axioms composition_notPhase
#print axioms matchingComposition_notLineage
#print axioms scopedConflict
#print axioms distinctMarks_canCarryBoth

end MMK.Ch21V20
