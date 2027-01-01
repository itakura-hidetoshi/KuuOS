import Lean
#eval Lean.versionString
namespace Madhyamaka.Ch27V07

def Covers {X O : Type} (p : X → O) : Prop := ∀ o, ∃ x, p x = o
def Visible {X O : Type} (p : X → O) (q : X → Prop) : Prop :=
  ∃ r : O → Prop, ∀ x, q x ↔ r (p x)
def ConstantOnFibers {X O : Type} (p : X → O) (q : X → Prop) : Prop :=
  ∀ x y, p x = p y → (q x ↔ q y)
def Restricted {X O : Type} (p : X → O) (C : X → Prop) (o : O) : Prop :=
  ∃ x, C x ∧ p x = o
def DetectComplete {X : Type} (E : X → Prop) (D : X → Prop) : Prop :=
  ∀ x, E x → D x
def DetectSound {X : Type} (E : X → Prop) (D : X → Prop) : Prop :=
  ∀ x, D x → E x

theorem exists_pull_forward {X O : Type} (p : X → O) (r : O → Prop) :
    (∃ x, r (p x)) → ∃ o, r o := by
  rintro ⟨x, hx⟩
  exact ⟨p x, hx⟩

theorem exists_pull_backward {X O : Type} (p : X → O) (r : O → Prop)
    (h : Covers p) : (∃ o, r o) → ∃ x, r (p x) := by
  rintro ⟨o, ho⟩
  obtain ⟨x, hx⟩ := h o
  exact ⟨x, hx ▸ ho⟩

theorem exists_pull_iff {X O : Type} (p : X → O) (r : O → Prop)
    (h : Covers p) : (∃ x, r (p x)) ↔ ∃ o, r o :=
  ⟨exists_pull_forward p r, exists_pull_backward p r h⟩

theorem forall_pull_backward {X O : Type} (p : X → O) (r : O → Prop) :
    (∀ o, r o) → ∀ x, r (p x) := fun h x => h (p x)

theorem forall_pull_forward {X O : Type} (p : X → O) (r : O → Prop)
    (h : Covers p) : (∀ x, r (p x)) → ∀ o, r o := by
  intro hr o
  obtain ⟨x, hx⟩ := h o
  exact hx ▸ hr x

theorem forall_pull_iff {X O : Type} (p : X → O) (r : O → Prop)
    (h : Covers p) : (∀ x, r (p x)) ↔ ∀ o, r o :=
  ⟨forall_pull_forward p r h, forall_pull_backward p r⟩

theorem no_witness_pull_iff {X O : Type} (p : X → O) (r : O → Prop)
    (h : Covers p) : (¬ ∃ x, r (p x)) ↔ ¬ ∃ o, r o := by
  constructor
  · intro hn ho
    exact hn (exists_pull_backward p r h ho)
  · intro hn hx
    exact hn (exists_pull_forward p r hx)

theorem coverage_from_exists {X O : Type} (p : X → O)
    (h : ∀ r : O → Prop, (∃ o, r o) → ∃ x, r (p x)) : Covers p :=
  fun o => h (fun z => z = o) ⟨o, rfl⟩

theorem coverage_from_forall {X O : Type} (p : X → O)
    (h : ∀ r : O → Prop, (∀ x, r (p x)) → ∀ o, r o) : Covers p :=
  h (fun o => ∃ x, p x = o) (fun x => ⟨x, rfl⟩)

theorem visible_fibers {X O : Type} (p : X → O) (q : X → Prop) :
    Visible p q → ConstantOnFibers p q := by
  rintro ⟨r, hr⟩ x y hxy
  exact (hr x).trans (hxy ▸ (hr y).symm)

theorem fibers_visible {X O : Type} (p : X → O) (q : X → Prop) :
    ConstantOnFibers p q → Visible p q := by
  intro h
  refine ⟨fun o => ∃ x, p x = o ∧ q x, ?_⟩
  intro x
  constructor
  · intro hx
    exact ⟨x, rfl, hx⟩
  · rintro ⟨y, hy, hq⟩
    exact (h y x hy).mp hq

theorem visible_iff_fibers {X O : Type} (p : X → O) (q : X → Prop) :
    Visible p q ↔ ConstantOnFibers p q :=
  ⟨visible_fibers p q, fibers_visible p q⟩

theorem visible_unique_on_image {X O : Type} (p : X → O) (q : X → Prop)
    (r s : O → Prop) (hr : ∀ x, q x ↔ r (p x)) (hs : ∀ x, q x ↔ s (p x))
    (x : X) : r (p x) ↔ s (p x) := (hr x).symm.trans (hs x)

theorem visible_unique_covered {X O : Type} (p : X → O) (q : X → Prop)
    (r s : O → Prop) (hr : ∀ x, q x ↔ r (p x)) (hs : ∀ x, q x ↔ s (p x))
    (h : Covers p) : ∀ o, r o ↔ s o := by
  intro o
  obtain ⟨x, hx⟩ := h o
  exact hx ▸ visible_unique_on_image p q r s hr hs x

