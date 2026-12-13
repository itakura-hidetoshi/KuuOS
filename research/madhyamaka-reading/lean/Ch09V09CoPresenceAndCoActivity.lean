/- MMK 9.9. Synthetic co-presence and joint activity, not a proof of the text. -/
namespace Madhyamaka.Ch09V09

inductive Role where | see | hear | feel

structure Frame where
  present : Role → Prop
  active : Role → Prop
  bearer : Role → Nat

abbrev Joint (x : Frame) (a b : Role) : Prop := x.active a ∧ x.active b
abbrev IndividuallyPossible (allowed : Frame → Prop) (r : Role) : Prop :=
  ∃ x, allowed x ∧ x.active r
abbrev JointlyPossible (allowed : Frame → Prop) (a b : Role) : Prop :=
  ∃ x, allowed x ∧ Joint x a b

def separated : Role → Nat
  | .see => 0
  | .hear => 1
  | .feel => 2

def seeOnly : Role → Prop
  | .see => True
  | .hear => False
  | .feel => False

def hearOnly : Role → Prop
  | .see => False
  | .hear => True
  | .feel => False

def both : Role → Prop
  | .see => True
  | .hear => True
  | .feel => False

def separateSee : Frame := ⟨fun _ => True, seeOnly, separated⟩
def separateHear : Frame := ⟨fun _ => True, hearOnly, separated⟩
def unitedBoth : Frame := ⟨fun _ => True, both, fun _ => 7⟩

theorem distinct_bearers_can_be_present_without_joint_activity :
    separateSee.bearer .see ≠ separateSee.bearer .hear ∧
    separateSee.present .see ∧ separateSee.present .hear ∧
    separateSee.active .see ∧ ¬ Joint separateSee .see .hear := by
  exact ⟨by change 0 ≠ 1; decide, True.intro, True.intro, True.intro, fun h => h.2⟩

def oneSlot (x : Frame) : Prop := x = separateSee ∨ x = separateHear

theorem separate_possibilities_do_not_glue_under_one_slot :
    IndividuallyPossible oneSlot .see ∧ IndividuallyPossible oneSlot .hear ∧
    ¬ JointlyPossible oneSlot .see .hear := by
  refine ⟨⟨separateSee, Or.inl rfl, True.intro⟩,
    ⟨separateHear, Or.inr rfl, True.intro⟩, ?_⟩
  rintro ⟨x, hx, h⟩
  rcases hx with hsee | hhear
  · subst x; exact h.2
  · subst x; exact h.1

theorem joint_option_is_not_current_occurrence :
    JointlyPossible (fun _ => True) .see .hear ∧
    (True ∧ ¬ Joint separateSee .see .hear) :=
  ⟨⟨unitedBoth, True.intro, True.intro, True.intro⟩, True.intro, fun h => h.2⟩

theorem joint_activity_can_have_one_bearer_and_omit_third :
    Joint unitedBoth .see .hear ∧ unitedBoth.bearer .see = unitedBoth.bearer .hear ∧
    ¬ unitedBoth.active .feel :=
  ⟨⟨True.intro, True.intro⟩, rfl, fun h => h⟩

theorem joint_witness_from_explicit_combination
    {allowed : Frame → Prop} {a b : Role}
    (merge : Frame → Frame → Frame)
    (closed : ∀ x y, allowed x → allowed y → allowed (merge x y))
    (keepsLeft : ∀ x y, x.active a → (merge x y).active a)
    (keepsRight : ∀ x y, y.active b → (merge x y).active b)
    (pa : IndividuallyPossible allowed a) (pb : IndividuallyPossible allowed b) :
    JointlyPossible allowed a b := by
  obtain ⟨x, hx, ha⟩ := pa
  obtain ⟨y, hy, hb⟩ := pb
  exact ⟨merge x y, closed x y hx hy, keepsLeft x y ha, keepsRight x y hb⟩

theorem distinct_role_names_only_give_distinct_bearers_with_a_bridge
    (f : Role → Nat) (injective : ∀ {a b}, f a = f b → a = b) :
    f .see ≠ f .hear ∧ f .hear ≠ f .feel ∧ f .see ≠ f .feel :=
  ⟨fun h => Role.noConfusion (injective h), fun h => Role.noConfusion (injective h),
    fun h => Role.noConfusion (injective h)⟩

def knownInactive (observation : Option Bool) : Prop := observation = some false

theorem lack_of_observation_is_not_negative_evidence :
    ¬ knownInactive none ∧ knownInactive (some false) :=
  ⟨by change (none : Option Bool) ≠ some false; decide, rfl⟩

def distinctAt (t : Bool) : Frame :=
  ⟨if t then hearOnly else seeOnly, fun _ => False, separated⟩

theorem separate_identifiers_do_not_ensure_co_presence :
    (∀ t, (distinctAt t).bearer .see ≠ (distinctAt t).bearer .hear) ∧
    (distinctAt false).present .see ∧ (distinctAt true).present .hear ∧
    ¬ (∃ t, (distinctAt t).present .see ∧ (distinctAt t).present .hear) := by
  refine ⟨fun _ => by change 0 ≠ 1; decide, True.intro, True.intro, ?_⟩
  rintro ⟨t, hs, hh⟩
  cases t
  · exact hh
  · exact hs

def idle : Frame := ⟨fun _ => True, fun _ => False, fun _ => 7⟩
def twoCases (x : Frame) : Prop := x = idle ∨ x = unitedBoth

theorem co_presence_and_joint_option_still_allow_idle_case :
    twoCases idle ∧ idle.present .see ∧ idle.present .hear ∧
    JointlyPossible twoCases .see .hear ∧
    ¬ (∀ x, twoCases x → Joint x .see .hear) := by
  exact ⟨Or.inl rfl, True.intro, True.intro,
    ⟨unitedBoth, Or.inr rfl, True.intro, True.intro⟩,
    fun all => (all idle (Or.inl rfl)).1⟩

end Madhyamaka.Ch09V09

#print axioms Madhyamaka.Ch09V09.distinct_bearers_can_be_present_without_joint_activity
#print axioms Madhyamaka.Ch09V09.separate_possibilities_do_not_glue_under_one_slot
#print axioms Madhyamaka.Ch09V09.joint_option_is_not_current_occurrence
#print axioms Madhyamaka.Ch09V09.joint_activity_can_have_one_bearer_and_omit_third
#print axioms Madhyamaka.Ch09V09.joint_witness_from_explicit_combination
#print axioms Madhyamaka.Ch09V09.distinct_role_names_only_give_distinct_bearers_with_a_bridge
#print axioms Madhyamaka.Ch09V09.lack_of_observation_is_not_negative_evidence
#print axioms Madhyamaka.Ch09V09.separate_identifiers_do_not_ensure_co_presence
#print axioms Madhyamaka.Ch09V09.co_presence_and_joint_option_still_allow_idle_case
