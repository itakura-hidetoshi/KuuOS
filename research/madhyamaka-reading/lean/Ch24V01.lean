import Lean
namespace Madhyamaka.Ch24V01
-- Model of condition-dependent conventional presence, not a definition of śūnyatā.
def Supported {W O : Type} (support value : W → O → Bool) : Prop :=
  ∀ w o, value w o = true → support w o = true
def AllAbsent {W O : Type} (value : W → O → Bool) : Prop :=
  ∀ w o, value w o = false
def Rise {W O : Type} (R : W → W → Prop) (value : W → O → Bool) : Prop :=
  ∃ w z o, R w z ∧ value w o = false ∧ value z o = true
def Fall {W O : Type} (R : W → W → Prop) (value : W → O → Bool) : Prop :=
  ∃ w z o, R w z ∧ value w o = true ∧ value z o = false
def Stable {W O : Type} (R : W → W → Prop) (value : W → O → Bool) : Prop :=
  ∀ w z o, R w z → value w o = value z o
theorem supported_absent_when_no_support {W O : Type} {s v : W → O → Bool}
    (h : Supported s v) (w : W) (o : O) (hs : s w o = false) : v w o = false := by
  cases hv : v w o with
  | false => rfl
  | true => exact False.elim (Bool.noConfusion (hs.symm.trans (h w o hv)))
theorem absent_supported {W O : Type} (s v : W → O → Bool)
    (h : AllAbsent v) : Supported s v := by
  intro w o hv
  exact False.elim (Bool.noConfusion ((h w o).symm.trans hv))
theorem no_support_all_absent {W O : Type} {s v : W → O → Bool}
    (h : Supported s v) (k : AllAbsent s) : AllAbsent v :=
  fun w o => supported_absent_when_no_support h w o (k w o)
theorem exact_support_implies_supported {W O : Type} (s : W → O → Bool) : Supported s s :=
  fun _ _ h => h
theorem all_absent_stable {W O : Type} {R : W → W → Prop} {v : W → O → Bool}
    (h : AllAbsent v) : Stable R v :=
  fun w z o _ => (h w o).trans (h z o).symm
theorem stable_no_rise {W O : Type} {R : W → W → Prop} {v : W → O → Bool}
    (h : Stable R v) : ¬ Rise R v := by
  rintro ⟨w,z,o,e,a,b⟩
  exact Bool.noConfusion (a.symm.trans ((h w z o e).trans b))
theorem stable_no_fall {W O : Type} {R : W → W → Prop} {v : W → O → Bool}
    (h : Stable R v) : ¬ Fall R v := by
  rintro ⟨w,z,o,e,a,b⟩
  exact Bool.noConfusion (a.symm.trans ((h w z o e).trans b))
theorem no_rise_fall_stable {W O : Type} {R : W → W → Prop} {v : W → O → Bool}
    (hr : ¬ Rise R v) (hf : ¬ Fall R v) : Stable R v := by
  intro w z o e
  cases a : v w o <;> cases b : v z o
  · rfl
  · exact False.elim (hr ⟨w,z,o,e,a,b⟩)
  · exact False.elim (hf ⟨w,z,o,e,a,b⟩)
  · rfl
theorem stable_iff {W O : Type} (R : W → W → Prop) (v : W → O → Bool) :
    Stable R v ↔ ¬ Rise R v ∧ ¬ Fall R v := by
  exact ⟨fun h => ⟨stable_no_rise h,stable_no_fall h⟩,fun h => no_rise_fall_stable h.1 h.2⟩
theorem absence_no_events {W O : Type} {R : W → W → Prop} {v : W → O → Bool}
    (h : AllAbsent v) : ¬ Rise R v ∧ ¬ Fall R v :=
  (stable_iff R v).mp (all_absent_stable h)
def universal (_a _b : Bool) : Prop := True
def forward (a b : Bool) : Prop := a = false ∧ b = true
def identityRel (a b : Bool) : Prop := a = b
def dependent (w : Bool) (_ : Unit) : Bool := w
def constantPresent (_ : Bool) (_ : Unit) : Bool := true
def constantAbsent (_ : Bool) (_ : Unit) : Bool := false
theorem dependent_supported : Supported dependent dependent := exact_support_implies_supported dependent
theorem dependent_rise : Rise universal dependent := ⟨false,true,(),True.intro,rfl,rfl⟩
theorem dependent_fall : Fall universal dependent := ⟨true,false,(),True.intro,rfl,rfl⟩
theorem dependent_not_absent : ¬ AllAbsent dependent := by
  intro h
  exact Bool.noConfusion (h true ())
theorem dependence_not_no_events : ¬ ∀ s v : Bool → Unit → Bool,
    Supported s v → ¬ Rise universal v ∧ ¬ Fall universal v := by
  intro h
  exact (h dependent dependent dependent_supported).1 dependent_rise
theorem constant_present_stable : Stable universal constantPresent := fun _ _ _ _ => rfl
theorem constant_present_not_absent : ¬ AllAbsent constantPresent := by
  intro h; exact Bool.noConfusion (h true ())
theorem stable_not_absent :
    ¬ ∀ v : Bool → Unit → Bool, Stable universal v → AllAbsent v :=
  fun h => constant_present_not_absent (h constantPresent constant_present_stable)
theorem support_not_sufficient : Supported dependent constantAbsent := absent_supported _ _ (fun _ _ => rfl)
theorem support_not_realized : dependent true () = true ∧ constantAbsent true () = false := ⟨rfl,rfl⟩
theorem forward_rise : Rise forward dependent := ⟨false,true,(),⟨rfl,rfl⟩,rfl,rfl⟩
theorem forward_no_fall : ¬ Fall forward dependent := by
  rintro ⟨w,z,o,⟨hw,_⟩,hv,_⟩
  rw [hw] at hv
  cases hv
