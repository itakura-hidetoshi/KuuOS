namespace Ch15V8

def Stable (p : Bool → Bool) : Prop := ∀ i j, p i = p j

theorem observed_difference_refutes_stability (p : Bool → Bool)
    (i j : Bool) (hd : p i ≠ p j) : ¬ Stable p :=
  fun hs => hd (hs i j)

theorem changing_indicator_does_not_refute_distinct_invariant :
    ∃ p q : Bool → Bool, Stable p ∧ q false ≠ q true :=
  ⟨fun _ => true, id, fun _ _ => rfl, Bool.noConfusion⟩

theorem stable_on_sample_not_stable_everywhere :
    ∃ p : Nat → Bool, p 0 = p 1 ∧ p 1 ≠ p 2 :=
  ⟨fun n => n < 2, rfl, Bool.noConfusion⟩

theorem refutes_hypothesis_only_with_bridge (H : Prop) (p : Bool → Bool)
    (bridge : H → Stable p) (i j : Bool) (hd : p i ≠ p j) : ¬ H :=
  fun h => observed_difference_refutes_stability p i j hd (bridge h)

theorem stable_does_not_supply_independence :
    ∃ (p : Bool → Bool) (independent : Prop), Stable p ∧ ¬ independent :=
  ⟨fun _ => true, False, fun _ _ => rfl, id⟩

end Ch15V8
#print axioms Ch15V8.observed_difference_refutes_stability
#print axioms Ch15V8.changing_indicator_does_not_refute_distinct_invariant
#print axioms Ch15V8.stable_on_sample_not_stable_everywhere
#print axioms Ch15V8.refutes_hypothesis_only_with_bridge
#print axioms Ch15V8.stable_does_not_supply_independence
