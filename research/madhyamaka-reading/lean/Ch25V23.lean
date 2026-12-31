import Lean
namespace Madhyamaka.Ch25V23
-- Scoped operational models, not a proof of metaphysical identity or emptiness.
def Injective {A B : Type} (f : A → B) : Prop :=
  ∀ x y, f x = f y → x = y
def Surjective {A B : Type} (f : A → B) : Prop :=
  ∀ y, ∃ x, f x = y
def SameId {I A : Type} (x y : I × A) := x.1 = y.1
def SameAttr {I A : Type} (x y : I × A) := x.2 = y.2
theorem pair_iff {I A : Type} (x y : I × A) :
    x = y ↔ SameId x y ∧ SameAttr x y := by
  constructor
  · intro h; cases h; exact ⟨rfl,rfl⟩
  · intro h; exact Prod.ext h.1 h.2
theorem id_not_attr : SameId (false,false) (false,true) ∧
    ¬ SameAttr (false,false) (false,true) := by unfold SameId SameAttr; decide
theorem attr_not_id : SameAttr (false,false) (true,false) ∧
    ¬ SameId (false,false) (true,false) := by unfold SameId SameAttr; decide
theorem neither_pair : ¬ SameId (false,false) (true,true) ∧
    ¬ SameAttr (false,false) (true,true) := by unfold SameId SameAttr; decide
theorem both_pair : SameId (false,true) (false,true) ∧ SameAttr (false,true) (false,true) := ⟨rfl,rfl⟩
theorem attr_functional {I A : Type} (f : I → A) (x y : I) :
    SameId (x,f x) (y,f y) → SameAttr (x,f x) (y,f y) := by
  intro h; exact congrArg f h
theorem same_id_refl {I A : Type} (x : I × A) : SameId x x := rfl
theorem same_id_symm {I A : Type} {x y : I × A} : SameId x y → SameId y x := Eq.symm
theorem same_id_trans {I A : Type} {x y z : I × A} :
    SameId x y → SameId y z → SameId x z := Eq.trans
theorem injective_reidentify {O I : Type} (i : O → I) (h : Injective i) (x y : O) :
    i x = i y ↔ x = y := ⟨h x y, congrArg i⟩
theorem collision : ∃ i : Bool → Nat, i false = i true ∧ false ≠ true :=
  ⟨fun _ => 0, rfl, by decide⟩
theorem collision_not_injective {O I : Type} (i : O → I) (x y : O)
    (h : i x = i y) (ne : x ≠ y) : ¬ Injective i := fun hi => ne (hi x y h)
theorem injective_comp {A B C : Type} (f : A → B) (g : B → C)
    (hf : Injective f) (hg : Injective g) : Injective (fun x => g (f x)) :=
  fun x y h => hf x y (hg (f x) (f y) h)
def ObsEq {O A : Type} (obs : O → A) (x y : O) := obs x = obs y
theorem obs_refl {O A : Type} (obs : O → A) (x : O) : ObsEq obs x x := rfl
theorem obs_symm {O A : Type} (obs : O → A) {x y : O} : ObsEq obs x y → ObsEq obs y x := Eq.symm
theorem obs_trans {O A : Type} (obs : O → A) {x y z : O} :
    ObsEq obs x y → ObsEq obs y z → ObsEq obs x z := Eq.trans
theorem obs_reflect_iff {O A : Type} (obs : O → A) :
    (∀ x y, ObsEq obs x y → x = y) ↔ Injective obs := Iff.rfl
theorem obs_nonidentity : ObsEq (fun _ : Bool => 0) false true ∧ false ≠ true :=
  ⟨rfl,by decide⟩
def Near (x y : Nat) := x ≤ y+1 ∧ y ≤ x+1
theorem near_refl (x : Nat) : Near x x := by unfold Near; omega
theorem near_symm {x y : Nat} : Near x y → Near y x := fun h => ⟨h.2,h.1⟩
theorem near_not_transitive : Near 0 1 ∧ Near 1 2 ∧ ¬ Near 0 2 := by unfold Near; decide
def Constant {A : Type} (f : Nat → A) := ∀ s t, f s = f t
def WindowConstant {A : Type} (N : Nat) (f : Nat → A) :=
  ∀ s t, s ≤ N → t ≤ N → f s = f t
theorem constant_window {A : Type} (f : Nat → A) (h : Constant f) (N : Nat) :
    WindowConstant N f := fun s t _ _ => h s t
def Later (N t : Nat) := t - N
theorem later_window (N : Nat) : WindowConstant N (Later N) := by
  intro s t hs ht; unfold Later; omega
