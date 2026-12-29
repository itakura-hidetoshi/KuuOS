import Lean
namespace Madhyamaka.Ch24V04
-- The two implications are assumptions, not definitions of the Three Jewels.
def NoMember {P : Type} (q : P → Prop) : Prop := ∀ p, ¬ q p
def NeedsMember {P : Type} (g : Prop) (q : P → Prop) : Prop :=
  g → ∃ p, q p
def NeedsBasis (d basis : Prop) : Prop := d → basis
theorem no_member_no_group {P : Type} {g : Prop} {q : P → Prop}
    (h : NeedsMember g q) (n : NoMember q) : ¬ g := by
  intro hg
  obtain ⟨p,hp⟩ := h hg
  exact n p hp
theorem no_basis_no_teaching {d basis : Prop} (h : NeedsBasis d basis)
    (n : ¬ basis) : ¬ d := fun hd => n (h hd)
theorem two_branches {P : Type} {g d basis : Prop} {q : P → Prop}
    (hg : NeedsMember g q) (hd : NeedsBasis d basis)
    (nq : NoMember q) (nb : ¬ basis) : ¬ g ∧ ¬ d :=
  ⟨no_member_no_group hg nq,no_basis_no_teaching hd nb⟩
theorem member_bridge_needed :
    ¬ ∀ (g : Prop) (q : Unit → Prop), NoMember q → ¬ g := by
  intro h
  exact h True (fun _ => False) (fun _ k => k) True.intro
theorem basis_bridge_needed :
    ¬ ∀ (d basis : Prop), (¬ basis) → ¬ d := by
  intro h
  exact h True False (fun k => k) True.intro
theorem member_not_sufficient :
    ¬ ∀ (g : Prop) (q : Unit → Prop), NeedsMember g q → (∃ p, q p) → g := by
  intro h
  exact h False (fun _ => True) (fun k => False.elim k) ⟨(),True.intro⟩
theorem basis_not_sufficient :
    ¬ ∀ (d basis : Prop), NeedsBasis d basis → basis → d := by
  intro h
  exact h False True (fun k => False.elim k) True.intro
theorem no_group_not_no_members :
    ¬ ∀ (g : Prop) (q : Unit → Prop), NeedsMember g q → (¬ g) → NoMember q := by
  intro h
  exact h False (fun _ => True) (fun k => False.elim k) (fun k => k) () True.intro
theorem no_teaching_not_no_basis :
    ¬ ∀ d basis : Prop, NeedsBasis d basis → (¬ d) → ¬ basis := by
  intro h
  exact h False True (fun k => False.elim k) (fun k => k) True.intro
def contextualMember (w : Bool) (_ : Unit) : Prop := w = true
def contextualGroup (w : Bool) : Prop := w = true
theorem contextual_bridge (w : Bool) :
    NeedsMember (contextualGroup w) (contextualMember w) := fun h => ⟨(),h⟩
theorem local_group_absence : ¬ contextualGroup false := by intro h; cases h
theorem another_context_group : contextualGroup true := rfl
-- A toy association: two slots, independent qualification, and a link.
structure Assembly where
  memberA : Bool
  memberB : Bool
  qualifiesA : Bool
  qualifiesB : Bool
  link : Bool
  deriving DecidableEq, Repr
def count (a : Assembly) : Nat :=
  (if a.memberA then 1 else 0) + (if a.memberB then 1 else 0)
def qualified (a : Assembly) : Bool :=
  (a.memberA && a.qualifiesA) || (a.memberB && a.qualifiesB)
def formed (a : Assembly) : Bool :=
  a.memberA && a.memberB && a.qualifiesA && a.qualifiesB && a.link
theorem formed_needs_members (a : Assembly) :
    formed a = true → a.memberA = true ∧ a.memberB = true := by
  cases a with
  | mk a b q r l => cases a <;> cases b <;> cases q <;> cases r <;> cases l <;> simp [formed]
theorem formed_needs_qualified (a : Assembly) :
    formed a = true → qualified a = true := by
  cases a with
  | mk a b q r l => cases a <;> cases b <;> cases q <;> cases r <;> cases l <;> simp [formed,qualified]
theorem formed_needs_link (a : Assembly) :
    formed a = true → a.link = true := by
  cases a with
  | mk a b q r l => cases a <;> cases b <;> cases q <;> cases r <;> cases l <;> simp [formed]
