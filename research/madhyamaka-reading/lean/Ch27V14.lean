import Lean
namespace Madhyamaka.Ch27V14
#eval Lean.versionString

def Refuted {A : Type} (p : A → Prop) : Prop := ∀ x, ¬ p x
def Preserves {A B : Type} (f : A → B) (p : A → Prop) (q : B → Prop) : Prop :=
  ∀ x, p x → q (f x)
def Reflects {A B : Type} (f : A → B) (p : A → Prop) (q : B → Prop) : Prop :=
  ∀ x, q (f x) → p x

theorem refuted_pull {A B : Type} (f : A → B) (p : A → Prop) (q : B → Prop)
    (h : Preserves f p q) (r : Refuted q) : Refuted p :=
  fun x hp => r (f x) (h x hp)

theorem refuted_push {A B : Type} (f : A → B) (p : A → Prop) (q : B → Prop)
    (h : Reflects f p q) (cover : ∀ y, ∃ x, f x = y)
    (r : Refuted p) : Refuted q := by
  intro y hy
  obtain ⟨x, e⟩ := cover y
  exact r x (h x (e.symm ▸ hy))

theorem refuted_iff {A B : Type} (f : A → B) (p : A → Prop) (q : B → Prop)
    (hp : Preserves f p q) (hr : Reflects f p q) (hc : ∀ y, ∃ x, f x = y) :
    Refuted p ↔ Refuted q :=
  ⟨refuted_push f p q hr hc, refuted_pull f p q hp⟩

theorem refuted_image {A B : Type} (f : A → B) (p : A → Prop) (q : B → Prop)
    (hr : Reflects f p q) (r : Refuted p) (x : A) : ¬ q (f x) :=
  fun h => r x (hr x h)

theorem missing_coverage :
    ∃ (f : Unit → Bool) (p : Unit → Prop) (q : Bool → Prop),
      Preserves f p q ∧ Reflects f p q ∧ Refuted p ∧ ¬ Refuted q := by
  refine ⟨fun _ => false, fun _ => False, fun b => b = true, ?_, ?_, ?_, ?_⟩
  · intro _ h; exact False.elim h
  · intro _ h; cases h
  · intro _ h; exact h
  · intro h; exact h true rfl

theorem missing_reflection :
    ∃ (f : Unit → Unit) (p q : Unit → Prop),
      Preserves f p q ∧ (∀ y, ∃ x, f x = y) ∧ Refuted p ∧ ¬ Refuted q := by
  refine ⟨id, fun _ => False, fun _ => True, ?_, ?_, ?_, ?_⟩
  · intro _ h; exact False.elim h
  · intro y; exact ⟨y, rfl⟩
  · intro _ h; exact h
  · intro h; exact h () True.intro

def Possible {A B : Type} (r : A → B → Prop) (x : A) (p : B → Prop) :=
  ∃ y, r x y ∧ p y
def AllNext {A B : Type} (r : A → B → Prop) (x : A) (p : B → Prop) :=
  ∀ y, r x y → p y
def Live {A B : Type} (r : A → B → Prop) (x : A) := ∃ y, r x y
def SameNext {A B : Type} (r : A → B → Prop) (x z : A) :=
  ∀ y, r x y ↔ r z y

theorem all_live_possible {A B : Type} (r : A → B → Prop) (x : A) (p : B → Prop)
    (h : AllNext r x p) (l : Live r x) : Possible r x p := by
  obtain ⟨y, hy⟩ := l
  exact ⟨y, hy, h y hy⟩

theorem no_live_no_possible {A B : Type} (r : A → B → Prop) (x : A) (p : B → Prop)
    (h : ¬ Live r x) : ¬ Possible r x p := by
  intro ⟨y, hy, _⟩
  exact h ⟨y, hy⟩

theorem no_live_all {A B : Type} (r : A → B → Prop) (x : A) (p : B → Prop)
    (h : ¬ Live r x) : AllNext r x p :=
  fun y hy => False.elim (h ⟨y, hy⟩)

theorem possible_live {A B : Type} (r : A → B → Prop) (x : A) (p : B → Prop)
    (h : Possible r x p) : Live r x := by
  obtain ⟨y, hy, _⟩ := h
  exact ⟨y, hy⟩

theorem all_excludes_counterexample {A B : Type} (r : A → B → Prop) (x : A)
    (p : B → Prop) (h : AllNext r x p) : ¬ Possible r x (fun y => ¬ p y) := by
  intro ⟨y, hy, hn⟩
  exact hn (h y hy)

