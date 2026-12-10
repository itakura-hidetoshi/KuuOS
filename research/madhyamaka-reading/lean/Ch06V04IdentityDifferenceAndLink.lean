namespace Madhyamaka.Ch06V04

-- A scoped irreflexivity condition, not a restriction on all relations.
theorem no_join_on_identity {A : Type} {J : A → A → Prop}
    (offDiagonal : ∀ a b, J a b → a ≠ b) {a b : A} (eq : a = b) : ¬ J a b :=
  fun h => offDiagonal a b h eq

theorem self_relation_example : (fun a b : Bool => a = b) false false := rfl

-- The endpoints do not change; a separate gate controls their linkage.
def Linked (gate a b : Bool) : Prop := gate = true ∧ a ≠ b

theorem distinct_before_without_link :
    (false : Bool) ≠ true ∧ ¬ Linked false false true := by
  constructor
  · intro h; cases h
  · intro h; cases h.1

theorem distinct_after_with_link :
    (false : Bool) ≠ true ∧ Linked true false true := by
  have h : (false : Bool) ≠ true := by intro e; cases e
  exact ⟨h, rfl, h⟩

def NeededOn {W : Type} (scope role link : W → Prop) : Prop :=
  ∀ w, scope w → role w → link w

theorem scoped_counterexample {W : Type} {scope role link : W → Prop}
    {w : W} (hs : scope w) (hr : role w) (hn : ¬ link w) :
    ¬ NeededOn scope role link := fun need => hn (need w hs hr)

theorem outside_scope_does_not_refute :
    NeededOn (fun w : Bool => w = true) (fun _ => True) (fun w => w = true) ∧
    (True ∧ ¬ ((false : Bool) = true)) := by
  constructor
  · intro w hw _; exact hw
  · exact ⟨True.intro, fun h => by cases h⟩

#print axioms no_join_on_identity
#print axioms self_relation_example
#print axioms distinct_before_without_link
#print axioms distinct_after_with_link
#print axioms scoped_counterexample
#print axioms outside_scope_does_not_refute

end Madhyamaka.Ch06V04
