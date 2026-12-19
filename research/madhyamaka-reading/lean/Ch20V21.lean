/- Ch. 20 v. 21: presence, new appearance and attribution. -/
namespace MMK20V21

def NewAt {C : Type} (Present : C → Prop) (before after : C) : Prop :=
  ¬ Present before ∧ Present after

theorem alreadyPresentNotNew {C : Type} {P : C → Prop} {a b : C}
    (before : P a) : ¬ NewAt P a b := fun h => h.1 before

theorem uniformlyAbsentNotNew {C : Type} {P : C → Prop} {a b : C}
    (absent : ∀ c, ¬ P c) : ¬ NewAt P a b := fun h => absent b h.2

theorem uniformPresenceNotNew {C : Type} {P : C → Prop} {a b : C}
    (present : ∀ c, P c) : ¬ NewAt P a b := alreadyPresentNotNew (present a)

def Mirror (condition : Bool) : Prop := condition = true

theorem conditionalAppearance : NewAt Mirror false true :=
  ⟨Bool.noConfusion, rfl⟩

theorem localAbsenceNotUniform : ¬ Mirror false ∧ ¬ (∀ c, ¬ Mirror c) :=
  ⟨conditionalAppearance.1, fun h => h true conditionalAppearance.2⟩

-- Attribution is a separate judgment, not the fact of a transition.
def Attribution (_ _ : Bool) : Prop := False

theorem appearanceNotAttribution : NewAt Mirror false true ∧ ¬ Attribution false true :=
  ⟨conditionalAppearance, fun h => h⟩

-- Quantification over a restricted class does not settle a wider class.
def Restricted (c : Bool) : Prop := c = false

theorem restrictedAbsenceWithWiderAppearance :
    (∀ c, Restricted c → ¬ Mirror c) ∧ NewAt Mirror false true := by
  refine ⟨?_, conditionalAppearance⟩
  intro c hc
  change c = false at hc
  cases hc
  exact conditionalAppearance.1

end MMK20V21

#print axioms MMK20V21.alreadyPresentNotNew
#print axioms MMK20V21.uniformlyAbsentNotNew
#print axioms MMK20V21.uniformPresenceNotNew
#print axioms MMK20V21.conditionalAppearance
#print axioms MMK20V21.localAbsenceNotUniform
#print axioms MMK20V21.appearanceNotAttribution
#print axioms MMK20V21.restrictedAbsenceWithWiderAppearance