theorem later_not_constant (N : Nat) : ¬ Constant (Later N) := by
  intro h; have e := h N (N+1); unfold Later at e; omega
theorem finite_window_no_go (N : Nat) :
    ∃ f g : Nat → Nat, Constant f ∧ ¬ Constant g ∧
      ∀ t, t ≤ N → f t = g t := by
  refine ⟨fun _ => 0, Later N, fun _ _ => rfl, later_not_constant N, ?_⟩
  intro t ht; change 0 = t-N; omega
theorem all_windows_constant {A : Type} (f : Nat → A) :
    (∀ N, WindowConstant N f) ↔ Constant f := by
  constructor
  · intro h s t; exact h (s+t) s t (by omega) (by omega)
  · intro h N; exact constant_window f h N
def idKept (t : Nat) : Bool × Nat := (false,t)
def attrKept (t : Nat) : Nat × Bool := (t,false)
theorem stable_id_changing_attr :
    Constant (fun t => (idKept t).1) ∧ ¬ Constant (fun t => (idKept t).2) := by
  exact ⟨fun _ _ => rfl, fun h => (by decide : (0:Nat) ≠ 1) (h 0 1)⟩
theorem stable_attr_changing_id :
    Constant (fun t => (attrKept t).2) ∧ ¬ Constant (fun t => (attrKept t).1) := by
  exact ⟨fun _ _ => rfl, fun h => (by decide : (0:Nat) ≠ 1) (h 0 1)⟩
-- Label function is context- and time-scoped; no global stable identifier postulated.
def TimedID := Nat → Bool → Bool
def stableLabels : TimedID := fun _ x => x
def rotatedLabels : TimedID := fun t x => if t = 0 then x else !x
theorem rotated_each_injective (t : Nat) : Injective (rotatedLabels t) := by
  intro x y h; cases x <;> cases y <;> simp [rotatedLabels] at h ⊢ <;> split at h <;> simp_all
theorem label_same_different_object :
    rotatedLabels 0 false = rotatedLabels 1 true ∧ false ≠ true := by decide
theorem label_change_same_object :
    rotatedLabels 0 false ≠ rotatedLabels 1 false := by decide
theorem stable_injective_reidentify {O I : Type} (id : Nat → O → I)
    (stable : ∀ t x, id t x = id 0 x) (inj : Injective (id 0)) (s t : Nat) (x y : O) :
    id s x = id t y ↔ x = y := by
  rw [stable s x, stable t y]; exact injective_reidentify (id 0) inj x y
def localClock (offset t : Nat) := t+offset
theorem equal_local_time_not_equal_physical :
    localClock 0 2 = localClock 1 1 ∧ (2:Nat) ≠ 1 := by decide
theorem same_phys_not_same_local : localClock 0 2 ≠ localClock 1 2 := by decide
theorem aligned_clock_reflect (offset s t : Nat) :
    localClock offset s = localClock offset t ↔ s=t := by unfold localClock; omega
def Coherent {A B C : Type} (f : A → B) (g : B → C) (h : A → C) :=
  ∀ x, g (f x) = h x
theorem identity_inj_bool : Injective (fun x : Bool => x) := fun _ _ h => h
theorem not_inj_bool : Injective (fun x : Bool => !x) := by
  intro x y h; cases x <;> cases y <;> simp_all
theorem identity_surj_bool : Surjective (fun x : Bool => x) := fun x => ⟨x,rfl⟩
theorem not_surj_bool : Surjective (fun x : Bool => !x) := by intro x; exact ⟨!x, by cases x <;> rfl⟩
theorem local_bij_not_coherent :
    Injective (fun x : Bool => x) ∧ Surjective (fun x : Bool => x) ∧
    Injective (fun x : Bool => !x) ∧ Surjective (fun x : Bool => !x) ∧
    ¬ Coherent (fun x : Bool => x) (fun x : Bool => x) (fun x : Bool => !x) := by
  exact ⟨identity_inj_bool,identity_surj_bool,not_inj_bool,not_surj_bool,fun h => (by decide : false ≠ true) (h false)⟩
theorem coherent_reidentify {A B C : Type} (f : A → B) (g : B → C) (h : A → C)
    (hc : Coherent f g h) (x : A) (y : B) (z : C)
    (hxy : f x = y) (hyz : g y = z) : h x = z := by
  rw [← hc x, hxy, hyz]
def PartialCoherent {A B C : Type} (p : A → Prop) (q : B → Prop)
    (f : A → B) (g : B → C) (h : A → C) :=
  ∀ x, p x → q (f x) → g (f x) = h x
