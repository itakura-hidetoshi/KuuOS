/- Synthetic scope model for T1564 Ch. 7 v. 13, not a proof of MMK. -/
namespace Madhyamaka.Ch07V13

inductive Role where
  | self | other
  deriving DecidableEq

def Both (e : Role → Prop) : Prop := e .self ∧ e .other

def Bridge (fromEff toEff : Role → Prop) : Prop :=
  ∀ r, fromEff r → toEff r

theorem transfer_both {source target : Role → Prop}
    (h : Bridge source target) (hs : Both source) : Both target :=
  ⟨h .self hs.1, h .other hs.2⟩

theorem missing_self_refutes_bundle {source target : Role → Prop}
    (h : Bridge source target) (hn : ¬ target .self) : ¬ Both source :=
  fun hs => hn (h .self hs.1)

def performsBoth (_ : Role) : Prop := True
def performsOther (r : Role) : Prop := r = .other

theorem other_bridge_does_not_give_self :
    (performsBoth .other → performsOther .other) ∧ Both performsBoth ∧
    ¬ Both performsOther := by
  refine ⟨fun _ => rfl, ⟨True.intro, True.intro⟩, ?_⟩
  intro h
  have bad : Role.self = Role.other := h.1
  cases bad

theorem forward_bridge_not_reversible :
    Bridge performsOther performsBoth ∧ ¬ Bridge performsBoth performsOther := by
  refine ⟨fun _ _ => True.intro, ?_⟩
  intro h
  have bad : Role.self = Role.other := h .self True.intro
  cases bad

def Opp (x y : Bool) : Prop := x ≠ y

theorem symmetric_opposition_not_effect_bridge :
    (∀ x y, Opp x y → Opp y x) ∧ Opp true false ∧
    Both performsBoth ∧ ¬ Both performsOther := by
  refine ⟨fun _ _ h e => h e.symm, by unfold Opp; decide, ?_⟩
  exact other_bridge_does_not_give_self.2

-- One blocked diagonal case does not refute the source's other action.
theorem blocked_self_keeps_other :
    ¬ performsOther .self ∧ performsOther .other := by
  unfold performsOther
  decide

-- Apply the proposed reason schema to both orientations; not from Opp alone.
def ExplainsBoth (effect : Bool → Role → Prop) : Prop :=
  ∀ a b, Opp a b → Both (effect a)

theorem same_reason_applies_to_the_reversed_pair {effect : Bool → Role → Prop}
    (rule : ExplainsBoth effect) {a b : Bool} (h : Opp a b) : Both (effect b) :=
  rule b a (fun e => h e.symm)

theorem absent_reversed_self_refutes_the_reason {effect : Bool → Role → Prop}
    {a b : Bool} (h : Opp a b) (hn : ¬ effect b .self) : ¬ ExplainsBoth effect :=
  fun rule => hn (same_reason_applies_to_the_reversed_pair rule h).1

-- The same dark state allows different histories of attributed covering.
structure Snapshot where
  dark : Bool
  attributedSelfCover : Bool

theorem darkness_state_does_not_identify_cover :
    ∃ a b : Snapshot, a.dark = b.dark ∧ a.attributedSelfCover ≠ b.attributedSelfCover :=
  ⟨⟨true, true⟩, ⟨true, false⟩, rfl, by decide⟩

-- A bundled implication can hold vacuously while the diagonal still holds.
def performsSelf (r : Role) : Prop := r = .self

theorem bundle_bridge_does_not_refute_self :
    (Both performsSelf → Both performsOther) ∧ performsSelf .self ∧
    ¬ performsOther .self := by
  refine ⟨?_, rfl, ?_⟩
  · intro h
    have bad : Role.other = Role.self := h.2
    cases bad
  · exact blocked_self_keeps_other.1

#print axioms transfer_both
#print axioms missing_self_refutes_bundle
#print axioms other_bridge_does_not_give_self
#print axioms forward_bridge_not_reversible
#print axioms symmetric_opposition_not_effect_bridge
#print axioms blocked_self_keeps_other

#print axioms same_reason_applies_to_the_reversed_pair
#print axioms absent_reversed_self_refutes_the_reason
#print axioms darkness_state_does_not_identify_cover

#print axioms bundle_bridge_does_not_refute_self

end Madhyamaka.Ch07V13
