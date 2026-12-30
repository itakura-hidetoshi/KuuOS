import Lean
#eval Lean.versionString
namespace Madhyamaka.Ch24V35

structure Model where
  med : Bool → Bool
  out : Bool → Bool → Bool

def total (M : Model) (a : Bool) := M.out a (M.med a)
def Direct (M : Model) := M.out false (M.med false) ≠ M.out true (M.med false)
def Indirect (M : Model) := M.out true (M.med false) ≠ M.out true (M.med true)
def Effect (M : Model) := total M false ≠ total M true
def DirectFree (M : Model) := ∀ m, M.out false m = M.out true m
def MedFree (M : Model) := ∀ a, M.out a false = M.out a true
def SameTrace (M N : Model) := ∀ a, M.med a = N.med a ∧ total M a = total N a
def Necessary (M : Model) := total M false = false
def Sufficient (M : Model) := total M true = true

theorem chain_no_effect (M : Model) (hd : ¬ Direct M) (hi : ¬ Indirect M) : ¬ Effect M := by
  unfold Direct at hd
  unfold Indirect at hi
  unfold Effect total
  exact fun he => he ((Classical.byContradiction hd).trans (Classical.byContradiction hi))

theorem effect_has_component (M : Model) (h : Effect M) : Direct M ∨ Indirect M := by
  classical
  by_cases hd : Direct M
  · exact Or.inl hd
  · by_cases hi : Indirect M
    · exact Or.inr hi
    · exact False.elim (chain_no_effect M hd hi h)

theorem direct_only_effect (M : Model) (hd : Direct M) (hi : ¬ Indirect M) : Effect M := by
  unfold Direct at hd
  unfold Indirect at hi
  unfold Effect total
  intro h
  exact hd (h.trans (Classical.byContradiction hi).symm)

theorem mediated_only_effect (M : Model) (hd : ¬ Direct M) (hi : Indirect M) : Effect M := by
  unfold Direct at hd
  unfold Indirect at hi
  unfold Effect total
  intro h
  exact hi ((Classical.byContradiction hd).symm.trans h)

theorem direct_free_component (M : Model) (h : DirectFree M) : ¬ Direct M :=
  fun hn => hn (h (M.med false))

theorem constant_med_component (M : Model) (h : M.med false = M.med true) : ¬ Indirect M :=
  fun hn => hn (congrArg (M.out true) h)

theorem med_free_component (M : Model) (h : MedFree M) : ¬ Indirect M := by
  intro hn
  have he : ∀ x y : Bool, M.out true x = M.out true y := by
    intro x y
    cases x <;> cases y
    · rfl
    · exact h true
    · exact (h true).symm
    · rfl
  exact hn (he _ _)

theorem no_effect_two_frees (M : Model) (hd : DirectFree M) (hm : MedFree M) : ¬ Effect M :=
  chain_no_effect M (direct_free_component M hd) (med_free_component M hm)

theorem no_effect_constant_med (M : Model) (hd : DirectFree M) (hm : M.med false = M.med true) : ¬ Effect M :=
  chain_no_effect M (direct_free_component M hd) (constant_med_component M hm)

theorem direct_free_total_iff_indirect (M : Model) (h : DirectFree M) : Effect M ↔ Indirect M := by
  constructor
  · intro he
    exact (effect_has_component M he).resolve_left (direct_free_component M h)
  · exact mediated_only_effect M (direct_free_component M h)

theorem med_free_total_iff_direct (M : Model) (h : MedFree M) : Effect M ↔ Direct M := by
  constructor
  · intro he
    exact (effect_has_component M he).resolve_right (med_free_component M h)
  · exact fun hd => direct_only_effect M hd (med_free_component M h)

theorem both_components_cancel (M : Model) (hd : Direct M) (hi : Indirect M) : ¬ Effect M := by
  unfold Direct at hd
  unfold Indirect at hi
  unfold Effect total
  generalize ha : M.out false (M.med false) = a at *
  generalize hb : M.out true (M.med false) = b at *
  generalize hc : M.out true (M.med true) = c at *
  cases a <;> cases b <;> cases c <;> simp_all

theorem effect_iff_exactly_one (M : Model) : Effect M ↔
    (Direct M ∧ ¬ Indirect M) ∨ (¬ Direct M ∧ Indirect M) := by
  classical
  constructor
  · intro he
    rcases effect_has_component M he with hd | hi
    · exact Or.inl ⟨hd, fun hi => both_components_cancel M hd hi he⟩
    · exact Or.inr ⟨fun hd => both_components_cancel M hd hi he, hi⟩
  · rintro (⟨hd, hi⟩ | ⟨hd, hi⟩)
    · exact direct_only_effect M hd hi
    · exact mediated_only_effect M hd hi

