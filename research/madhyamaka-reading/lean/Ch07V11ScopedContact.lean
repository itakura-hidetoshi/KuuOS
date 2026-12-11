/- Synthetic contact model for T1564 Ch. 7 v. 11, not a proof of MMK. -/
namespace Madhyamaka.Ch07V11

structure Frame where
  forming : Bool
  lampPresent : Bool
  emits : Bool
  arrives : Bool
  darkTarget : Bool
  becomesClear : Bool

def ContactEligible (x : Frame) : Prop :=
  x.lampPresent = true ∧ x.emits = true ∧ x.arrives = true ∧ x.darkTarget = true

def ObservedChange (x : Frame) : Prop :=
  x.darkTarget = true ∧ x.becomesClear = true

def ContactEffectCandidate (x : Frame) : Prop :=
  ContactEligible x ∧ ObservedChange x

def onset : Frame := ⟨true, true, true, false, true, false⟩
def laterForming : Frame := ⟨true, true, true, true, true, true⟩
def unchangedAtContact : Frame := ⟨true, true, true, true, true, false⟩
def clearWithoutArrival : Frame := ⟨true, true, true, false, true, true⟩

theorem no_contact_candidate_without_arrival (x : Frame)
    (h : x.arrives = false) : ¬ ContactEffectCandidate x := by
  intro he
  have bad : false = true := h.symm.trans he.1.2.2.1
  cases bad

theorem emission_before_arrival :
    onset.emits = true ∧ ¬ ContactEligible onset := by
  unfold onset ContactEligible
  decide

theorem common_forming_label_different_eligibility :
    onset.forming = laterForming.forming ∧ ¬ ContactEligible onset ∧
    ContactEligible laterForming := by
  unfold onset laterForming ContactEligible
  decide

theorem contact_not_sufficient_for_change :
    ContactEligible unchangedAtContact ∧ ¬ ObservedChange unchangedAtContact := by
  unfold unchangedAtContact ContactEligible ObservedChange
  decide

theorem no_arrival_not_no_change :
    ObservedChange clearWithoutArrival ∧ ¬ ContactEffectCandidate clearWithoutArrival := by
  unfold clearWithoutArrival ContactEffectCandidate ContactEligible ObservedChange
  decide

-- Instant and target are separately checked before two reports can be joined.
structure Stamp where
  instant : Nat
  target : Nat

def Joinable (a b : Stamp) : Prop := a.instant = b.instant ∧ a.target = b.target

theorem different_instants_cannot_join (a b : Stamp)
    (h : a.instant ≠ b.instant) : ¬ Joinable a b := fun j => h j.1

theorem different_targets_cannot_join (a b : Stamp)
    (h : a.target ≠ b.target) : ¬ Joinable a b := fun j => h j.2

-- Reachability is relative to the specified class of admissible frames.
def MayArrive (allowed : Frame → Prop) : Prop :=
  ∃ x, allowed x ∧ x.arrives = true

def formingFrames (x : Frame) : Prop := x.forming = true

theorem not_arrived_now_but_may_arrive :
    onset.arrives = false ∧ MayArrive formingFrames :=
  ⟨rfl, ⟨laterForming, rfl, rfl⟩⟩

theorem blocked_in_all_allowed_frames (allowed : Frame → Prop)
    (h : ∀ x, allowed x → x.arrives = false) : ¬ MayArrive allowed := by
  rintro ⟨x, ha, hr⟩
  have bad : false = true := (h x ha).symm.trans hr
  cases bad

-- A separate, explicitly ordered rule allows delay but preserves lineage.
structure Event where
  stamp : Stamp
  lineage : Nat

def OrderedCompatible (a b : Event) : Prop :=
  a.stamp.target = b.stamp.target ∧ a.lineage = b.lineage ∧
  a.stamp.instant < b.stamp.instant

theorem delay_with_matching_lineage :
    OrderedCompatible ⟨⟨1, 5⟩, 8⟩ ⟨⟨2, 5⟩, 8⟩ := by
  unfold OrderedCompatible
  decide

theorem same_target_and_order_wrong_lineage :
    ¬ OrderedCompatible ⟨⟨1, 5⟩, 8⟩ ⟨⟨2, 5⟩, 9⟩ := by
  unfold OrderedCompatible
  decide

#print axioms no_contact_candidate_without_arrival
#print axioms emission_before_arrival
#print axioms common_forming_label_different_eligibility
#print axioms contact_not_sufficient_for_change
#print axioms no_arrival_not_no_change
#print axioms different_instants_cannot_join
#print axioms different_targets_cannot_join

#print axioms not_arrived_now_but_may_arrive
#print axioms blocked_in_all_allowed_frames

#print axioms delay_with_matching_lineage
#print axioms same_target_and_order_wrong_lineage

end Madhyamaka.Ch07V11
