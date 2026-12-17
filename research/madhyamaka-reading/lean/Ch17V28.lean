namespace Ch17V28
inductive Role where
  | actor | recipient
  deriving DecidableEq

structure Event where
  bearer : Nat
  role : Role
  time : Nat
  action : Nat
  target : Nat

def a : Event := ⟨0, .actor, 0, 7, 3⟩
def b : Event := ⟨0, .recipient, 1, 7, 3⟩
def c : Event := ⟨1, .recipient, 1, 7, 3⟩

-- A stipulated link, not evidence of empirical causation.
def linked (x y : Event) : Prop :=
  x.role = .actor ∧ y.role = .recipient ∧ y.time = x.time + 1

def actionMatched (x y : Event) : Prop := x.action = y.action

def receipt (receivedAction receivedTarget : Nat) (y : Event) : Prop :=
  receivedAction = y.action ∧ receivedTarget = y.target

def attributable (x y : Event) (receivedAction receivedTarget : Nat) : Prop :=
  linked x y ∧ actionMatched x y ∧ x.target = y.target ∧
    receipt receivedAction receivedTarget y

theorem same_bearer_different_role :
    a.bearer = b.bearer ∧ a.role ≠ b.role ∧ linked a b := by
  exact ⟨rfl, fun h => Role.noConfusion h, rfl, rfl, rfl⟩

theorem different_bearer_with_link : a.bearer ≠ c.bearer ∧ linked a c := by
  exact ⟨fun h => Nat.noConfusion h, rfl, rfl, rfl⟩

theorem same_bearer_without_link : ¬ linked a a := by
  intro h
  exact Role.noConfusion h.2.1

theorem wrong_receipt_action : ¬ attributable a b 0 3 := by
  intro h
  exact Nat.noConfusion h.2.2.2.1

theorem wrong_receipt_target : ¬ attributable a b 7 0 := by
  intro h
  exact Nat.noConfusion h.2.2.2.2

theorem bounded_attribution : attributable a b 7 3 := by
  exact ⟨⟨rfl, rfl, rfl⟩, rfl, rfl, rfl, rfl⟩

theorem conjunct_reduces_to_extra_condition (S : Prop) :
    (attributable a b 7 3 ∧ S) ↔ S := by
  exact ⟨fun h => h.2, fun h => ⟨bounded_attribution, h⟩⟩

def extraClaim (w : Bool) : Prop := w = true

theorem same_attribution_different_extra_claim :
    (attributable a b 7 3 ∧ extraClaim true) ∧
    (attributable a b 7 3 ∧ ¬ extraClaim false) := by
  exact ⟨⟨bounded_attribution, rfl⟩, ⟨bounded_attribution, fun h => Bool.noConfusion h⟩⟩

#print axioms same_attribution_different_extra_claim
#print axioms same_bearer_different_role
#print axioms different_bearer_with_link
#print axioms same_bearer_without_link
#print axioms wrong_receipt_action
#print axioms wrong_receipt_target
#print axioms bounded_attribution
#print axioms conjunct_reduces_to_extra_condition
end Ch17V28