theorem positive_effect (M : Model) (hn : Necessary M) (hs : Sufficient M) : Effect M := by
  unfold Necessary at hn
  unfold Sufficient at hs
  unfold Effect
  rw [hn, hs]
  decide

theorem necessary_with_actual_fruit (M : Model) (hn : Necessary M) (h : ∃ a, total M a = true) : Sufficient M := by
  obtain ⟨a, ha⟩ := h
  cases a
  · unfold Necessary at hn
    rw [hn] at ha
    contradiction
  · exact ha

theorem necessary_fruit_effect (M : Model) (hn : Necessary M) (h : ∃ a, total M a = true) : Effect M :=
  positive_effect M hn (necessary_with_actual_fruit M hn h)

def viaMed : Model := ⟨id, fun _ m => m⟩
def viaDirect : Model := ⟨id, fun a _ => a⟩
def cancel : Model := ⟨id, Bool.xor⟩
def always : Model := ⟨id, fun _ _ => true⟩
def never : Model := ⟨id, fun _ _ => false⟩

theorem via_med_direct_free : DirectFree viaMed := by intro m; rfl
theorem via_direct_med_free : MedFree viaDirect := by intro a; rfl
theorem via_med_effect : Effect viaMed := by unfold Effect total; decide
theorem via_direct_effect : Effect viaDirect := by unfold Effect total; decide
theorem via_med_indirect : Indirect viaMed := by unfold Indirect ; decide
theorem via_direct_direct : Direct viaDirect := by unfold Direct ; decide
theorem via_med_no_direct : ¬ Direct viaMed := direct_free_component _ via_med_direct_free
theorem via_direct_no_indirect : ¬ Indirect viaDirect := med_free_component _ via_direct_med_free
theorem cancel_direct : Direct cancel := by unfold Direct ; decide
theorem cancel_indirect : Indirect cancel := by unfold Indirect ; decide
theorem cancel_no_effect : ¬ Effect cancel := both_components_cancel _ cancel_direct cancel_indirect
theorem always_sufficient : Sufficient always := rfl
theorem always_not_necessary : ¬ Necessary always := by unfold Necessary total; decide
theorem never_necessary : Necessary never := rfl
theorem never_not_sufficient : ¬ Sufficient never := by unfold Sufficient total; decide
theorem never_no_fruit : ¬ ∃ a, total never a = true := by
  rintro ⟨a, ha⟩
  cases a <;> contradiction

theorem trace_med_direct : SameTrace viaMed viaDirect := by
  intro a
  exact ⟨rfl, rfl⟩

theorem trace_cancel_never : SameTrace cancel never := by
  intro a
  cases a <;> exact ⟨rfl, rfl⟩

theorem trace_effect_preserved (M N : Model) (h : SameTrace M N) : Effect M ↔ Effect N := by
  unfold Effect
  rw [(h false).2, (h true).2]

theorem trace_no_direct_classifier : ¬ ∃ D : Model → Bool,
    (∀ M N, SameTrace M N → D M = D N) ∧ (∀ M, D M = true ↔ Direct M) := by
  rintro ⟨D, ht, hc⟩
  have h := (hc viaDirect).2 via_direct_direct
  exact via_med_no_direct ((hc viaMed).1 ((ht _ _ trace_med_direct).trans h))

theorem trace_no_indirect_classifier : ¬ ∃ D : Model → Bool,
    (∀ M N, SameTrace M N → D M = D N) ∧ (∀ M, D M = true ↔ Indirect M) := by
  rintro ⟨D, ht, hc⟩
  have h := (hc viaMed).2 via_med_indirect
  exact via_direct_no_indirect ((hc viaDirect).1 ((ht _ _ trace_med_direct).symm.trans h))

theorem same_actual_different_control : viaMed.out true false ≠ viaDirect.out true false := by decide
theorem cancel_and_never_different_control : cancel.out true false ≠ never.out true false := by decide

def readControl (M : Model) (allowed : Bool) (a m : Bool) : Option Bool :=
  if allowed then some (M.out a m) else none

theorem missing_no_data (M : Model) (a m : Bool) : readControl M false a m = none := rfl
theorem missing_not_negative (M : Model) (a m : Bool) : readControl M false a m ≠ some false := by rw [missing_no_data]; decide
theorem permitted_control (M : Model) (a m : Bool) : readControl M true a m = some (M.out a m) := rfl
theorem control_distinguishes : readControl viaMed true true false ≠ readControl viaDirect true true false := by decide
theorem denied_control_same : readControl viaMed false true false = readControl viaDirect false true false := rfl

theorem trace_plus_control_direct (M N : Model) (h : SameTrace M N)
    (hc : M.out true (M.med false) = N.out true (N.med false)) :
    Direct M ↔ Direct N := by
  unfold Direct
  have ht : M.out false (M.med false) = N.out false (N.med false) := (h false).2
  rw [ht, hc]

