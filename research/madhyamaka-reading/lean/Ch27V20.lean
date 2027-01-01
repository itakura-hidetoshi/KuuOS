import Lean
namespace Madhyamaka.Ch27V20
variable {S O T : Type}
def Present (x : Option S) : Prop := ∃ s, x = some s
def StablePresent (x y : Option S) : Prop := ∃ s, x = some s ∧ y = some s
def Change (x y : Option S) : Prop := ∃ a b, x = some a ∧ y = some b ∧ a ≠ b
def Birth (x y : Option S) : Prop := x = none ∧ Present y
def Loss (x y : Option S) : Prop := Present x ∧ y = none
def StableAbsent (x y : Option S) : Prop := x = none ∧ y = none

theorem present_some (s : S) : Present (some s) := ⟨s,rfl⟩
theorem absent_not_present : ¬ Present (none : Option S) := by
  intro ⟨s,h⟩
  cases h
theorem stable_present_eq {x y : Option S} (h : StablePresent x y) : x = y := by
  obtain ⟨a,ha,hb⟩ := h
  exact ha.trans hb.symm
theorem stable_present_left {x y : Option S} (h : StablePresent x y) : Present x := by
  obtain ⟨a,ha,_⟩ := h
  exact ⟨a,ha⟩
theorem stable_present_right {x y : Option S} (h : StablePresent x y) : Present y := by
  obtain ⟨a,_,ha⟩ := h
  exact ⟨a,ha⟩
theorem change_left {x y : Option S} (h : Change x y) : Present x := by
  obtain ⟨a,_,ha,_,_⟩ := h
  exact ⟨a,ha⟩
theorem change_right {x y : Option S} (h : Change x y) : Present y := by
  obtain ⟨_,b,_,hb,_⟩ := h
  exact ⟨b,hb⟩
theorem change_ne {x y : Option S} (h : Change x y) : x ≠ y := by
  obtain ⟨a,b,ha,hb,ne⟩ := h
  intro e
  apply ne
  exact Option.some.inj (ha.symm.trans (e.trans hb))
theorem stable_excludes_change {x y : Option S} (h : StablePresent x y) : ¬ Change x y :=
  fun c => change_ne c (stable_present_eq h)
theorem change_excludes_loss {x y : Option S} (h : Change x y) : ¬ Loss x y := by
  intro hl
  have p := change_right h
  rw [hl.2] at p
  exact absent_not_present p
theorem change_excludes_birth {x y : Option S} (h : Change x y) : ¬ Birth x y := by
  intro hb
  have p := change_left h
  rw [hb.1] at p
  exact absent_not_present p
theorem birth_ne {x y : Option S} (h : Birth x y) : x ≠ y := by
  intro e
  have p := h.2
  rw [← e,h.1] at p
  exact absent_not_present p
theorem loss_ne {x y : Option S} (h : Loss x y) : x ≠ y := by
  intro e
  have p := h.1
  rw [e,h.2] at p
  exact absent_not_present p
theorem birth_reverse_loss {x y : Option S} : Birth x y ↔ Loss y x := by
  exact ⟨fun h => ⟨h.2,h.1⟩,fun h => ⟨h.2,h.1⟩⟩
theorem birth_excludes_loss {x y : Option S} (h : Birth x y) : ¬ Loss x y := by
  intro l
  have p := l.1
  rw [h.1] at p
  exact absent_not_present p
theorem absent_equal_not_stable_present : (none : Option S) = none ∧ ¬ StablePresent (none : Option S) none := by
  refine ⟨rfl,?_⟩
  intro h
  exact absent_not_present (stable_present_left h)
theorem change_iff_present_ne {x y : Option S} : Change x y ↔ Present x ∧ Present y ∧ x ≠ y := by
  constructor
  · intro h
    exact ⟨change_left h,change_right h,change_ne h⟩
  · intro ⟨⟨a,ha⟩,⟨b,hb⟩,ne⟩
    refine ⟨a,b,ha,hb,?_⟩
    intro e
    apply ne
    exact ha.trans ((congrArg some e).trans hb.symm)
theorem change_not_complement : ¬ StablePresent (none : Option Bool) none ∧ ¬ Change (none : Option Bool) none := by
  exact ⟨absent_equal_not_stable_present.2,fun h => absent_not_present (change_left h)⟩
theorem classified (x y : Option S) :
    StablePresent x y ∨ Change x y ∨ Birth x y ∨ Loss x y ∨ StableAbsent x y := by
  classical
  cases x with
  | none =>
    cases y with
    | none => exact Or.inr (Or.inr (Or.inr (Or.inr ⟨rfl,rfl⟩)))
    | some b => exact Or.inr (Or.inr (Or.inl ⟨rfl,present_some b⟩))
  | some a =>
    cases y with
    | none => exact Or.inr (Or.inr (Or.inr (Or.inl ⟨present_some a,rfl⟩)))
    | some b =>
      by_cases e : a = b
      · subst b
        exact Or.inl ⟨a,rfl,rfl⟩
      · exact Or.inr (Or.inl ⟨a,b,rfl,rfl,e⟩)
