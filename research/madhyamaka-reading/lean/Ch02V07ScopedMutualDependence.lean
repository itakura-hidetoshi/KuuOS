/- Synthetic implications and evidence scopes, not an exegesis theorem. -/
namespace Ch02V07

theorem missing_going_blocks_role {G R : Prop}
    (roleNeedsGoing : R → G) (missing : ¬ G) : ¬ R :=
  fun r => missing (roleNeedsGoing r)

theorem converse_not_forced : (False → True) ∧ ¬ (True → False) :=
  ⟨fun _ => trivial, fun h => h trivial⟩

inductive Context where
  | active | resting

def Going (c : Context) : Prop := c = .active

def GoerRole (c : Context) : Prop := ∃ _ : Unit, Going c

theorem mutual_rules (c : Context) : Going c ↔ GoerRole c :=
  ⟨fun h => ⟨(), h⟩, fun ⟨_, h⟩ => h⟩

theorem mutual_rules_allow_joint_truth : Going .active ∧ GoerRole .active :=
  ⟨rfl, ⟨(), rfl⟩⟩

theorem person_and_role_differ : Nonempty Unit ∧ ¬ GoerRole .resting := by
  refine ⟨⟨()⟩, ?_⟩
  rintro ⟨_, h⟩
  cases h

-- An observation checks only the designated window.
def Observed (c : Context) : Prop := c = .resting ∧ Going c

theorem unobserved_but_going : ¬ Observed .active ∧ Going .active := by
  refine ⟨?_, rfl⟩
  rintro ⟨h, _⟩
  cases h

-- The rules agree with both assignments; they select neither as actual.
def Reciprocal (g r : Bool) : Prop := g = r ∧ r = g

theorem reciprocal_rules_do_not_fix_state :
    Reciprocal true true ∧ Reciprocal false false :=
  ⟨⟨rfl, rfl⟩, ⟨rfl, rfl⟩⟩

theorem neither_truth_nor_falsity_from_reciprocal_rules :
    (¬ ∀ g r, Reciprocal g r → r = true) ∧
    (¬ ∀ g r, Reciprocal g r → r = false) := by
  constructor
  · intro h
    have bad := h false false reciprocal_rules_do_not_fix_state.2
    cases bad
  · intro h
    have bad := h true true reciprocal_rules_do_not_fix_state.1
    cases bad

def swapStatus (p : Bool × Bool) : Bool × Bool := (p.2, p.1)

theorem reciprocal_iff_fixed (g r : Bool) :
    Reciprocal g r ↔ swapStatus (g, r) = (g, r) := by
  constructor
  · intro h
    exact Prod.ext h.2 h.1
  · intro h
    exact ⟨congrArg Prod.snd h, congrArg Prod.fst h⟩

theorem anchor_determines_pair {g r z : Bool}
    (rules : Reciprocal g r) (validAnchor : g = z) : (g, r) = (z, z) :=
  Prod.ext validAnchor (rules.2.trans validAnchor)

#print axioms missing_going_blocks_role
#print axioms converse_not_forced
#print axioms mutual_rules
#print axioms mutual_rules_allow_joint_truth
#print axioms person_and_role_differ
#print axioms unobserved_but_going
#print axioms reciprocal_rules_do_not_fix_state
#print axioms neither_truth_nor_falsity_from_reciprocal_rules

#print axioms reciprocal_iff_fixed
#print axioms anchor_determines_pair

end Ch02V07
