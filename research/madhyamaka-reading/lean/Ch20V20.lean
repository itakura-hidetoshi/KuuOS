/- Ch. 20 v. 20: explicit bridges for the two causal arguments. -/
namespace MMK20V20

inductive Event where
  | source | outsider | fruit

inductive Contributes : Event → Event → Prop where
  | witnessed : Contributes .source .fruit

def SameAt {α : Type} (R : α → α → Prop) (c n f : α) : Prop :=
  R c f ↔ R n f

theorem sameBlocksUnderNoSelf {α : Type} (R : α → α → Prop)
    (noSelf : ∀ x, ¬ R x x) {c f : α} (ident : c = f) : ¬ R c f := by
  cases ident
  exact noSelf c

theorem noDependenceErasesDistinction {α : Type} (R : α → α → Prop)
    {c n f : α} (hc : ¬ R c f) (hn : ¬ R n f) : SameAt R c n f :=
  ⟨fun h => False.elim (hc h), fun h => False.elim (hn h)⟩

theorem differenceNeedsBridge {α : Type} (R : α → α → Prop)
    {c n f : α} (different : c ≠ f) (bridge : c ≠ f → ¬ R c f)
    (outsider : ¬ R n f) : SameAt R c n f :=
  noDependenceErasesDistinction R (bridge different) outsider

theorem distinctContributes : Event.source ≠ Event.fruit ∧ Contributes .source .fruit :=
  ⟨Event.noConfusion, Contributes.witnessed⟩

theorem twoDistinctInputsCanDiffer : Event.source ≠ Event.outsider ∧
    Contributes .source .fruit ∧ ¬ Contributes .outsider .fruit :=
  ⟨Event.noConfusion, Contributes.witnessed, fun h => nomatch h⟩

theorem differenceAloneDoesNotErase : ¬ SameAt Contributes .source .outsider .fruit :=
  fun h => twoDistinctInputsCanDiffer.2.2 (h.mp Contributes.witnessed)

-- Outcome availability and the recorded route measure different things.
def Available (first backup : Prop) : Prop := first ∨ backup

theorem contributionWithoutNecessity :
    Contributes .source .fruit ∧ Available False True :=
  ⟨Contributes.witnessed, Or.inr True.intro⟩

end MMK20V20

#print axioms MMK20V20.sameBlocksUnderNoSelf
#print axioms MMK20V20.noDependenceErasesDistinction
#print axioms MMK20V20.differenceNeedsBridge
#print axioms MMK20V20.distinctContributes
#print axioms MMK20V20.twoDistinctInputsCanDiffer
#print axioms MMK20V20.differenceAloneDoesNotErase
#print axioms MMK20V20.contributionWithoutNecessity
