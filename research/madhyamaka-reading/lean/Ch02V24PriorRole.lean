import Lean

namespace Madhyamaka.Ch02V24

inductive Phase where
  | prior | underway | after

structure Case where
  personPresent : Phase → Prop
  goes : Phase → Prop
  role : Phase → Prop

-- These concern one fixed person and one fixed event.
def Ordinary (c : Case) : Prop :=
  c.personPresent .underway ∧ c.goes .underway ∧ c.role .underway

def PriorRequiredUse (c : Case) : Prop := Ordinary c ∧ c.role .prior

def Anchored (c : Case) : Prop := ∀ p, c.role p → c.goes p

def StableRole (c : Case) : Prop := ∀ p q, c.role p ↔ c.role q

theorem no_stable_anchored_attribution (c : Case)
    (hs : StableRole c) (ha : Anchored c) (hr : c.role .underway)
    (quiet : ¬ c.goes .prior) : False :=
  quiet (ha .prior ((hs .underway .prior).mp hr))

theorem no_prior_required_use (c : Case) (ha : Anchored c)
    (quiet : ¬ c.goes .prior) : ¬ PriorRequiredUse c :=
  fun h => quiet (ha .prior h.2)

def walking : Case where
  personPresent := fun _ => True
  goes := fun p => p = .underway
  role := fun p => p = .underway

def antecedentLabel : Case where
  personPresent := fun _ => True
  goes := fun p => p = .underway
  role := fun _ => True

theorem ordinary_with_prior_person_without_prior_role :
    Ordinary walking ∧ walking.personPresent .prior ∧
      ¬ walking.role .prior ∧ ¬ walking.goes .after := by
  refine ⟨⟨True.intro, rfl, rfl⟩, True.intro, ?_, ?_⟩
  · intro h; cases h
  · intro h; cases h

theorem stable_label_not_enough_for_motion :
    StableRole antecedentLabel ∧ Ordinary antecedentLabel ∧
      ¬ antecedentLabel.goes .prior ∧ ¬ Anchored antecedentLabel := by
  refine ⟨fun _ _ => Iff.rfl, ⟨True.intro, rfl, True.intro⟩, ?_, ?_⟩
  · intro h; cases h
  · intro ha
    have h : Phase.prior = Phase.underway := ha .prior True.intro
    cases h

theorem anchored_not_a_ban_on_ordinary_use :
    Anchored walking ∧ Ordinary walking ∧ ¬ PriorRequiredUse walking := by
  have ha : Anchored walking := fun _ h => h
  exact ⟨ha, ⟨True.intro, rfl, rfl⟩,
    no_prior_required_use walking ha (by intro h; cases h)⟩

-- Positive rest is separate from failure to observe motion.
theorem no_stable_role_with_confirmed_rest (c : Case) (rests : Phase → Prop)
    (hs : StableRole c) (ha : Anchored c) (hr : c.role .underway)
    (excludes : ∀ p, rests p → ¬ c.goes p)
    (observedRest : rests .after) : False :=
  excludes .after observedRest (ha .after ((hs .underway .after).mp hr))

end Madhyamaka.Ch02V24

#print axioms Madhyamaka.Ch02V24.no_stable_anchored_attribution
#print axioms Madhyamaka.Ch02V24.no_prior_required_use
#print axioms Madhyamaka.Ch02V24.ordinary_with_prior_person_without_prior_role
#print axioms Madhyamaka.Ch02V24.stable_label_not_enough_for_motion
#print axioms Madhyamaka.Ch02V24.anchored_not_a_ban_on_ordinary_use
#print axioms Madhyamaka.Ch02V24.no_stable_role_with_confirmed_rest