theorem partial_reidentify {A B C : Type} (p : A → Prop) (q : B → Prop)
    (f : A → B) (g : B → C) (h : A → C)
    (hc : PartialCoherent p q f g h) (x : A) (y : B) (z : C)
    (hp : p x) (hq : q y) (hxy : f x = y) (hyz : g y = z) : h x = z := by
  have hq' : q (f x) := hxy.symm ▸ hq
  rw [← hc x hp hq', hxy, hyz]
theorem partial_vacuous :
    PartialCoherent (fun _ : Bool => False) (fun _ : Bool => True)
      (fun x => x) (fun x => x) (fun x => !x) := fun _ hp _ => False.elim hp
theorem partial_not_global :
    ¬ Coherent (fun x : Bool => x) (fun x : Bool => x) (fun x : Bool => !x) :=
  local_bij_not_coherent.2.2.2.2
theorem refinement_preserves {O A B : Type} (old : O → A) (extra : O → B) (x y : O) :
    ObsEq (fun t => (old t, extra t)) x y → ObsEq old x y :=
  fun h => congrArg Prod.fst h
theorem refinement_retains_injectivity {O A B : Type} (old : O → A) (extra : O → B)
    (h : Injective old) : Injective (fun t => (old t, extra t)) :=
  fun x y eq => h x y (refinement_preserves old extra x y eq)
theorem refinement_can_split :
    ObsEq (fun _ : Bool => 0) false true ∧
    ¬ ObsEq (fun t : Bool => ((0:Nat), t)) false true := by unfold ObsEq; decide
theorem equal_coarsening_not_equal_refined {O A B : Type} (old : O → A) (extra : O → B) (x y : O)
    (ne : ¬ ObsEq extra x y) :
    ¬ ObsEq (fun t => (old t, extra t)) x y :=
  fun e => ne (congrArg Prod.snd e)
-- The scoped ability to decide does not equate lack of evidence with inequality.
def Yes (eligible eq : Prop) := eligible ∧ eq
def No (eligible eq : Prop) := eligible ∧ ¬ eq
theorem ineligible_neither (eligible eq : Prop) (h : ¬ eligible) :
    ¬ Yes eligible eq ∧ ¬ No eligible eq := ⟨fun a => h a.1, fun a => h a.1⟩
theorem cojudgment_not_both (eligible eq : Prop) :
    ¬ (Yes eligible eq ∧ No eligible eq) := fun h => h.2.2 h.1.2
theorem eligible_exhaustive (eligible eq : Prop) (h : eligible) :
    Yes eligible eq ∨ No eligible eq := by
  classical
  by_cases e : eq
  · exact Or.inl ⟨h,e⟩
  · exact Or.inr ⟨h,e⟩
#eval Lean.versionString
#print axioms pair_iff
#print axioms id_not_attr
#print axioms attr_not_id
#print axioms neither_pair
#print axioms both_pair
#print axioms attr_functional
#print axioms same_id_refl
#print axioms same_id_symm
#print axioms same_id_trans
#print axioms injective_reidentify
#print axioms collision
#print axioms collision_not_injective
#print axioms injective_comp
#print axioms obs_refl
#print axioms obs_symm
#print axioms obs_trans
#print axioms obs_reflect_iff
#print axioms obs_nonidentity
#print axioms near_refl
#print axioms near_symm
#print axioms near_not_transitive
#print axioms constant_window
#print axioms later_window
#print axioms later_not_constant
#print axioms finite_window_no_go
#print axioms all_windows_constant
#print axioms stable_id_changing_attr
#print axioms stable_attr_changing_id
#print axioms rotated_each_injective
#print axioms label_same_different_object
#print axioms label_change_same_object
#print axioms stable_injective_reidentify
#print axioms equal_local_time_not_equal_physical
#print axioms same_phys_not_same_local
#print axioms aligned_clock_reflect
#print axioms identity_inj_bool
#print axioms not_inj_bool
#print axioms identity_surj_bool
#print axioms not_surj_bool
#print axioms local_bij_not_coherent
#print axioms coherent_reidentify
#print axioms partial_reidentify
#print axioms partial_vacuous
#print axioms partial_not_global
#print axioms refinement_preserves
#print axioms refinement_retains_injectivity
#print axioms refinement_can_split
#print axioms equal_coarsening_not_equal_refined
#print axioms ineligible_neither
#print axioms cojudgment_not_both
#print axioms eligible_exhaustive
end Madhyamaka.Ch25V23
