/- Synthetic case analysis. This does not formalize the meaning of MMK. -/
namespace Ch02V08

variable {X : Type} {G N A : X → Prop}

theorem no_candidate_of_covered_branches
    (cover : ∀ x, A x → G x ∨ N x)
    (left : ∀ x, G x → ¬ A x)
    (right : ∀ x, N x → ¬ A x) : ¬ ∃ x, A x := by
  intro hex
  obtain ⟨x, hx⟩ := hex
  cases cover x hx with
  | inl g => exact left x g hx
  | inr n => exact right x n hx

theorem exclusive_cover_allows_candidate :
    let g : Bool → Prop := fun b => b = true
    let n : Bool → Prop := fun b => b = false
    let a : Bool → Prop := fun _ => True
    (∀ b, g b ∨ n b) ∧ (∀ b, ¬ (g b ∧ n b)) ∧ (∃ b, a b) := by
  dsimp
  refine ⟨?_, ?_, ⟨true, trivial⟩⟩
  · intro b
    cases b with
    | false => exact Or.inr rfl
    | true => exact Or.inl rfl
  · intro b both
    exact Bool.noConfusion (both.1.symm.trans both.2)

theorem branch_exclusions_need_coverage :
    let g : Unit → Prop := fun _ => False
    let n : Unit → Prop := fun _ => False
    let a : Unit → Prop := fun _ => True
    (∀ x, g x → ¬ a x) ∧ (∀ x, n x → ¬ a x) ∧ (∃ x, a x) :=
  ⟨fun _ h => False.elim h, fun _ h => False.elim h, ⟨(), trivial⟩⟩

theorem ordinary_role_not_globally_excluded
    (labels : ∀ x, A x → G x) (existsAct : ∃ x, A x) :
    ¬ (∀ x, G x → ¬ A x) := by
  intro deny
  obtain ⟨x, hx⟩ := existsAct
  exact deny x (labels x hx) hx

inductive Window where
  | before | now

def Moving (w : Window) : Prop := w = .before

theorem role_not_transportable : Moving .before ∧ ¬ Moving .now :=
  ⟨rfl, fun h => Window.noConfusion h⟩

inductive Observed where
  | yes | no | unknown

def observe (access actual : Bool) : Observed :=
  if access then (if actual then .yes else .no) else .unknown

theorem unknown_agrees_with_both_truth_values :
    observe false true = .unknown ∧ observe false false = .unknown := ⟨rfl, rfl⟩

theorem unknown_does_not_force_false :
    ¬ (∀ actual, observe false actual = .unknown → actual = false) :=
  fun h => Bool.noConfusion (h true rfl)

theorem unknown_does_not_force_true :
    ¬ (∀ actual, observe false actual = .unknown → actual = true) :=
  fun h => Bool.noConfusion (h false rfl)

end Ch02V08

#print axioms Ch02V08.no_candidate_of_covered_branches
#print axioms Ch02V08.exclusive_cover_allows_candidate
#print axioms Ch02V08.branch_exclusions_need_coverage
#print axioms Ch02V08.ordinary_role_not_globally_excluded
#print axioms Ch02V08.role_not_transportable
#print axioms Ch02V08.unknown_agrees_with_both_truth_values
#print axioms Ch02V08.unknown_does_not_force_false
#print axioms Ch02V08.unknown_does_not_force_true
