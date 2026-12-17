namespace MMK18V06

inductive Aim where
  | discourageDenial
  | loosenFixation
  | relinquishBoth
  | conventionalName
  | withoutAnnihilation

inductive Wording where
  | self
  | nonself
  | neither

noncomputable def expected (a : Aim) : Wording :=
  Aim.rec Wording.self Wording.nonself Wording.neither Wording.self Wording.nonself a

def Fits (a : Aim) (w : Wording) : Prop := expected a = w

structure Occasion where
  aim : Aim
  wording : Wording
  intrinsicSelf : Prop
  intrinsicNonself : Prop
  thirdSubstrate : Prop

def appropriate (o : Occasion) : Prop :=
  Fits o.aim o.wording

theorem same_wording_can_fail_after_transfer :
    ∃ a b : Occasion, a.wording = b.wording ∧ appropriate a ∧ ¬ appropriate b :=
  ⟨⟨.discourageDenial, .self, False, False, False⟩,
   ⟨.loosenFixation, .self, False, False, False⟩, rfl, rfl, fun h => Wording.noConfusion h⟩

theorem different_wordings_need_not_change_commitments :
    ∃ a b : Occasion, a.wording ≠ b.wording ∧ appropriate a ∧ appropriate b ∧
      a.intrinsicSelf = b.intrinsicSelf ∧ a.intrinsicNonself = b.intrinsicNonself := by
  refine ⟨⟨.discourageDenial, .self, False, False, False⟩,
    ⟨.loosenFixation, .nonself, False, False, False⟩, ?_, rfl, rfl, rfl, rfl⟩
  intro h
  cases h

theorem self_wording_does_not_force_intrinsic_self :
    ∃ o : Occasion, o.wording = .self ∧ appropriate o ∧ ¬ o.intrinsicSelf :=
  ⟨⟨.discourageDenial, .self, False, False, False⟩, rfl, rfl, id⟩

theorem nonself_wording_does_not_force_intrinsic_nonself :
    ∃ o : Occasion, o.wording = .nonself ∧ appropriate o ∧ ¬ o.intrinsicNonself :=
  ⟨⟨.loosenFixation, .nonself, False, False, False⟩, rfl, rfl, id⟩

theorem neither_wording_does_not_force_a_third_substrate :
    ∃ o : Occasion, o.wording = .neither ∧ appropriate o ∧ ¬ o.thirdSubstrate :=
  ⟨⟨.relinquishBoth, .neither, False, False, False⟩, rfl, rfl, id⟩

theorem same_wording_fits_distinct_aims :
    ∃ a b : Occasion, a.aim ≠ b.aim ∧ a.wording = b.wording ∧
      appropriate a ∧ appropriate b := by
  refine ⟨⟨.discourageDenial, .self, False, False, False⟩,
    ⟨.conventionalName, .self, False, False, False⟩, ?_, rfl, rfl, rfl⟩
  intro h
  cases h

/-- A genuinely identical assertion and its negation conflict even across distinct aims. -/
theorem matched_assertion_and_denial_conflict (a b : Occasion)
    (sameClaim : a.intrinsicSelf = b.intrinsicSelf)
    (affirmed : a.intrinsicSelf) (denied : ¬ b.intrinsicSelf) : False :=
  denied (sameClaim ▸ affirmed)

structure Report where
  occasion : Occasion
  speaker : Nat
  effectObserved : Prop

theorem same_fit_and_wording_allow_different_effects :
    ∃ a b : Report, a.occasion = b.occasion ∧ appropriate a.occasion ∧
      a.effectObserved ∧ ¬ b.effectObserved := by
  let o : Occasion := ⟨.conventionalName, .self, False, False, False⟩
  exact ⟨⟨o, 0, True⟩, ⟨o, 0, False⟩, rfl, rfl, True.intro, id⟩

theorem same_effect_and_wording_do_not_identify_speaker :
    ∃ a b : Report, a.occasion = b.occasion ∧
      a.effectObserved ∧ b.effectObserved ∧ a.speaker ≠ b.speaker := by
  let o : Occasion := ⟨.conventionalName, .self, False, False, False⟩
  exact ⟨⟨o, 0, True⟩, ⟨o, 1, True⟩, rfl, True.intro, True.intro, Nat.noConfusion⟩

theorem fitting_effective_wording_need_not_entail_intrinsic_self :
    ∃ r : Report, appropriate r.occasion ∧ r.occasion.wording = .self ∧
      r.effectObserved ∧ ¬ r.occasion.intrinsicSelf :=
  ⟨⟨⟨.conventionalName, .self, False, False, False⟩, 0, True⟩, rfl, rfl, True.intro, id⟩

theorem fit_does_not_check_both_commitment_flags :
    ∃ o : Occasion, appropriate o ∧ o.intrinsicSelf ∧ o.intrinsicNonself :=
  ⟨⟨.conventionalName, .self, True, True, False⟩, rfl, True.intro, True.intro⟩

theorem intrinsic_self_under_explicit_bridge (o : Occasion)
    (fit : appropriate o) (word : o.wording = .self)
    (bridge : appropriate o → o.wording = .self → o.intrinsicSelf) :
    o.intrinsicSelf := bridge fit word

#print axioms fit_does_not_check_both_commitment_flags
#print axioms intrinsic_self_under_explicit_bridge
#print axioms same_fit_and_wording_allow_different_effects
#print axioms same_effect_and_wording_do_not_identify_speaker
#print axioms fitting_effective_wording_need_not_entail_intrinsic_self
#print axioms same_wording_can_fail_after_transfer
#print axioms different_wordings_need_not_change_commitments
#print axioms self_wording_does_not_force_intrinsic_self
#print axioms nonself_wording_does_not_force_intrinsic_nonself
#print axioms neither_wording_does_not_force_a_third_substrate
#print axioms same_wording_fits_distinct_aims
#print axioms matched_assertion_and_denial_conflict
end MMK18V06