theorem same_next_possible {A B : Type} (r : A → B → Prop) (x z : A) (p : B → Prop)
    (h : SameNext r x z) : Possible r x p ↔ Possible r z p := by
  constructor
  · intro ⟨y, hy, hp⟩; exact ⟨y, (h y).mp hy, hp⟩
  · intro ⟨y, hy, hp⟩; exact ⟨y, (h y).mpr hy, hp⟩

theorem same_next_all {A B : Type} (r : A → B → Prop) (x z : A) (p : B → Prop)
    (h : SameNext r x z) : AllNext r x p ↔ AllNext r z p :=
  ⟨fun a y hy => a y ((h y).mpr hy), fun a y hy => a y ((h y).mp hy)⟩

theorem same_next_iff_tests {A B : Type} (r : A → B → Prop) (x z : A) :
    SameNext r x z ↔ ∀ p : B → Prop, Possible r x p ↔ Possible r z p := by
  constructor
  · intro h p; exact same_next_possible r x z p h
  · intro h y
    constructor
    · intro hy
      have ⟨w, hw, e⟩ := (h (fun w => w = y)).mp ⟨y, hy, rfl⟩
      exact e ▸ hw
    · intro hy
      have ⟨w, hw, e⟩ := (h (fun w => w = y)).mpr ⟨y, hy, rfl⟩
      exact e ▸ hw

theorem equal_key_not_same_next :
    ∃ (k : Bool → Unit) (r : Bool → Bool → Prop), k false = k true ∧ ¬ SameNext r false true := by
  refine ⟨fun _ => (), fun x y => x = y, rfl, ?_⟩
  intro h
  have e := (h false).mp rfl
  cases e

theorem possible_not_all :
    Possible (fun (_ : Unit) (_ : Bool) => True) () (fun b => b = true) ∧
    ¬ AllNext (fun (_ : Unit) (_ : Bool) => True) () (fun b => b = true) := by
  refine ⟨⟨true, True.intro, rfl⟩, ?_⟩
  intro h
  have e := h false True.intro
  cases e

def Decodes {A B : Type} (f : A → B) (g : B → A) := ∀ x, g (f x) = x
def InjectiveF {A B : Type} (f : A → B) := ∀ ⦃x z⦄, f x = f z → x = z

theorem decoder_injective {A B : Type} (f : A → B) (g : B → A)
    (h : Decodes f g) : InjectiveF f := by
  intro x z e
  calc
    x = g (f x) := (h x).symm
    _ = g (f z) := congrArg g e
    _ = z := h z

theorem merge_no_decoder : ¬ ∃ g : Unit → Bool, Decodes (fun (_ : Bool) => ()) g := by
  intro ⟨g, h⟩
  have e : false = true := decoder_injective (fun (_ : Bool) => ()) g h rfl
  cases e

theorem deterministic_unique {A B : Type} (f : A → B) (x : A)
    (y z : B) (hy : f x = y) (hz : f x = z) : y = z := hy.symm.trans hz

theorem merge_deterministic :
    (∀ (_x : Bool) (y z : Unit), () = y → () = z → y = z) ∧
    ¬ InjectiveF (fun (_ : Bool) => ()) := by
  refine ⟨fun _ y z hy hz => hy.symm.trans hz, ?_⟩
  intro h
  have e : false = true := h rfl
  cases e

def Reverse {A B : Type} (r : A → B → Prop) (s : B → A → Prop) :=
  ∀ x y, r x y ↔ s y x

theorem reverse_step {A B : Type} (r : A → B → Prop) (s : B → A → Prop)
    (h : Reverse r s) (x : A) (y : B) : r x y ↔ s y x := h x y

theorem reverse_involutive {A B : Type} (r : A → B → Prop) (s : B → A → Prop)
    (h : Reverse r s) : Reverse s r := fun y x => (h x y).symm

theorem converse_exists {A B : Type} (r : A → B → Prop) :
    Reverse r (fun y x => r x y) := fun _ _ => Iff.rfl

theorem converse_not_single_valued :
    Reverse (fun (_ : Bool) (_ : Unit) => True) (fun (_ : Unit) (_ : Bool) => True) ∧
    ¬ (∀ (_u : Unit) (x z : Bool), True → True → x = z) := by
  refine ⟨fun _ _ => Iff.rfl, ?_⟩
  intro h
  have e := h () false true True.intro True.intro
  cases e

theorem reverse_not_actual :
    ¬ Reverse (fun (_ : Unit) (_ : Unit) => True) (fun (_ : Unit) (_ : Unit) => False) := by
  intro h
  exact (h () ()).mp True.intro

