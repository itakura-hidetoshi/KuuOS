namespace Ch13V8Contrast

theorem forward_does_not_remove_contrast :
    ∃ P Q : Prop, (P → Q) ∧ ¬ P ∧ Q :=
  ⟨False, True, (fun _ => True.intro), (fun h => h), True.intro⟩

theorem no_counterpart_of_dependence {P Q : Prop}
    (depends : Q → P) (absent : ¬ P) : ¬ Q :=
  fun q => absent (depends q)

theorem universal_negative_with_inhabited_domain :
    ∃ S : Bool → Prop, (∀ x, ¬ S x) ∧ Nonempty Bool :=
  ⟨(fun _ => False), (fun _ h => h), ⟨true⟩⟩

theorem negative_predicate_without_positive_instance :
    ∃ S : Bool → Prop, (∀ x, ¬ S x) ∧
      (∃ x, ¬ S x) ∧ ¬ (∃ x, S x) :=
  ⟨(fun _ => False), (fun _ h => h), ⟨true, (fun h => h)⟩,
    (fun h => h.elim (fun _ hs => hs))⟩

#print axioms forward_does_not_remove_contrast
#print axioms no_counterpart_of_dependence
#print axioms universal_negative_with_inhabited_domain
#print axioms negative_predicate_without_positive_instance

end Ch13V8Contrast