def Observe (active : Bool) (f : S → O) (x : Option S) : Option (Option O) :=
  if active then some (x.map f) else none
theorem missing_any (f : S → O) (x : Option S) : Observe false f x = none := rfl
theorem observed_absent (f : S → O) : Observe true f none = some none := rfl
theorem missing_ne_absent (f : S → O) (x : Option S) : Observe false f x ≠ Observe true f none := by
  simp [Observe]
theorem complete_not_missing (f : S → O) (x : Option S) : Observe true f x ≠ none := by
  simp [Observe]
theorem complete_preserves_present (f : S → O) (s : S) : Observe true f (some s) = some (some (f s)) := rfl
theorem observed_missing_not_loss (x y : Option S) (f : S → O) : Observe false f x = Observe false f y := rfl
theorem complete_same_state_same_read (f : S → O) {x y : Option S} (h : x = y) : Observe true f x = Observe true f y :=
  congrArg (Observe true f) h
theorem complete_read_diff_state_diff (f : S → O) {x y : Option S} (h : Observe true f x ≠ Observe true f y) : x ≠ y :=
  fun e => h (complete_same_state_same_read f e)
theorem complete_injective (f : S → O) (hf : Function.Injective f) : Function.Injective (Observe true f) := by
  intro x y h
  cases x with
  | none => cases y <;> simp [Observe] at h ⊢
  | some a =>
    cases y with
    | none => simp [Observe] at h
    | some b =>
      have e : f a = f b := by simpa [Observe] using h
      exact congrArg some (hf e)
theorem complete_faithful_diff (f : S → O) (hf : Function.Injective f) {x y : Option S} :
    Observe true f x ≠ Observe true f y ↔ x ≠ y :=
  ⟨complete_read_diff_state_diff f,fun h e => h (complete_injective f hf e)⟩
theorem hidden_change : Change (some false) (some true) ∧ Observe true (fun (_ : Bool) => ()) (some false) = Observe true (fun (_ : Bool) => ()) (some true) := by
  exact ⟨⟨false,true,rfl,rfl,by decide⟩,rfl⟩
theorem changed_calibration : StablePresent (some false) (some false) ∧ Observe true id (some false) ≠ Observe true Bool.not (some false) := by
  exact ⟨⟨false,rfl,rfl⟩,by simp [Observe]⟩
theorem changed_calibration_hides_change : Change (some false) (some true) ∧ Observe true id (some false) = Observe true Bool.not (some true) := by
  exact ⟨⟨false,true,rfl,rfl,by decide⟩,rfl⟩
theorem calibration_injective : Function.Injective (id : Bool → Bool) ∧ Function.Injective Bool.not := by
  constructor
  · intro a b h
    exact h
  · intro a b h
    cases a <;> cases b <;> simp_all
theorem compare_after_bridge (f g : S → O) (bridge : O → O) (h : ∀ s, bridge (g s) = f s) (x : Option S) :
    (Observe true g x).map (Option.map bridge) = Observe true f x := by
  cases x with
  | none => rfl
  | some a => simpa [Observe] using h a
theorem known_absence_not_change : Loss (some true) none ∧ ¬ Change (some true) none := by
  refine ⟨⟨present_some true,rfl⟩,?_⟩
  intro h
  exact absent_not_present (change_right h)
def WindowStable (x : T → Option S) (W : T → Prop) : Prop := ∀ a b, W a → W b → x a = x b
theorem restriction_stable {x : T → Option S} {U W : T → Prop} (h : WindowStable x W) (inc : ∀ a, U a → W a) : WindowStable x U :=
  fun a b ha hb => h a b (inc a ha) (inc b hb)
theorem overlap_glue {x : T → Option S} {U W : T → Prop} (hU : WindowStable x U) (hW : WindowStable x W) (k : T) (hu : U k) (hw : W k) :
    WindowStable x (fun t => U t ∨ W t) := by
  intro a b ha hb
  rcases ha with ha|ha <;> rcases hb with hb|hb
  · exact hU a b ha hb
  · exact (hU a k ha hu).trans (hW k b hw hb)
  · exact (hW a k ha hw).trans (hU k b hu hb)
  · exact hW a b ha hb
theorem finite_window_counterexample :
    WindowStable (fun n : Nat => some (n == 1)) (fun n => n = 0) ∧
    ¬ WindowStable (fun n : Nat => some (n == 1)) (fun _ => True) := by
  constructor
  · intro a b ha hb
    rw [ha,hb]
  · intro h
    have e := h 0 1 trivial trivial
    have hn : (some false : Option Bool) ≠ some true := by decide
    exact hn e
theorem empty_window_vacuity (x : T → Option S) : WindowStable x (fun _ => False) := by
  intro _ _ h _
  exact h.elim
def RelatedChange {A B : Type} (R : A → B → Prop) (a : A) (b : B)
    (s : A → Option S) (t : B → Option S) : Prop := R a b ∧ Change (s a) (t b)