theorem identity_stable : Stable identityRel dependent := by
  intro w z o e; rw [e]
theorem stable_restriction {W O : Type} {R Q : W → W → Prop} {v : W → O → Bool}
    (h : Stable R v) (inc : ∀ w z, Q w z → R w z) : Stable Q v :=
  fun w z o e => h w z o (inc w z e)
theorem rise_extension {W O : Type} {R Q : W → W → Prop} {v : W → O → Bool}
    (h : Rise R v) (inc : ∀ w z, R w z → Q w z) : Rise Q v := by
  obtain ⟨w,z,o,e,a,b⟩ := h
  exact ⟨w,z,o,inc w z e,a,b⟩
-- An objection's bridges can be studied without identifying its terms.
theorem chain_of_objection (Empty NoChange NoTruth : Prop)
    (bridge1 : Empty → NoChange) (bridge2 : NoChange → NoTruth) :
    Empty → NoTruth := fun h => bridge2 (bridge1 h)
theorem no_truth_bridge_not_given :
    ¬ ∀ (NoChange NoTruth : Prop), NoChange → NoTruth := by
  intro h; exact h True False True.intro
def view (seen v : Bool) : Option Bool := if seen then some v else none
theorem missing_not_absent : view false true ≠ some false := by decide
theorem missing_ambiguity : view false true = view false false := rfl
theorem no_missing_decoder : ¬ ∃ d : Option Bool → Bool, ∀ b, d (view false b) = b := by
  rintro ⟨d,h⟩
  exact Bool.noConfusion ((h true).symm.trans (h false))
-- The same observations at one context do not identify a law.
theorem same_initial_different_law :
    dependent false () = constantAbsent false () ∧
    dependent true () ≠ constantAbsent true () := ⟨rfl,by decide⟩
theorem no_law_decoder :
    ¬ ∃ d : Bool → Bool, ∀ f : Bool → Unit → Bool, d (f false ()) = f true () := by
  rintro ⟨d,h⟩
  have e := (h dependent).symm.trans (h constantAbsent)
  exact Bool.noConfusion e
-- Contextual support is itself allowed to vary; not an ontology.
def metaSupport (m w : Bool) (_ : Unit) : Bool := m && w
theorem meta_support_changes : metaSupport false true () ≠ metaSupport true true () := by decide
theorem meta_support_supported (m : Bool) : Supported (metaSupport m) (metaSupport m) :=
  exact_support_implies_supported _
theorem meta_false_absent : AllAbsent (metaSupport false) := by
  intro w o
  rfl
theorem meta_true_rise : Rise universal (metaSupport true) := ⟨false,true,(),True.intro,rfl,rfl⟩
theorem meta_true_fall : Fall universal (metaSupport true) := ⟨true,false,(),True.intro,rfl,rfl⟩
theorem meta_same_initial : metaSupport false false () = metaSupport true false () := rfl
end Madhyamaka.Ch24V01
#eval Lean.versionString
#print axioms Madhyamaka.Ch24V01.supported_absent_when_no_support
#print axioms Madhyamaka.Ch24V01.absent_supported
#print axioms Madhyamaka.Ch24V01.no_support_all_absent
#print axioms Madhyamaka.Ch24V01.exact_support_implies_supported
#print axioms Madhyamaka.Ch24V01.all_absent_stable
#print axioms Madhyamaka.Ch24V01.stable_no_rise
#print axioms Madhyamaka.Ch24V01.stable_no_fall
#print axioms Madhyamaka.Ch24V01.no_rise_fall_stable
#print axioms Madhyamaka.Ch24V01.stable_iff
#print axioms Madhyamaka.Ch24V01.absence_no_events
#print axioms Madhyamaka.Ch24V01.dependent_supported
#print axioms Madhyamaka.Ch24V01.dependent_rise
#print axioms Madhyamaka.Ch24V01.dependent_fall
#print axioms Madhyamaka.Ch24V01.dependent_not_absent
#print axioms Madhyamaka.Ch24V01.dependence_not_no_events
#print axioms Madhyamaka.Ch24V01.constant_present_stable
#print axioms Madhyamaka.Ch24V01.constant_present_not_absent
#print axioms Madhyamaka.Ch24V01.stable_not_absent
#print axioms Madhyamaka.Ch24V01.support_not_sufficient
#print axioms Madhyamaka.Ch24V01.support_not_realized
#print axioms Madhyamaka.Ch24V01.forward_rise
#print axioms Madhyamaka.Ch24V01.forward_no_fall
#print axioms Madhyamaka.Ch24V01.identity_stable
#print axioms Madhyamaka.Ch24V01.stable_restriction
#print axioms Madhyamaka.Ch24V01.rise_extension
#print axioms Madhyamaka.Ch24V01.chain_of_objection
#print axioms Madhyamaka.Ch24V01.no_truth_bridge_not_given
#print axioms Madhyamaka.Ch24V01.missing_not_absent
#print axioms Madhyamaka.Ch24V01.missing_ambiguity
#print axioms Madhyamaka.Ch24V01.no_missing_decoder
#print axioms Madhyamaka.Ch24V01.same_initial_different_law
#print axioms Madhyamaka.Ch24V01.no_law_decoder
#print axioms Madhyamaka.Ch24V01.meta_support_changes
#print axioms Madhyamaka.Ch24V01.meta_support_supported
#print axioms Madhyamaka.Ch24V01.meta_false_absent
#print axioms Madhyamaka.Ch24V01.meta_true_rise
#print axioms Madhyamaka.Ch24V01.meta_true_fall
#print axioms Madhyamaka.Ch24V01.meta_same_initial
