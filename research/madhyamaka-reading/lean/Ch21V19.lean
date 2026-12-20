/- Synthetic boundary model; not a proof of the verse or rebirth. -/
namespace MMK.Ch21V19

def HalfOpen (a b t : Nat) : Prop := a ≤ t ∧ t < b

def Closed (a b t : Nat) : Prop := a ≤ t ∧ t ≤ b

def Boundary (finish start : Nat) : Prop := finish = start

def Exclusive (active : Nat → Nat → Prop) : Prop :=
  ∀ t x y, active t x → active t y → x = y

theorem halfOpen_noOverlap (a b c t : Nat) :
    ¬ (HalfOpen a b t ∧ HalfOpen b c t) := by
  intro h
  exact Nat.not_lt_of_ge h.2.1 h.1.2

theorem sameBoundary_withoutOverlap :
    Boundary 1 1 ∧ HalfOpen 1 2 1 ∧ ¬ HalfOpen 0 1 1 := by
  unfold Boundary HalfOpen
  decide

theorem closedBoundary_overlap :
    Boundary 1 1 ∧ Closed 0 1 1 ∧ Closed 1 2 1 := by
  unfold Boundary Closed
  decide

theorem exclusive_rejectsDistinctOverlap {active : Nat → Nat → Prop}
    (single : Exclusive active) (t x y : Nat) (distinct : x ≠ y)
    (oldActive : active t x) (newActive : active t y) : False :=
  distinct (single t x y oldActive newActive)

def TimedLink (finish start oldLineage newLineage : Nat) : Prop :=
  Boundary finish start ∧ oldLineage = newLineage

theorem sameBoundary_notSameLineage : Boundary 1 1 ∧ ¬ TimedLink 1 1 0 1 := by
  unfold TimedLink Boundary
  decide

def AuthorizedLink (finish start : Nat) (authorized : Bool) : Prop :=
  Boundary finish start ∧ authorized = true

theorem sameBoundary_notAuthority :
    Boundary 1 1 ∧ ¬ AuthorizedLink 1 1 false := by
  unfold AuthorizedLink Boundary
  decide

inductive Decision where
  | hold | exclude | allow
  deriving DecidableEq

def evaluate (witness conflict : Bool) : Decision :=
  if conflict then .exclude else if witness then .allow else .hold

theorem missingWitness_notImpossible :
    evaluate false false = .hold ∧ evaluate false true = .exclude := by
  decide

theorem exclusive_rejectsBoundaryWithBridge {active : Nat → Nat → Prop}
    (single : Exclusive active) (b x y : Nat) (distinct : x ≠ y)
    (bridge : Boundary b b → active b x ∧ active b y) : False := by
  have h := bridge rfl
  exact exclusive_rejectsDistinctOverlap single b x y distinct h.1 h.2

theorem lineage_notHandoff : TimedLink 1 1 0 0 ∧ evaluate false false = .hold := by
  unfold TimedLink Boundary
  decide

#print axioms exclusive_rejectsBoundaryWithBridge
#print axioms lineage_notHandoff
#print axioms halfOpen_noOverlap
#print axioms sameBoundary_withoutOverlap
#print axioms closedBoundary_overlap
#print axioms exclusive_rejectsDistinctOverlap
#print axioms sameBoundary_notSameLineage
#print axioms sameBoundary_notAuthority
#print axioms missingWitness_notImpossible

end MMK.Ch21V19
