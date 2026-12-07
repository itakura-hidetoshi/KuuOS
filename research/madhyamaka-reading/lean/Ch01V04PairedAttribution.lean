/- A synthetic finite provenance model, not a definition of Buddhist causation. -/
set_option autoImplicit false
set_option warningAsError true

namespace Madhyamaka.Ch01V04

def observed (_e : Bool) : Prop := True
def link (c e : Bool) : Prop := c = e

def Incoming (e : Bool) : Prop := ∃ c : Bool, link c e
def Outgoing (c : Bool) : Prop := ∃ e : Bool, link c e

theorem margins_do_not_identify_pair :
    observed true ∧ Incoming true ∧ Outgoing false ∧ ¬ link false true := by
  refine ⟨True.intro, ⟨true, rfl⟩, ⟨false, rfl⟩, ?_⟩
  intro h
  exact Bool.noConfusion h

structure Evidence where
  positive : Bool
  negative : Bool

def Confirmed (x : Evidence) : Prop := x.positive = true
def Refuted (x : Evidence) : Prop := x.negative = true
def Consistent (x : Evidence) : Prop := ¬ (Confirmed x ∧ Refuted x)

theorem explicit_refutation_excludes_confirmation (x : Evidence)
    (hc : Consistent x) (hn : Refuted x) : ¬ Confirmed x := by
  intro hp
  exact hc ⟨hp, hn⟩

theorem consistency_does_not_give_coverage :
    ∃ x : Evidence, Consistent x ∧ ¬ Confirmed x ∧ ¬ Refuted x := by
  have h : ¬ Confirmed ⟨false, false⟩ := by
    intro hp
    exact Bool.noConfusion hp
  refine ⟨⟨false, false⟩, fun hc => h hc.1, h, ?_⟩
  intro hn
  exact Bool.noConfusion hn

-- Evidence is scoped to the exact pair; consistency alone does not give soundness.
def RefutationSound (lookup : Bool → Bool → Evidence) : Prop :=
  ∀ c e, Refuted (lookup c e) → ¬ link c e

theorem scoped_refutation (lookup : Bool → Bool → Evidence)
    (hs : RefutationSound lookup) (c e : Bool)
    (hn : Refuted (lookup c e)) : ¬ link c e := hs c e hn

theorem consistent_but_unsound_refutation :
    ∃ lookup : Bool → Bool → Evidence,
      (∀ c e, Consistent (lookup c e)) ∧
      Refuted (lookup true true) ∧ link true true := by
  refine ⟨fun _ _ => ⟨false, true⟩, ?_, rfl, rfl⟩
  intro c e h
  exact Bool.noConfusion h.1

#print axioms margins_do_not_identify_pair
#print axioms explicit_refutation_excludes_confirmation
#print axioms consistency_does_not_give_coverage
#print axioms scoped_refutation
#print axioms consistent_but_unsound_refutation

end Madhyamaka.Ch01V04