def full : Assembly := ⟨true,true,true,true,true⟩
def disconnected : Assembly := ⟨true,true,true,true,false⟩
def unqualified : Assembly := ⟨true,true,false,false,true⟩
theorem full_formed : formed full = true := rfl
theorem disconnected_not_formed : formed disconnected = false := rfl
theorem qualified_not_formed : qualified disconnected = true ∧ formed disconnected = false := ⟨rfl,rfl⟩
theorem same_count_diff_link : count full = count disconnected ∧ formed full ≠ formed disconnected := ⟨rfl,by decide⟩
theorem same_count_diff_quality : count full = count unqualified ∧ formed full ≠ formed unqualified := ⟨rfl,by decide⟩
theorem no_count_decoder : ¬ ∃ d : Nat → Bool, ∀ a, d (count a) = formed a := by
  rintro ⟨d,h⟩
  exact Bool.noConfusion ((h full).symm.trans (h disconnected))
def removeLink (a : Assembly) : Assembly := {a with link := false}
theorem remove_link_preserves_count (a : Assembly) : count (removeLink a) = count a := rfl
theorem remove_link_not_formed (a : Assembly) : formed (removeLink a) = false := by
  simp [formed,removeLink]
theorem remove_link_preserves_qualified (a : Assembly) : qualified (removeLink a) = qualified a := rfl
def observed (seen : Bool) (v : Bool) : Option Bool := if seen then some v else none
theorem missing_not_false (v : Bool) : observed false v ≠ some false := by simp [observed]
theorem missing_not_true (v : Bool) : observed false v ≠ some true := by simp [observed]
theorem absence_not_inferred : observed false true = observed false false := rfl
theorem no_missing_decoder : ¬ ∃ d : Option Bool → Bool, ∀ b, d (observed false b) = b := by
  rintro ⟨d,h⟩
  exact Bool.noConfusion ((h true).symm.trans (h false))
-- An abstract content/evidence model, not adhigamadharma or agamadharma.
structure Source where
  supported : Bool
  understood : Bool
  transmitted : Bool
  recorded : Bool
  receipt : Bool
  deriving DecidableEq, Repr
def verifiedTransmission (s : Source) : Bool :=
  s.supported && s.transmitted && s.recorded && s.receipt
theorem verified_needs_support (s : Source) : verifiedTransmission s = true → s.supported = true := by
  cases s with
  | mk a b c d e => cases a <;> cases c <;> cases d <;> cases e <;> simp [verifiedTransmission]
theorem verified_needs_receipt (s : Source) : verifiedTransmission s = true → s.receipt = true := by
  cases s with
  | mk a b c d e => cases a <;> cases c <;> cases d <;> cases e <;> simp [verifiedTransmission]
def archivedFalse : Source := ⟨false,false,true,true,true⟩
def archivedTrue : Source := ⟨true,true,true,true,true⟩
def untransmitted : Source := ⟨true,true,false,false,false⟩
theorem record_not_support : archivedFalse.recorded = true ∧ archivedFalse.supported = false := ⟨rfl,rfl⟩
theorem same_record_diff_support : archivedFalse.recorded = archivedTrue.recorded ∧
    archivedFalse.supported ≠ archivedTrue.supported := ⟨rfl,by decide⟩
theorem no_record_support_decoder : ¬ ∃ d : Bool → Bool, ∀ s : Source, d s.recorded = s.supported := by
  rintro ⟨d,h⟩
  exact Bool.noConfusion ((h archivedTrue).symm.trans (h archivedFalse))
theorem no_transmission_not_no_support : untransmitted.transmitted = false ∧ untransmitted.supported = true := ⟨rfl,rfl⟩
theorem transmission_not_understanding : (Source.mk true false true true true).transmitted = true ∧
    (Source.mk true false true true true).understood = false := ⟨rfl,rfl⟩
theorem understanding_not_transmission : untransmitted.understood = true ∧ untransmitted.transmitted = false := ⟨rfl,rfl⟩
theorem receipt_not_enough : archivedFalse.receipt = true ∧ verifiedTransmission archivedFalse = false := ⟨rfl,rfl⟩
theorem verified_not_understanding :
    verifiedTransmission ⟨true,false,true,true,true⟩ = true ∧
      (Source.mk true false true true true).understood = false := ⟨rfl,rfl⟩
theorem support_not_verified : untransmitted.supported = true ∧ verifiedTransmission untransmitted = false := ⟨rfl,rfl⟩
def eraseRecord (s : Source) : Source := {s with recorded := false}
theorem erasure_not_content_change (s : Source) : (eraseRecord s).supported = s.supported := rfl
theorem erasure_removes_verification (s : Source) : verifiedTransmission (eraseRecord s) = false := by
  simp [verifiedTransmission,eraseRecord]