theorem restricted_mono {X O : Type} (p : X → O) (C D : X → Prop)
    (h : ∀ x, C x → D x) (o : O) : Restricted p C o → Restricted p D o := by
  rintro ⟨x, hc, hp⟩
  exact ⟨x, h x hc, hp⟩

theorem restricted_exists_iff {X O : Type} (p : X → O) (C : X → Prop)
    (r : O → Prop) : (∃ x, C x ∧ r (p x)) ↔ ∃ o, Restricted p C o ∧ r o := by
  constructor
  · rintro ⟨x, hc, hr⟩
    exact ⟨p x, ⟨x, hc, rfl⟩, hr⟩
  · rintro ⟨o, ⟨x, hc, hp⟩, hr⟩
    exact ⟨x, hc, hp ▸ hr⟩

theorem restricted_forall_iff {X O : Type} (p : X → O) (C : X → Prop)
    (r : O → Prop) : (∀ x, C x → r (p x)) ↔ ∀ o, Restricted p C o → r o := by
  constructor
  · intro h o
    rintro ⟨x, hc, hp⟩
    exact hp ▸ h x hc
  · intro h x hc
    exact h (p x) ⟨x, hc, rfl⟩

theorem restricted_intersection_oneway {X O : Type} (p : X → O) (C D : X → Prop)
    (o : O) : Restricted p (fun x => C x ∧ D x) o → Restricted p C o ∧ Restricted p D o := by
  rintro ⟨x, ⟨hc, hd⟩, hp⟩
  exact ⟨⟨x, hc, hp⟩, ⟨x, hd, hp⟩⟩

theorem restricted_intersection_common_of_inj {X O : Type} (p : X → O)
    (C D : X → Prop) (o : O) (hi : ∀ x y, p x = p y → x = y) :
    Restricted p C o ∧ Restricted p D o → Restricted p (fun x => C x ∧ D x) o := by
  rintro ⟨⟨x, hc, hx⟩, ⟨y, hd, hy⟩⟩
  have hxy := hi x y (hx.trans hy.symm)
  exact ⟨x, ⟨hc, hxy ▸ hd⟩, hx⟩

theorem complete_negative {X : Type} (E D : X → Prop)
    (h : DetectComplete E D) (x : X) : ¬ D x → ¬ E x :=
  fun hn he => hn (h x he)

theorem sound_positive {X : Type} (E D : X → Prop)
    (h : DetectSound E D) (x : X) : D x → E x := h x

theorem negative_implies_complete_classical {X : Type} (E D : X → Prop)
    (h : ∀ x, ¬ D x → ¬ E x) : DetectComplete E D := by
  intro x he
  exact Classical.byContradiction (fun hn => h x hn he)

theorem detection_equivalent {X : Type} (E D : X → Prop)
    (hc : DetectComplete E D) (hs : DetectSound E D) : ∀ x, E x ↔ D x :=
  fun x => ⟨hc x, hs x⟩

theorem scoped_negative {X : Type} (C E D : X → Prop)
    (h : ∀ x, C x → E x → D x)
    (hn : ∀ x, C x → ¬ D x) : ∀ x, C x → ¬ E x :=
  fun x hc he => hn x hc (h x hc he)

theorem family_negative {X I : Type} (E : X → Prop) (D : I → X → Prop)
    (h : ∀ x, E x → ∃ i, D i x) (x : X)
    (hn : ∀ i, ¬ D i x) : ¬ E x := by
  intro he
  obtain ⟨i, hi⟩ := h x he
  exact hn i hi

theorem partial_family_negative {X I : Type} (E : X → Prop) (D : I → X → Prop)
    (T : I → Prop) (x : X)
    (h : E x → ∃ i, T i ∧ D i x) (hn : ∀ i, T i → ¬ D i x) : ¬ E x := by
  intro he
  obtain ⟨i, ht, hd⟩ := h he
  exact hn i ht hd

def p0 : Unit → Unit := id
def p1 : Bool → Unit := fun _ => ()
def absent : Unit → Prop := fun _ => False
def hidden : Bool → Prop := fun b => b = true
theorem unit_covers : Covers p0 := fun o => ⟨o, rfl⟩
theorem bool_covers : Covers p1 := by intro o; cases o; exact ⟨true, rfl⟩

theorem same_observable_exists (r : Unit → Prop) :
    (∃ x, r (p0 x)) ↔ ∃ y, r (p1 y) :=
  (exists_pull_iff p0 r unit_covers).trans (exists_pull_iff p1 r bool_covers).symm

theorem same_observable_forall (r : Unit → Prop) :
    (∀ x, r (p0 x)) ↔ ∀ y, r (p1 y) :=
  (forall_pull_iff p0 r unit_covers).trans (forall_pull_iff p1 r bool_covers).symm

theorem hidden_exists : ∃ b, hidden b := ⟨true, rfl⟩
theorem absent_not_exists : ¬ ∃ x, absent x := by rintro ⟨_, hf⟩; exact hf
theorem hidden_not_visible : ¬ Visible p1 hidden := by
  intro h
  have hf := visible_fibers p1 hidden h true false rfl
  have he := hf.mp rfl
  change false = true at he
  contradiction

