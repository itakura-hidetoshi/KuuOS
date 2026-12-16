namespace MMK16V10

def Neither (add remove : Prop) : Prop := ¬ add ∧ ¬ remove

theorem reject_either {a b : Prop} (h : Neither a b) : ¬ (a ∨ b) := by
  intro hab
  exact hab.elim h.1 h.2

theorem no_operation_does_not_force_equal_roles :
    ∃ a b : Prop, ∃ x y : Bool, Neither a b ∧ x ≠ y := by
  exact ⟨False, False, true, false, ⟨id, id⟩, by decide⟩

theorem neither_does_not_force_distinct_roles :
    ∃ a b : Prop, ∃ x y : Bool, Neither a b ∧ x = y := by
  exact ⟨False, False, true, true, ⟨id, id⟩, rfl⟩

theorem reject_distinct_via_bridge {a b : Prop} {x y : Bool}
    (h : Neither a b) (bridge : x ≠ y → a ∨ b) : ¬ (x ≠ y) :=
  fun hd => reject_either h (bridge hd)

#print axioms reject_either
#print axioms no_operation_does_not_force_equal_roles
#print axioms neither_does_not_force_distinct_roles
#print axioms reject_distinct_via_bridge

/- The propositions are denied in the model, not merely unobserved.
   The bridge is hypothetical and does not interpret intrinsic entities. -/
inductive Role | reported | corrected
inductive Context | initial | later
inductive Operation | add | remove
inductive Evidence | unknown | supported | refuted
structure Warrant where
  role : Role
  scope : Context
  subject : Nat
  evidence : Evidence

def Admissible (w : Warrant) (r : Role) (c : Context) (s : Nat) : Prop :=
  w.role = r ∧ w.scope = c ∧ w.subject = s ∧ w.evidence = .supported

def NeitherOperation (enabled : Operation → Prop) : Prop :=
  Neither (enabled .add) (enabled .remove)

theorem same_subject_distinct_roles :
    NeitherOperation (fun _ => False) ∧
    Admissible ⟨.reported, .initial, 7, .supported⟩ .reported .initial 7 ∧
    Admissible ⟨.corrected, .later, 7, .supported⟩ .corrected .later 7 ∧
    Role.reported ≠ Role.corrected := by
  refine ⟨⟨id, id⟩, ⟨rfl, rfl, rfl, rfl⟩, ⟨rfl, rfl, rfl, rfl⟩, ?_⟩
  intro h
  cases h

theorem unknown_neither_supported_nor_refuted (r : Role) (c : Context) (s : Nat) :
    ¬ Admissible ⟨r, c, s, .unknown⟩ r c s ∧ Evidence.unknown ≠ .refuted := by
  constructor
  · intro h
    cases h.2.2.2
  · intro h
    cases h

#print axioms same_subject_distinct_roles
#print axioms unknown_neither_supported_nor_refuted

end MMK16V10