theorem trace_plus_control_indirect (M N : Model) (h : SameTrace M N)
    (hc : M.out true (M.med false) = N.out true (N.med false)) :
    Indirect M ↔ Indirect N := by
  unfold Indirect
  have ht : M.out true (M.med true) = N.out true (N.med true) := (h true).2
  rw [hc, ht]

theorem no_general_cancellation : ∃ x y z : Nat, x ≠ y ∧ y ≠ z ∧ x ≠ z :=
  ⟨0, 1, 2, by decide, by decide, by decide⟩

theorem trace_same_fruit_not_same_model : SameTrace viaMed viaDirect ∧ viaMed ≠ viaDirect :=
  ⟨trace_med_direct, fun h => same_actual_different_control (congrArg (fun M => M.out true false) h)⟩

theorem trace_same_no_effect_not_no_mechanism :
    SameTrace cancel never ∧ ¬ Effect cancel ∧ Direct cancel ∧ Indirect cancel :=
  ⟨trace_cancel_never, cancel_no_effect, cancel_direct, cancel_indirect⟩

end Madhyamaka.Ch24V35
#print axioms Madhyamaka.Ch24V35.chain_no_effect
#print axioms Madhyamaka.Ch24V35.effect_has_component
#print axioms Madhyamaka.Ch24V35.direct_only_effect
#print axioms Madhyamaka.Ch24V35.mediated_only_effect
#print axioms Madhyamaka.Ch24V35.direct_free_component
#print axioms Madhyamaka.Ch24V35.constant_med_component
#print axioms Madhyamaka.Ch24V35.med_free_component
#print axioms Madhyamaka.Ch24V35.no_effect_two_frees
#print axioms Madhyamaka.Ch24V35.no_effect_constant_med
#print axioms Madhyamaka.Ch24V35.direct_free_total_iff_indirect
#print axioms Madhyamaka.Ch24V35.med_free_total_iff_direct
#print axioms Madhyamaka.Ch24V35.both_components_cancel
#print axioms Madhyamaka.Ch24V35.effect_iff_exactly_one
#print axioms Madhyamaka.Ch24V35.positive_effect
#print axioms Madhyamaka.Ch24V35.necessary_with_actual_fruit
#print axioms Madhyamaka.Ch24V35.necessary_fruit_effect
#print axioms Madhyamaka.Ch24V35.via_med_direct_free
#print axioms Madhyamaka.Ch24V35.via_direct_med_free
#print axioms Madhyamaka.Ch24V35.via_med_effect
#print axioms Madhyamaka.Ch24V35.via_direct_effect
#print axioms Madhyamaka.Ch24V35.via_med_indirect
#print axioms Madhyamaka.Ch24V35.via_direct_direct
#print axioms Madhyamaka.Ch24V35.via_med_no_direct
#print axioms Madhyamaka.Ch24V35.via_direct_no_indirect
#print axioms Madhyamaka.Ch24V35.cancel_direct
#print axioms Madhyamaka.Ch24V35.cancel_indirect
#print axioms Madhyamaka.Ch24V35.cancel_no_effect
#print axioms Madhyamaka.Ch24V35.always_sufficient
#print axioms Madhyamaka.Ch24V35.always_not_necessary
#print axioms Madhyamaka.Ch24V35.never_necessary
#print axioms Madhyamaka.Ch24V35.never_not_sufficient
#print axioms Madhyamaka.Ch24V35.never_no_fruit
#print axioms Madhyamaka.Ch24V35.trace_med_direct
#print axioms Madhyamaka.Ch24V35.trace_cancel_never
#print axioms Madhyamaka.Ch24V35.trace_effect_preserved
#print axioms Madhyamaka.Ch24V35.trace_no_direct_classifier
#print axioms Madhyamaka.Ch24V35.trace_no_indirect_classifier
#print axioms Madhyamaka.Ch24V35.same_actual_different_control
#print axioms Madhyamaka.Ch24V35.cancel_and_never_different_control
#print axioms Madhyamaka.Ch24V35.missing_no_data
#print axioms Madhyamaka.Ch24V35.missing_not_negative
#print axioms Madhyamaka.Ch24V35.permitted_control
#print axioms Madhyamaka.Ch24V35.control_distinguishes
#print axioms Madhyamaka.Ch24V35.denied_control_same
#print axioms Madhyamaka.Ch24V35.trace_plus_control_direct
#print axioms Madhyamaka.Ch24V35.trace_plus_control_indirect
#print axioms Madhyamaka.Ch24V35.no_general_cancellation
#print axioms Madhyamaka.Ch24V35.trace_same_fruit_not_same_model
#print axioms Madhyamaka.Ch24V35.trace_same_no_effect_not_no_mechanism
