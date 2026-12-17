/- Synthetic scope model, not a proof of the verse. -/
namespace Madhyamaka.Ch17V21

structure State where
  intrinsicArises : Prop
  intrinsicCeases : Prop
  contingentArises : Prop
  contingentCeases : Prop
  permanent : Prop

abbrev Coherent (s : State) := s.intrinsicCeases → s.intrinsicArises

theorem nonarising_blocks_intrinsic_cessation (s : State)
    (rule : Coherent s) (h : ¬ s.intrinsicArises) : ¬ s.intrinsicCeases :=
  fun hc => h (rule hc)

def sample : State := ⟨False, False, True, True, False⟩

theorem scoped_noncessation_not_permanence :
    Coherent sample ∧ ¬ sample.intrinsicCeases ∧ ¬ sample.permanent :=
  ⟨fun h => h, id, id⟩

theorem compatible_with_conventional_change :
    sample.contingentArises ∧ sample.contingentCeases ∧ ¬ sample.intrinsicArises :=
  ⟨True.intro, True.intro, id⟩

def fruit (conditions moment : Bool) : Bool := conditions && moment

theorem joint_conditions_give_fruit : fruit true true = true := rfl

theorem time_only_insufficient : fruit false true = false := rfl

theorem conditions_alone_insufficient : fruit true false = false := rfl

def permanentSample : State := ⟨False, False, False, False, True⟩

theorem same_negations_distinct_permanence :
    (¬ sample.intrinsicArises ∧ ¬ sample.intrinsicCeases ∧ ¬ sample.permanent) ∧
    (¬ permanentSample.intrinsicArises ∧ ¬ permanentSample.intrinsicCeases ∧
      permanentSample.permanent) := ⟨⟨id, id, id⟩, ⟨id, id, True.intro⟩⟩

def attributed (conditions moment originLink : Bool) : Bool :=
  fruit conditions moment && originLink

theorem occurrence_not_attribution :
    fruit true true = true ∧ attributed true true false = false := ⟨rfl, rfl⟩

#print axioms same_negations_distinct_permanence
#print axioms occurrence_not_attribution
#print axioms nonarising_blocks_intrinsic_cessation
#print axioms scoped_noncessation_not_permanence
#print axioms compatible_with_conventional_change
#print axioms joint_conditions_give_fruit
#print axioms time_only_insufficient
#print axioms conditions_alone_insufficient

end Madhyamaka.Ch17V21
