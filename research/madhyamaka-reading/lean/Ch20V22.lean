import Mathlib

namespace KuuOS.Madhyamaka.Ch20V22

-- Synthetic distinctions. Generation means actual contribution, not standalone sufficiency.
theorem no_role_of_no_generation {G C : Prop} (role : C → G)
    (notGen : ¬ G) : ¬ C := fun h => notGen (role h)

theorem no_attribution_of_no_generation {G C A : Prop} (role : C → G)
    (attr : A → C) (notGen : ¬ G) : ¬ A :=
  fun h => notGen (role (attr h))

theorem no_effect_under_exhaustive_coverage {Cause : Type} {E : Prop}
    {G C : Cause → Prop} (coverage : E → ∃ c, C c)
    (role : ∀ c, C c → G c) (noneGen : ∀ c, ¬ G c) : ¬ E :=
  fun h => match coverage h with
  | ⟨c, hc⟩ => noneGen c (role c hc)

def generates (c : Bool) : Prop := c = true

theorem alternative_generator :
    ¬ generates false ∧ ∃ c, generates c :=
  ⟨Bool.noConfusion, ⟨true, rfl⟩⟩

-- Fruit and its observation are fixed independently of the candidate role predicate.
def fruitExists : Prop := True
def fruitObserved : Prop := True
def attributable (c : Bool) : Prop := generates c

theorem observed_fruit_not_attributed_to_every_candidate :
    fruitExists ∧ fruitObserved ∧ ¬ attributable false ∧ attributable true :=
  ⟨True.intro, True.intro, Bool.noConfusion, rfl⟩

theorem no_causes_without_coverage_allows_fruit :
    ∃ C : Bool → Prop, fruitExists ∧ (∀ c, ¬ C c) :=
  ⟨fun _ => False, True.intro, fun _ h => h⟩

theorem unobserved_generation_possible :
    ∃ G O : Prop, (O → G) ∧ G ∧ ¬ O :=
  ⟨True, False, fun _ => True.intro, True.intro, fun h => h⟩

theorem capacity_without_generation_possible :
    ∃ K G : Prop, (G → K) ∧ K ∧ ¬ G :=
  ⟨True, False, fun _ => True.intro, True.intro, fun h => h⟩

#print axioms no_role_of_no_generation
#print axioms no_attribution_of_no_generation
#print axioms no_effect_under_exhaustive_coverage
#print axioms alternative_generator
#print axioms observed_fruit_not_attributed_to_every_candidate
#print axioms no_causes_without_coverage_allows_fruit
#print axioms unobserved_generation_possible
#print axioms capacity_without_generation_possible

end KuuOS.Madhyamaka.Ch20V22