-- An independently supplied practice event is not identified by the record.
structure PracticeEvent where
  source : Source
  practiced : Bool
  deriving DecidableEq, Repr
def eventView (e : PracticeEvent) : Bool × Bool := (e.source.transmitted,e.source.recorded)
theorem same_record_different_practice :
    eventView ⟨archivedTrue,true⟩ = eventView ⟨archivedTrue,false⟩ ∧
      (PracticeEvent.mk archivedTrue true).practiced ≠ (PracticeEvent.mk archivedTrue false).practiced :=
  ⟨rfl,by decide⟩
theorem no_practice_decoder :
    ¬ ∃ d : Bool × Bool → Bool, ∀ e, d (eventView e) = e.practiced := by
  rintro ⟨d,h⟩
  exact Bool.noConfusion ((h ⟨archivedTrue,true⟩).symm.trans (h ⟨archivedTrue,false⟩))
theorem understanding_without_practice :
    (PracticeEvent.mk archivedTrue false).source.understood = true ∧
      (PracticeEvent.mk archivedTrue false).practiced = false := ⟨rfl,rfl⟩
end Madhyamaka.Ch24V04
#eval Lean.versionString
#print axioms Madhyamaka.Ch24V04.no_member_no_group
#print axioms Madhyamaka.Ch24V04.no_basis_no_teaching
#print axioms Madhyamaka.Ch24V04.two_branches
#print axioms Madhyamaka.Ch24V04.member_bridge_needed
#print axioms Madhyamaka.Ch24V04.basis_bridge_needed
#print axioms Madhyamaka.Ch24V04.member_not_sufficient
#print axioms Madhyamaka.Ch24V04.basis_not_sufficient
#print axioms Madhyamaka.Ch24V04.no_group_not_no_members
#print axioms Madhyamaka.Ch24V04.no_teaching_not_no_basis
#print axioms Madhyamaka.Ch24V04.contextual_bridge
#print axioms Madhyamaka.Ch24V04.local_group_absence
#print axioms Madhyamaka.Ch24V04.another_context_group
#print axioms Madhyamaka.Ch24V04.formed_needs_members
#print axioms Madhyamaka.Ch24V04.formed_needs_qualified
#print axioms Madhyamaka.Ch24V04.formed_needs_link
#print axioms Madhyamaka.Ch24V04.full_formed
#print axioms Madhyamaka.Ch24V04.disconnected_not_formed
#print axioms Madhyamaka.Ch24V04.qualified_not_formed
#print axioms Madhyamaka.Ch24V04.same_count_diff_link
#print axioms Madhyamaka.Ch24V04.same_count_diff_quality
#print axioms Madhyamaka.Ch24V04.no_count_decoder
#print axioms Madhyamaka.Ch24V04.remove_link_preserves_count
#print axioms Madhyamaka.Ch24V04.remove_link_not_formed
#print axioms Madhyamaka.Ch24V04.remove_link_preserves_qualified
#print axioms Madhyamaka.Ch24V04.missing_not_false
#print axioms Madhyamaka.Ch24V04.missing_not_true
#print axioms Madhyamaka.Ch24V04.absence_not_inferred
#print axioms Madhyamaka.Ch24V04.no_missing_decoder
#print axioms Madhyamaka.Ch24V04.verified_needs_support
#print axioms Madhyamaka.Ch24V04.verified_needs_receipt
#print axioms Madhyamaka.Ch24V04.record_not_support
#print axioms Madhyamaka.Ch24V04.same_record_diff_support
#print axioms Madhyamaka.Ch24V04.no_record_support_decoder
#print axioms Madhyamaka.Ch24V04.no_transmission_not_no_support
#print axioms Madhyamaka.Ch24V04.transmission_not_understanding
#print axioms Madhyamaka.Ch24V04.understanding_not_transmission
#print axioms Madhyamaka.Ch24V04.receipt_not_enough
#print axioms Madhyamaka.Ch24V04.verified_not_understanding
#print axioms Madhyamaka.Ch24V04.support_not_verified
#print axioms Madhyamaka.Ch24V04.erasure_not_content_change
#print axioms Madhyamaka.Ch24V04.erasure_removes_verification
#print axioms Madhyamaka.Ch24V04.same_record_different_practice
#print axioms Madhyamaka.Ch24V04.no_practice_decoder
#print axioms Madhyamaka.Ch24V04.understanding_without_practice
