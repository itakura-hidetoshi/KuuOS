/- Synthetic scope and coverage model; not a proof about rebirth. -/
namespace MMK.Ch21V21

inductive Mode where
  | ceased | unceased | ceasing

def Covered {X : Type} (target : X → Prop) (mode : Mode → X → Prop) : Prop :=
  ∀ x, target x → ∃ m, mode m x

def Refuted {X : Type} (target : X → Prop) (mode : Mode → X → Prop) : Prop :=
  ∀ m x, mode m x → ¬ target x

theorem covered_refuted {X : Type} {target : X → Prop} {mode : Mode → X → Prop}
    (cover : Covered target mode) (reject : Refuted target mode) : ∀ x, ¬ target x := by
  intro x hx
  obtain ⟨m, hm⟩ := cover x hx
  exact reject m x hm hx

def scopedTarget (x : Nat) : Prop := x = 3

def scopedMode : Mode → Nat → Prop
  | .ceased, x => x = 0
  | .unceased, x => x = 1
  | .ceasing, x => x = 2

theorem uncovered_survivor : Refuted scopedTarget scopedMode ∧ scopedTarget 3 := by
  constructor
  · intro m x hm ht
    change x = 3 at ht
    subst x
    cases m with
    | ceased => exact (by decide : (3 : Nat) ≠ 0) hm
    | unceased => exact (by decide : (3 : Nat) ≠ 1) hm
    | ceasing => exact (by decide : (3 : Nat) ≠ 2) hm
  · rfl

theorem cover_does_not_require_disjoint :
    Covered (fun _ : Unit => True) (fun _ _ => True) ∧
    (∃ x : Unit, (fun _ : Unit => True) x ∧ (fun _ : Unit => True) x) := by
  exact ⟨fun _ _ => ⟨Mode.ceased, trivial⟩, ⟨(), trivial, trivial⟩⟩

def Linked (a b : Nat) : Prop := b = a + 1

theorem continuity_without_token_identity : Linked 3 4 ∧ (3 : Nat) ≠ 4 := by
  unfold Linked
  decide

theorem scoped_exclusion_allows_unclassified_link {target : Nat → Prop}
    {mode : Mode → Nat → Prop} (cover : Covered target mode) (reject : Refuted target mode) :
    Linked 3 4 ∧ ¬ target 3 := by
  exact ⟨continuity_without_token_identity.1, covered_refuted cover reject 3⟩

theorem noTransferToBroaderClass :
    (∀ x : Nat, ¬ (x = 0 ∧ x = 1)) ∧ (∃ x : Nat, x = 0) := by
  constructor
  · intro x h
    exact (by decide : (0 : Nat) ≠ 1) (h.1.symm.trans h.2)
  · exact ⟨0, rfl⟩

theorem missingCover_in_model : ¬ Covered scopedTarget scopedMode := by
  intro cover
  exact covered_refuted cover uncovered_survivor.1 3 uncovered_survivor.2

#print axioms noTransferToBroaderClass
#print axioms missingCover_in_model
#print axioms covered_refuted
#print axioms uncovered_survivor
#print axioms cover_does_not_require_disjoint
#print axioms continuity_without_token_identity
#print axioms scoped_exclusion_allows_unclassified_link

end MMK.Ch21V21
