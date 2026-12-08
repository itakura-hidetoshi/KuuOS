/- Synthetic role/occurrence counting; not an exegesis theorem. -/
namespace Ch02V10

structure RolePair (Event : Type) where
  establishes : Event
  attributed : Event

def sameStep : RolePair Unit := ⟨(), ()⟩

theorem distinct_role_slots_can_share_step :
    (true : Bool) ≠ false ∧ sameStep.establishes = sameStep.attributed :=
  ⟨fun h => Bool.noConfusion h, rfl⟩

theorem separation_from_incompatible_event_predicates {Event : Type}
    (x : RolePair Event) (P Q : Event → Prop)
    (p : P x.establishes) (q : Q x.attributed)
    (incompatible : ∀ e, P e → Q e → False) :
    x.establishes ≠ x.attributed :=
  fun h => incompatible x.attributed (h ▸ p) q

theorem no_separation_from_two_predicates_alone :
    ∃ x : RolePair Unit, (fun _ : Unit => True) x.establishes ∧
      (fun y : Unit => y = ()) x.attributed ∧
      x.establishes = x.attributed :=
  ⟨sameStep, trivial, rfl, rfl⟩

def distinctSteps : RolePair Bool := ⟨false, true⟩

def supportSource (_ : Bool) : Unit := ()

theorem distinct_steps_do_not_force_distinct_sources :
    distinctSteps.establishes ≠ distinctSteps.attributed ∧
    supportSource distinctSteps.establishes = supportSource distinctSteps.attributed :=
  ⟨fun h => Bool.noConfusion h, rfl⟩

theorem two_evidence_labels_need_not_be_independent :
    ∃ source : Bool → Unit, (true : Bool) ≠ false ∧ source true = source false :=
  ⟨supportSource, fun h => Bool.noConfusion h, rfl⟩

theorem strict_precedence_separates_events {Event : Type}
    (x : RolePair Event) (time : Event → Nat)
    (before : time x.establishes < time x.attributed) :
    x.establishes ≠ x.attributed := by
  intro same
  exact Nat.lt_irrefl _ (same ▸ before)

theorem two_occurrences_with_one_actor_are_consistent :
    ∃ x : RolePair Bool, ∃ actor : Bool → Unit,
      x.establishes ≠ x.attributed ∧ actor x.establishes = actor x.attributed :=
  ⟨distinctSteps, supportSource, fun h => Bool.noConfusion h, rfl⟩

end Ch02V10

#print axioms Ch02V10.distinct_role_slots_can_share_step
#print axioms Ch02V10.separation_from_incompatible_event_predicates
#print axioms Ch02V10.no_separation_from_two_predicates_alone
#print axioms Ch02V10.distinct_steps_do_not_force_distinct_sources
#print axioms Ch02V10.two_evidence_labels_need_not_be_independent
#print axioms Ch02V10.strict_precedence_separates_events
#print axioms Ch02V10.two_occurrences_with_one_actor_are_consistent