theorem no_uniform_existence_classifier :
    ¬ ∃ d : Unit → Prop, ((∃ x, absent x) ↔ d ()) ∧ ((∃ y, hidden y) ↔ d ()) := by
  rintro ⟨d, h0, h1⟩
  exact absent_not_exists (h0.mpr (h1.mp hidden_exists))

theorem no_left_inverse_p1 : ¬ ∃ f : Unit → Bool, ∀ b, f (p1 b) = b := by
  rintro ⟨f, h⟩
  have he : true = false := (h true).symm.trans (h false)
  contradiction

theorem separate_lifts_not_common :
    Restricted p1 hidden () ∧ Restricted p1 (fun b => b = false) () ∧
      ¬ Restricted p1 (fun b => hidden b ∧ b = false) () := by
  refine ⟨⟨true, rfl, rfl⟩, ⟨false, rfl, rfl⟩, ?_⟩
  rintro ⟨b, ⟨ht, hf⟩, _⟩
  have he : true = false := ht.symm.trans hf
  contradiction

theorem restricted_coverage_failure :
    Covers (id : Bool → Bool) ∧ ¬ Restricted id (fun b : Bool => b = true) false := by
  refine ⟨fun b => ⟨b, rfl⟩, ?_⟩
  rintro ⟨b, ht, hf⟩
  have he : true = false := ht.symm.trans hf
  contradiction

theorem incomplete_sound_negative : DetectSound (fun _ : Unit => True) (fun _ => False) ∧
    ¬ DetectComplete (fun _ : Unit => True) (fun _ => False) := by
  refine ⟨fun _ hf => False.elim hf, ?_⟩
  intro h
  exact h () trivial

theorem complete_unsound : DetectComplete (fun _ : Unit => False) (fun _ => True) ∧
    ¬ DetectSound (fun _ : Unit => False) (fun _ => True) := by
  refine ⟨fun _ _ => trivial, ?_⟩
  intro h
  exact h () trivial

theorem untested_positive : (∀ i : Bool, i = false → ¬ (i = true)) ∧
    (∃ i : Bool, i = true) := by
  refine ⟨?_, ⟨true, rfl⟩⟩
  intro i hf ht
  have he : false = true := hf.symm.trans ht
  contradiction

end Madhyamaka.Ch27V07
#print axioms Madhyamaka.Ch27V07.exists_pull_forward
#print axioms Madhyamaka.Ch27V07.exists_pull_backward
#print axioms Madhyamaka.Ch27V07.exists_pull_iff
#print axioms Madhyamaka.Ch27V07.forall_pull_backward
#print axioms Madhyamaka.Ch27V07.forall_pull_forward
#print axioms Madhyamaka.Ch27V07.forall_pull_iff
#print axioms Madhyamaka.Ch27V07.no_witness_pull_iff
#print axioms Madhyamaka.Ch27V07.coverage_from_exists
#print axioms Madhyamaka.Ch27V07.coverage_from_forall
#print axioms Madhyamaka.Ch27V07.visible_fibers
#print axioms Madhyamaka.Ch27V07.fibers_visible
#print axioms Madhyamaka.Ch27V07.visible_iff_fibers
#print axioms Madhyamaka.Ch27V07.visible_unique_on_image
#print axioms Madhyamaka.Ch27V07.visible_unique_covered
#print axioms Madhyamaka.Ch27V07.restricted_mono
#print axioms Madhyamaka.Ch27V07.restricted_exists_iff
#print axioms Madhyamaka.Ch27V07.restricted_forall_iff
#print axioms Madhyamaka.Ch27V07.restricted_intersection_oneway
#print axioms Madhyamaka.Ch27V07.restricted_intersection_common_of_inj
#print axioms Madhyamaka.Ch27V07.complete_negative
#print axioms Madhyamaka.Ch27V07.sound_positive
#print axioms Madhyamaka.Ch27V07.negative_implies_complete_classical
#print axioms Madhyamaka.Ch27V07.detection_equivalent
#print axioms Madhyamaka.Ch27V07.scoped_negative
#print axioms Madhyamaka.Ch27V07.family_negative
#print axioms Madhyamaka.Ch27V07.partial_family_negative
#print axioms Madhyamaka.Ch27V07.unit_covers
#print axioms Madhyamaka.Ch27V07.bool_covers
#print axioms Madhyamaka.Ch27V07.same_observable_exists
#print axioms Madhyamaka.Ch27V07.same_observable_forall
#print axioms Madhyamaka.Ch27V07.hidden_exists
#print axioms Madhyamaka.Ch27V07.absent_not_exists
#print axioms Madhyamaka.Ch27V07.hidden_not_visible
#print axioms Madhyamaka.Ch27V07.no_uniform_existence_classifier
#print axioms Madhyamaka.Ch27V07.no_left_inverse_p1
#print axioms Madhyamaka.Ch27V07.separate_lifts_not_common
#print axioms Madhyamaka.Ch27V07.restricted_coverage_failure
#print axioms Madhyamaka.Ch27V07.incomplete_sound_negative
#print axioms Madhyamaka.Ch27V07.complete_unsound
#print axioms Madhyamaka.Ch27V07.untested_positive
