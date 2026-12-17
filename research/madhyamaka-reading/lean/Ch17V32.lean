/- Synthetic record model for MMK 17.32. It proves no claim about svabhāva. -/
namespace MMK1732

structure Action where
  event : Nat
  kind : Bool
  target : Nat
  context : Nat

inductive Role where
  | performer | arranger

structure Entry where
  action : Action
  subject : Nat
  role : Role

def PerformerOf (r : Entry) (a : Action) (s : Nat) : Prop :=
  r.action = a ∧ r.subject = s ∧ r.role = .performer

def ApprovalOf (issued : Option Action) (a : Action) : Prop := issued = some a

def sample : Action := ⟨1, true, 2, 3⟩
def performed : Entry := ⟨sample, 4, .performer⟩
def arranged : Entry := ⟨sample, 4, .arranger⟩

def Seen (o : Option Nat) (a : Action) : Prop := o = some a.event

theorem same_observation_different_roles :
    Seen (some 1) sample ∧ PerformerOf performed sample 4 ∧
      ¬ PerformerOf arranged sample 4 := by
  refine ⟨rfl, ⟨rfl, rfl, rfl⟩, ?_⟩
  intro ⟨_, _, hr⟩
  change Role.arranger = Role.performer at hr
  cases hr

theorem wrong_target_refuses (r : Entry) (a : Action) (s : Nat)
    (h : r.action.target ≠ a.target) : ¬ PerformerOf r a s := by
  intro p
  exact h (congrArg Action.target p.1)

theorem wrong_context_refuses (r : Entry) (a : Action) (s : Nat)
    (h : r.action.context ≠ a.context) : ¬ PerformerOf r a s := by
  intro p
  exact h (congrArg Action.context p.1)

theorem wrong_kind_refuses (r : Entry) (a : Action) (s : Nat)
    (h : r.action.kind ≠ a.kind) : ¬ PerformerOf r a s := by
  intro p
  exact h (congrArg Action.kind p.1)

theorem performed_without_approval_record :
    PerformerOf performed sample 4 ∧ ¬ ApprovalOf none sample := by
  refine ⟨⟨rfl, rfl, rfl⟩, ?_⟩
  intro h
  change none = some sample at h
  cases h

theorem missing_observation_with_performer_record :
    ¬ Seen none sample ∧ PerformerOf performed sample 4 := by
  refine ⟨?_, ⟨rfl, rfl, rfl⟩⟩
  intro h
  change none = some 1 at h
  cases h

-- Positive matched execution evidence is distinct from a role label.
def RealizedBy (receipt : Option Entry) (a : Action) (s : Nat) : Prop :=
  ∃ r, receipt = some r ∧ PerformerOf r a s

def other : Action := ⟨2, true, 2, 3⟩
def otherPerformed : Entry := ⟨other, 5, .performer⟩

theorem label_alone_has_no_realization_receipt :
    PerformerOf performed sample 4 ∧ ¬ RealizedBy none sample 4 := by
  refine ⟨⟨rfl, rfl, rfl⟩, ?_⟩
  intro ⟨r, hr, _⟩
  cases hr

theorem same_kind_different_token :
    other.kind = sample.kind ∧ RealizedBy (some otherPerformed) other 5 ∧
      ¬ RealizedBy (some otherPerformed) sample 5 := by
  refine ⟨rfl, ⟨otherPerformed, rfl, rfl, rfl, rfl⟩, ?_⟩
  intro ⟨r, hr, hp⟩
  have e : otherPerformed = r := Option.some.inj hr
  have bad := congrArg Action.event ((congrArg Entry.action e).trans hp.1)
  change 2 = 1 at bad
  cases bad

-- Synthetic ground truth is a model input, not inferred from a receipt.
structure Scenario where
  actual : Option Entry
  receipt : Option Entry
  approval : Option Action

def PerformedBy (w : Scenario) (a : Action) (s : Nat) : Prop :=
  ∃ r, w.actual = some r ∧ PerformerOf r a s

def CertifiedAttribution (w : Scenario) (a : Action) (s : Nat) : Prop :=
  RealizedBy w.receipt a s

def Authorized (w : Scenario) (a : Action) : Prop := ApprovalOf w.approval a

def actualUncleared : Scenario := ⟨some performed, none, none⟩
def approvedPending : Scenario := ⟨none, none, some sample⟩

theorem actual_without_certificate_or_authorization :
    PerformedBy actualUncleared sample 4 ∧
    ¬ CertifiedAttribution actualUncleared sample 4 ∧
    ¬ Authorized actualUncleared sample :=
  ⟨⟨performed, rfl, rfl, rfl, rfl⟩,
    label_alone_has_no_realization_receipt.2, performed_without_approval_record.2⟩

theorem authorization_without_performance :
    Authorized approvedPending sample ∧ ¬ PerformedBy approvedPending sample 4 := by
  refine ⟨rfl, ?_⟩
  intro ⟨r, hr, _⟩
  change none = some r at hr
  cases hr

#print axioms same_observation_different_roles
#print axioms wrong_target_refuses
#print axioms wrong_context_refuses
#print axioms wrong_kind_refuses
#print axioms performed_without_approval_record
#print axioms missing_observation_with_performer_record
#print axioms label_alone_has_no_realization_receipt
#print axioms same_kind_different_token
#print axioms actual_without_certificate_or_authorization
#print axioms authorization_without_performance
end MMK1732
