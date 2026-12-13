/- Synthetic scope model only; not a proof of MMK 10.1 or a combustion model. -/
namespace Ch10V01

inductive Role where
  | acting | actedOn

theorem distinct_roles_may_share_bearer :
    ∃ b : Role → Unit, Role.acting ≠ Role.actedOn ∧
      b .acting = b .actedOn := by
  exact ⟨fun _ => (), (by intro h; cases h), rfl⟩

theorem role_separation_requires_local_contract {A : Type}
    (bearer : Role → A) (injectiveRoles : ∀ x y, bearer x = bearer y → x = y) :
    bearer .acting ≠ bearer .actedOn := by
  intro h
  have bad := injectiveRoles .acting .actedOn h
  cases bad

def Separable {W : Type} (F I : W → Prop) : Prop := ∃ w, F w ∧ ¬ I w

theorem distinct_with_bridge {W A : Type} (F I : W → Prop) (f i : A)
    (hne : f ≠ i) (bridge : f ≠ i → Separable F I) : Separable F I :=
  bridge hne

theorem necessity_excludes_separability {W : Type} (F I : W → Prop)
    (requires : ∀ w, F w → I w) : ¬ Separable F I := by
  rintro ⟨w, hf, hn⟩
  exact hn (requires w hf)

inductive Trial where
  | vacant | materialOnly | active

def activity (w : Trial) : Prop := w = .active

def support (w : Trial) : Prop := w = .materialOnly ∨ w = .active

theorem distinct_ids_can_be_inseparable :
    ∃ f i : Bool, f ≠ i ∧ activity .active ∧ ¬ Separable activity support := by
  refine ⟨true, false, (by intro h; cases h), rfl, ?_⟩
  exact necessity_excludes_separability activity support (fun _ hf => Or.inr hf)

theorem a_local_feature_does_not_remove_dependence :
    (∃ w, activity w ∧ support w) ∧ ¬ Separable activity support := by
  exact ⟨⟨.active, rfl, Or.inr rfl⟩,
    necessity_excludes_separability activity support (fun _ hf => Or.inr hf)⟩

theorem alternative_support_can_replace_particular_support :
    ∃ (occur first second : Bool → Prop) (w : Bool),
      (∀ v, occur v → first v ∨ second v) ∧
      occur w ∧ ¬ first w ∧ second w := by
  exact ⟨fun _ => True, fun v => v = false, fun v => v = true, true,
    (fun v _ => Bool.rec (Or.inl rfl) (Or.inr rfl) v),
    True.intro, (by intro h; cases h), rfl⟩

structure Speech where
  mentioned : Bool
  assumedForArgument : Bool
  acceptedInContext : Bool
  endorsesIntrinsicStatus : Bool

theorem discussion_without_intrinsic_endorsement :
    ∃ s : Speech, s.mentioned = true ∧ s.assumedForArgument = true ∧
      s.acceptedInContext = false ∧ s.endorsesIntrinsicStatus = false :=
  ⟨⟨true, true, false, false⟩, rfl, rfl, rfl, rfl⟩

theorem conventional_acceptance_without_intrinsic_endorsement :
    ∃ s : Speech, s.acceptedInContext = true ∧ s.endorsesIntrinsicStatus = false :=
  ⟨⟨true, false, true, false⟩, rfl, rfl⟩

theorem nonacceptance_does_not_refute_occurrence :
    ∃ s : Speech, s.acceptedInContext = false ∧ activity .active :=
  ⟨⟨true, false, false, false⟩, rfl, rfl⟩

end Ch10V01

#print axioms Ch10V01.distinct_roles_may_share_bearer
#print axioms Ch10V01.role_separation_requires_local_contract
#print axioms Ch10V01.distinct_with_bridge
#print axioms Ch10V01.necessity_excludes_separability
#print axioms Ch10V01.distinct_ids_can_be_inseparable
#print axioms Ch10V01.a_local_feature_does_not_remove_dependence
#print axioms Ch10V01.alternative_support_can_replace_particular_support
#print axioms Ch10V01.discussion_without_intrinsic_endorsement
#print axioms Ch10V01.conventional_acceptance_without_intrinsic_endorsement
#print axioms Ch10V01.nonacceptance_does_not_refute_occurrence