theorem actual_future_not_identified :
    ∃ (r : Unit → Bool → Prop) (y z : Bool),
      r () y ∧ r () z ∧ y ≠ z := by
  exact ⟨fun _ _ => True, false, true, True.intro, True.intro, by decide⟩

theorem observed_future_not_past :
    ∃ (f : Bool → Unit) (x z : Bool), f x = f z ∧ x ≠ z :=
  ⟨fun _ => (), false, true, rfl, by decide⟩


theorem refuted_push_support {A B : Type} (f : A → B) (p : A → Prop) (q : B → Prop)
    (cover : ∀ y, q y → ∃ x, p x ∧ f x = y)
    (r : Refuted p) : Refuted q := by
  intro y hy
  obtain ⟨x, hx, _⟩ := cover y hy
  exact r x hx

theorem support_cover_of_full {A B : Type} (f : A → B) (p : A → Prop) (q : B → Prop)
    (h : Reflects f p q) (cover : ∀ y, ∃ x, f x = y) :
    ∀ y, q y → ∃ x, p x ∧ f x = y := by
  intro y hy
  obtain ⟨x,e⟩ := cover y
  exact ⟨x,h x (e.symm ▸ hy),e⟩

theorem support_cover_not_full :
    ∃ (f : Unit → Bool) (p : Unit → Prop) (q : Bool → Prop),
      (∀ y, q y → ∃ x, p x ∧ f x = y) ∧ ¬ (∀ y, ∃ x, f x = y) := by
  refine ⟨fun _ => false, fun _ => True, fun y => y = false, ?_, ?_⟩
  · intro y hy; exact ⟨(),True.intro,hy.symm⟩
  · intro h
    obtain ⟨_, e⟩ := h true
    cases e

theorem no_actual_reverse_from_converse_only :
    (∃ s : Unit → Unit → Prop, Reverse (fun (_ : Unit) (_ : Unit) => True) s) ∧
    ¬ Reverse (fun (_ : Unit) (_ : Unit) => True) (fun (_ : Unit) (_ : Unit) => False) :=
  ⟨⟨fun _ _ => True, fun _ _ => Iff.rfl⟩,reverse_not_actual⟩

end Madhyamaka.Ch27V14
#print axioms Madhyamaka.Ch27V14.refuted_pull
#print axioms Madhyamaka.Ch27V14.refuted_push
#print axioms Madhyamaka.Ch27V14.refuted_iff
#print axioms Madhyamaka.Ch27V14.refuted_image
#print axioms Madhyamaka.Ch27V14.missing_coverage
#print axioms Madhyamaka.Ch27V14.missing_reflection
#print axioms Madhyamaka.Ch27V14.all_live_possible
#print axioms Madhyamaka.Ch27V14.no_live_no_possible
#print axioms Madhyamaka.Ch27V14.no_live_all
#print axioms Madhyamaka.Ch27V14.possible_live
#print axioms Madhyamaka.Ch27V14.all_excludes_counterexample
#print axioms Madhyamaka.Ch27V14.same_next_possible
#print axioms Madhyamaka.Ch27V14.same_next_all
#print axioms Madhyamaka.Ch27V14.same_next_iff_tests
#print axioms Madhyamaka.Ch27V14.equal_key_not_same_next
#print axioms Madhyamaka.Ch27V14.possible_not_all
#print axioms Madhyamaka.Ch27V14.decoder_injective
#print axioms Madhyamaka.Ch27V14.merge_no_decoder
#print axioms Madhyamaka.Ch27V14.deterministic_unique
#print axioms Madhyamaka.Ch27V14.merge_deterministic
#print axioms Madhyamaka.Ch27V14.reverse_step
#print axioms Madhyamaka.Ch27V14.reverse_involutive
#print axioms Madhyamaka.Ch27V14.converse_exists
#print axioms Madhyamaka.Ch27V14.converse_not_single_valued
#print axioms Madhyamaka.Ch27V14.reverse_not_actual
#print axioms Madhyamaka.Ch27V14.actual_future_not_identified
#print axioms Madhyamaka.Ch27V14.observed_future_not_past
#print axioms Madhyamaka.Ch27V14.refuted_push_support
#print axioms Madhyamaka.Ch27V14.support_cover_of_full
#print axioms Madhyamaka.Ch27V14.support_cover_not_full
#print axioms Madhyamaka.Ch27V14.no_actual_reverse_from_converse_only