theorem related_change_requires_relation {A B : Type} (R : A → B → Prop) (a : A) (b : B)
    (s : A → Option S) (t : B → Option S) (h : RelatedChange R a b s t) : R a b := h.1
theorem unrelated_difference_no_comparison :
    Change (some false) (some true) ∧
    ¬ RelatedChange (fun (_ _ : Bool) => False) false true (fun a => some a) (fun b => some b) := by
  exact ⟨⟨false,true,rfl,rfl,by decide⟩,fun h => h.1⟩
theorem nontransitive_correspondence :
    (∃ R : Nat → Nat → Prop, R 0 1 ∧ R 1 2 ∧ ¬ R 0 2) := by
  refine ⟨fun a b => b = a+1,rfl,rfl,?_⟩
  decide
theorem composition_requires_bridge {A B C : Type} (R : A → B → Prop) (Q : B → C → Prop)
    (P : A → C → Prop) (glue : ∀ a b c, R a b → Q b c → P a c)
    (a : A) (b : B) (c : C) (h : R a b) (k : Q b c) : P a c :=
  glue a b c h k
theorem equal_endpoints_can_change :
    StablePresent (some false) (some false) ∧ Change (some false) (some true) ∧ Change (some true) (some false) :=
  ⟨⟨false,rfl,rfl⟩,⟨false,true,rfl,rfl,by decide⟩,⟨true,false,rfl,rfl,by decide⟩⟩
theorem absent_endpoints_can_have_presence :
    StableAbsent (none : Option Bool) none ∧ Birth (none : Option Bool) (some true) ∧ Loss (some true) none :=
  ⟨⟨rfl,rfl⟩,⟨rfl,present_some true⟩,⟨present_some true,rfl⟩⟩
end Madhyamaka.Ch27V20
#eval Lean.versionString
#print axioms Madhyamaka.Ch27V20.present_some
#print axioms Madhyamaka.Ch27V20.absent_not_present
#print axioms Madhyamaka.Ch27V20.stable_present_eq
#print axioms Madhyamaka.Ch27V20.stable_present_left
#print axioms Madhyamaka.Ch27V20.stable_present_right
#print axioms Madhyamaka.Ch27V20.change_left
#print axioms Madhyamaka.Ch27V20.change_right
#print axioms Madhyamaka.Ch27V20.change_ne
#print axioms Madhyamaka.Ch27V20.stable_excludes_change
#print axioms Madhyamaka.Ch27V20.change_excludes_loss
#print axioms Madhyamaka.Ch27V20.change_excludes_birth
#print axioms Madhyamaka.Ch27V20.birth_ne
#print axioms Madhyamaka.Ch27V20.loss_ne
#print axioms Madhyamaka.Ch27V20.birth_reverse_loss
#print axioms Madhyamaka.Ch27V20.birth_excludes_loss
#print axioms Madhyamaka.Ch27V20.absent_equal_not_stable_present
#print axioms Madhyamaka.Ch27V20.change_iff_present_ne
#print axioms Madhyamaka.Ch27V20.change_not_complement
#print axioms Madhyamaka.Ch27V20.classified
#print axioms Madhyamaka.Ch27V20.missing_any
#print axioms Madhyamaka.Ch27V20.observed_absent
#print axioms Madhyamaka.Ch27V20.missing_ne_absent
#print axioms Madhyamaka.Ch27V20.complete_not_missing
#print axioms Madhyamaka.Ch27V20.complete_preserves_present
#print axioms Madhyamaka.Ch27V20.observed_missing_not_loss
#print axioms Madhyamaka.Ch27V20.complete_same_state_same_read
#print axioms Madhyamaka.Ch27V20.complete_read_diff_state_diff
#print axioms Madhyamaka.Ch27V20.complete_injective
#print axioms Madhyamaka.Ch27V20.complete_faithful_diff
#print axioms Madhyamaka.Ch27V20.hidden_change
#print axioms Madhyamaka.Ch27V20.changed_calibration
#print axioms Madhyamaka.Ch27V20.changed_calibration_hides_change
#print axioms Madhyamaka.Ch27V20.calibration_injective
#print axioms Madhyamaka.Ch27V20.compare_after_bridge
#print axioms Madhyamaka.Ch27V20.known_absence_not_change
#print axioms Madhyamaka.Ch27V20.restriction_stable
#print axioms Madhyamaka.Ch27V20.overlap_glue
#print axioms Madhyamaka.Ch27V20.finite_window_counterexample
#print axioms Madhyamaka.Ch27V20.empty_window_vacuity
#print axioms Madhyamaka.Ch27V20.related_change_requires_relation
#print axioms Madhyamaka.Ch27V20.unrelated_difference_no_comparison
#print axioms Madhyamaka.Ch27V20.nontransitive_correspondence
#print axioms Madhyamaka.Ch27V20.composition_requires_bridge
#print axioms Madhyamaka.Ch27V20.equal_endpoints_can_change
#print axioms Madhyamaka.Ch27V20.absent_endpoints_can_have_presence
