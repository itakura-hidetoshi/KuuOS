/- MMK 2.16: same person is not the same scoped role. -/
namespace KuuOS.Madhyamaka.Ch02V16

structure Reading where
  person : Nat
  trip : Nat
  time : Nat
  moves : Bool

def Gait (r : Reading) : Prop := r.moves = true
def Rest (r : Reading) : Prop := r.moves = false

def sameScope (a b : Reading) : Prop :=
  a.person = b.person ∧ a.trip = b.trip ∧ a.time = b.time

theorem no_same_reading_gait_and_rest (r : Reading) (g : Gait r) (s : Rest r) :
    False := by
  have h : true = false := g.symm.trans s
  cases h

theorem opposite_reports_same_scope_refute_agreement {a b : Reading}
    (scope : sameScope a b) (g : Gait a) (s : Rest b) :
    ¬ (sameScope a b → a.moves = b.moves) := by
  intro agree
  have h : true = false := g.symm.trans ((agree scope).trans s)
  cases h

def earlier : Reading := ⟨7, 2, 0, true⟩
def later : Reading := ⟨7, 2, 1, false⟩

theorem same_person_same_trip_role_changes :
    earlier.person = later.person ∧ earlier.trip = later.trip ∧
    Gait earlier ∧ Rest later := ⟨rfl, rfl, rfl, rfl⟩

theorem successive_roles_not_same_scope : ¬ sameScope earlier later := by
  intro h
  have impossible : (0 : Nat) = 1 := h.2.2
  cases impossible

theorem no_person_only_gait_classifier :
    ¬ (∃ classify : Nat → Prop, ∀ r, classify r.person ↔ Gait r) := by
  rintro ⟨f, spec⟩
  have aye : f earlier.person := (spec earlier).2 rfl
  have laterMoves : Gait later := (spec later).1 aye
  exact no_same_reading_gait_and_rest later laterMoves rfl

def Participant (r : Reading) : Prop := r.person = 7 ∧ r.trip = 2

theorem participation_remains_during_rest :
    Participant earlier ∧ Participant later ∧ Rest later :=
  ⟨⟨rfl, rfl⟩, ⟨rfl, rfl⟩, rfl⟩

theorem a_motion_grounded_role_excludes_rest
    (role : Reading → Prop) (grounded : ∀ r, role r → Gait r)
    (r : Reading) (h : role r) : ¬ Rest r :=
  fun calm => no_same_reading_gait_and_rest r (grounded r h) calm

#print axioms participation_remains_during_rest
#print axioms a_motion_grounded_role_excludes_rest
#print axioms no_same_reading_gait_and_rest
#print axioms opposite_reports_same_scope_refute_agreement
#print axioms same_person_same_trip_role_changes
#print axioms successive_roles_not_same_scope
#print axioms no_person_only_gait_classifier
end KuuOS.Madhyamaka.Ch02V16
