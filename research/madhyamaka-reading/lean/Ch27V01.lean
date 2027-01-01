import Lean
namespace Madhyamaka.Ch27V01
#eval Lean.versionString

def FiberConstant {X O : Type} (r : X → O) (P : X → Prop) : Prop :=
  ∀ x y, r x = r y → (P x ↔ P y)

def Factors {X O : Type} (r : X → O) (P : X → Prop) : Prop :=
  ∃ Q : O → Prop, ∀ x, P x ↔ Q (r x)

def Possible {X O : Type} (r : X → O) (P : X → Prop) (o : O) : Prop :=
  ∃ x, r x = o ∧ P x

def Certain {X O : Type} (r : X → O) (P : X → Prop) (o : O) : Prop :=
  ∀ x, r x = o → P x

def Realized {X O : Type} (r : X → O) (o : O) : Prop :=
  ∃ x, r x = o

def Ambiguous {X O : Type} (r : X → O) (P : X → Prop) (o : O) : Prop :=
  Possible r P o ∧ Possible r (fun x => ¬ P x) o

def Refines {X A B : Type} (r : X → A) (s : X → B) : Prop :=
  ∀ x y, s x = s y → r x = r y

def SoundDecision {X O : Type} (r : X → O) (P : X → Prop)
    (d : O → Option Bool) : Prop :=
  (∀ x, d (r x) = some true → P x) ∧
  (∀ x, d (r x) = some false → ¬ P x)

theorem factor_implies_constant {X O : Type} {r : X → O} {P : X → Prop}
    (h : Factors r P) : FiberConstant r P := by
  rcases h with ⟨Q, hQ⟩
  intro x y e
  rw [hQ x, hQ y, e]

theorem constant_implies_factor {X O : Type} {r : X → O} {P : X → Prop}
    (h : FiberConstant r P) : Factors r P := by
  refine ⟨Possible r P, ?_⟩
  intro x
  constructor
  · intro hp
    exact ⟨x, rfl, hp⟩
  · rintro ⟨y, e, hy⟩
    exact (h y x e).mp hy

theorem factor_iff_constant {X O : Type} {r : X → O} {P : X → Prop} :
    Factors r P ↔ FiberConstant r P :=
  ⟨factor_implies_constant, constant_implies_factor⟩

theorem certain_possible_of_realized {X O : Type} {r : X → O} {P : X → Prop} {o : O}
    (hr : Realized r o) (hc : Certain r P o) : Possible r P o := by
  rcases hr with ⟨x, hx⟩
  exact ⟨x, hx, hc x hx⟩

theorem realized_of_possible {X O : Type} {r : X → O} {P : X → Prop} {o : O}
    (h : Possible r P o) : Realized r o := by
  rcases h with ⟨x, hx, _⟩
  exact ⟨x, hx⟩

theorem positive_excludes_negative_certainty {X O : Type} {r : X → O} {P : X → Prop} {o : O}
    (h : Possible r P o) : ¬ Certain r (fun x => ¬ P x) o := by
  rintro hc
  rcases h with ⟨x, hx, hp⟩
  exact hc x hx hp

theorem negative_excludes_positive_certainty {X O : Type} {r : X → O} {P : X → Prop} {o : O}
    (h : Possible r (fun x => ¬ P x) o) : ¬ Certain r P o := by
  intro hc
  rcases h with ⟨x, hx, hp⟩
  exact hp (hc x hx)

theorem ambiguity_excludes_both {X O : Type} {r : X → O} {P : X → Prop} {o : O}
    (h : Ambiguous r P o) :
    ¬ Certain r P o ∧ ¬ Certain r (fun x => ¬ P x) o :=
  ⟨negative_excludes_positive_certainty h.2, positive_excludes_negative_certainty h.1⟩

theorem constant_excludes_ambiguity {X O : Type} {r : X → O} {P : X → Prop}
    (h : FiberConstant r P) (o : O) : ¬ Ambiguous r P o := by
  rintro ⟨⟨x, hx, hp⟩, ⟨y, hy, hn⟩⟩
  exact hn ((h x y (hx.trans hy.symm)).mp hp)

theorem no_ambiguity_implies_constant {X O : Type} {r : X → O} {P : X → Prop}
    (h : ∀ o, ¬ Ambiguous r P o) : FiberConstant r P := by
  classical
  intro x y e
  constructor
  · intro hp
    by_cases hy : P y
    · exact hy
    · exact False.elim (h (r x) ⟨⟨x,rfl,hp⟩,⟨y,e.symm,hy⟩⟩)
  · intro hp
    by_cases hx : P x
    · exact hx
    · exact False.elim (h (r x) ⟨⟨y,e.symm,hp⟩,⟨x,rfl,hx⟩⟩)

theorem constant_iff_no_ambiguity {X O : Type} {r : X → O} {P : X → Prop} :
    FiberConstant r P ↔ ∀ o, ¬ Ambiguous r P o :=
  ⟨constant_excludes_ambiguity, no_ambiguity_implies_constant⟩

theorem missing_both_vacuous {X O : Type} {r : X → O} {P : X → Prop} {o : O}
    (h : ¬ Realized r o) : Certain r P o ∧ Certain r (fun x => ¬ P x) o := by
  constructor
  · intro x hx
    exact False.elim (h ⟨x,hx⟩)
  · intro x hx
    exact False.elim (h ⟨x,hx⟩)

theorem realized_not_both_certain {X O : Type} {r : X → O} {P : X → Prop} {o : O}
    (h : Realized r o) : ¬ (Certain r P o ∧ Certain r (fun x => ¬ P x) o) := by
  rintro ⟨hp, hn⟩
  rcases h with ⟨x,hx⟩
  exact hn x hx (hp x hx)

theorem ambiguity_forces_hold {X O : Type} {r : X → O} {P : X → Prop}
    {d : O → Option Bool} (hs : SoundDecision r P d) {o : O}
    (ha : Ambiguous r P o) : d o = none := by
  cases hd : d o with
  | none => rfl
  | some b =>
    cases b
    · rcases ha.1 with ⟨x,hx,hp⟩
      exact False.elim (hs.2 x (by simpa [hx] using hd) hp)
    · rcases ha.2 with ⟨x,hx,hn⟩
      exact False.elim (hn (hs.1 x (by simpa [hx] using hd)))

theorem refine_constant {X A B : Type} {r : X → A} {s : X → B} {P : X → Prop}
    (hs : Refines r s) (hp : FiberConstant r P) : FiberConstant s P := by
  intro x y e
  exact hp x y (hs x y e)

theorem pair_refines_left {X A B : Type} (r : X → A) (s : X → B) :
    Refines r (fun x => (r x, s x)) := by
  intro x y e
  exact congrArg Prod.fst e

theorem pair_refines_right {X A B : Type} (r : X → A) (s : X → B) :
    Refines s (fun x => (r x, s x)) := by
  intro x y e
  exact congrArg Prod.snd e

theorem refinement_trans {X A B C : Type} {r : X → A} {s : X → B} {t : X → C}
    (h : Refines r s) (k : Refines s t) : Refines r t := by
  intro x y e
  exact h x y (k x y e)

theorem duplicate_window_no_gain {X A B : Type} (r : X → A) (g : A → B) :
    Refines (fun x => (r x, g (r x))) r := by
  intro x y e
  exact congrArg (fun a => (a, g a)) e

theorem duplicate_window_constant_iff {X A B : Type} (r : X → A) (g : A → B) (P : X → Prop) :
    FiberConstant (fun x => (r x, g (r x))) P ↔ FiberConstant r P :=
  ⟨refine_constant (duplicate_window_no_gain r g), refine_constant (pair_refines_left r (fun x => g (r x)))⟩

theorem joint_constant_of_separation {X A B : Type} (r : X → A) (s : X → B) (P : X → Prop)
    (h : ∀ x y, r x = r y → s x = s y → (P x ↔ P y)) :
    FiberConstant (fun x => (r x, s x)) P := by
  intro x y e
  exact h x y (congrArg Prod.fst e) (congrArg Prod.snd e)

theorem downstream_no_recovery {X Y O : Type} (f : X → Y) (g : Y → O) (P : X → Prop)
    {x y : X} (e : f x = f y) (hp : P x) (hn : ¬ P y) :
    Ambiguous (fun a => g (f a)) P (g (f x)) := by
  exact ⟨⟨x,rfl,hp⟩,⟨y,(congrArg g e).symm,hn⟩⟩

theorem downstream_factor_implies_upstream_factor {X Y O : Type}
    (f : X → Y) (g : Y → O) (P : X → Prop)
    (h : Factors (fun x => g (f x)) P) : Factors f P := by
  rcases h with ⟨Q,hq⟩
  exact ⟨fun y => Q (g y), hq⟩

theorem left_inverse_requires_injective {X Y : Type} (f : X → Y) (g : Y → X)
    (h : ∀ x, g (f x) = x) {x y : X} (e : f x = f y) : x = y :=
  (h x).symm.trans ((congrArg g e).trans (h y))

theorem no_left_inverse_of_collision {X Y : Type} (f : X → Y) {x y : X}
    (e : f x = f y) (hne : x ≠ y) : ¬ ∃ g : Y → X, ∀ a, g (f a) = a := by
  rintro ⟨g,h⟩
  exact hne (left_inverse_requires_injective f g h e)

theorem observable_invariance_not_identity :
    ∃ f : Bool → Bool, f false = f true ∧ false ≠ true :=
  ⟨fun _ => false, rfl, by decide⟩

theorem continuity_with_change :
    ∃ f : Bool → Bool, f false = true ∧ false ≠ true :=
  ⟨fun b => !b, rfl, by decide⟩

theorem incompatible_past_no_total_classifier {X O : Type} (r : X → O) (P : X → Prop)
    {x y : X} (e : r x = r y) (hp : P x) (hn : ¬ P y) :
    ¬ ∃ d : O → Bool, ∀ a, P a ↔ d (r a) = true := by
  rintro ⟨d, hd⟩
  have hx := (hd x).mp hp
  rw [e] at hx
  exact hn ((hd y).mpr hx)

theorem record_collision_but_independent_archive :
    ∃ r : Bool → Bool, ∃ s : Bool → Bool,
      Ambiguous r (fun x => x = true) false ∧
      FiberConstant (fun x => (r x,s x)) (fun x => x = true) := by
  refine ⟨fun _ => false, id, ?_, ?_⟩
  · exact ⟨⟨true,rfl,rfl⟩,⟨false,rfl,by decide⟩⟩
  · intro x y e
    have h : x = y := congrArg Prod.snd e
    rw [h]

theorem current_record_not_past_truth :
    ∃ r : Bool → Bool, r false = true ∧ false ≠ true :=
  ⟨fun _ => true, rfl, by decide⟩

theorem missing_is_not_negative_evidence :
    ∃ r : Bool → Option Bool, r true = none ∧ r false = none ∧ true ≠ false :=
  ⟨fun _ => none,rfl,rfl,by decide⟩

theorem joint_windows_not_single : 
    ∃ r s : Bool × Bool → Bool, ∃ P : Bool × Bool → Prop,
      ¬ FiberConstant r P ∧ ¬ FiberConstant s P ∧
      FiberConstant (fun x => (r x,s x)) P := by
  refine ⟨Prod.fst, Prod.snd, fun x => x.1 = x.2, ?_, ?_, ?_⟩
  · intro h
    exact (by decide : (false : Bool) ≠ true) ((h (false,false) (false,true) rfl).mp rfl)
  · intro h
    exact (by decide : (true : Bool) ≠ false) ((h (false,false) (true,false) rfl).mp rfl)
  · intro x y e
    have h : x = y := Prod.ext (congrArg Prod.fst e) (congrArg Prod.snd e)
    rw [h]

theorem factor_unique_on_realized {X O : Type} (r : X → O) (P : X → Prop)
    (Q R : O → Prop) (hq : ∀ x, P x ↔ Q (r x)) (hr : ∀ x, P x ↔ R (r x))
    {o : O} (ho : Realized r o) : Q o ↔ R o := by
  rcases ho with ⟨x, hx⟩
  rw [← hx]
  exact (hq x).symm.trans (hr x)

theorem pair_separation_iff {X A B : Type} (r : X → A) (s : X → B) (P : X → Prop) :
    FiberConstant (fun x => (r x, s x)) P ↔
    ∀ x y, r x = r y → P x → ¬ P y → s x ≠ s y := by
  classical
  constructor
  · intro h x y er hp hn es
    exact hn ((h x y (Prod.ext er es)).mp hp)
  · intro h x y e
    have er := congrArg Prod.fst e
    have es := congrArg Prod.snd e
    constructor
    · intro hp
      by_cases hy : P y
      · exact hy
      · exact False.elim (h x y er hp hy es)
    · intro hp
      by_cases hx : P x
      · exact hx
      · exact False.elim (h y x er.symm hp hx es.symm)

end Madhyamaka.Ch27V01
#print axioms Madhyamaka.Ch27V01.factor_implies_constant
#print axioms Madhyamaka.Ch27V01.constant_implies_factor
#print axioms Madhyamaka.Ch27V01.factor_iff_constant
#print axioms Madhyamaka.Ch27V01.certain_possible_of_realized
#print axioms Madhyamaka.Ch27V01.realized_of_possible
#print axioms Madhyamaka.Ch27V01.positive_excludes_negative_certainty
#print axioms Madhyamaka.Ch27V01.negative_excludes_positive_certainty
#print axioms Madhyamaka.Ch27V01.ambiguity_excludes_both
#print axioms Madhyamaka.Ch27V01.constant_excludes_ambiguity
#print axioms Madhyamaka.Ch27V01.no_ambiguity_implies_constant
#print axioms Madhyamaka.Ch27V01.constant_iff_no_ambiguity
#print axioms Madhyamaka.Ch27V01.missing_both_vacuous
#print axioms Madhyamaka.Ch27V01.realized_not_both_certain
#print axioms Madhyamaka.Ch27V01.ambiguity_forces_hold
#print axioms Madhyamaka.Ch27V01.refine_constant
#print axioms Madhyamaka.Ch27V01.pair_refines_left
#print axioms Madhyamaka.Ch27V01.pair_refines_right
#print axioms Madhyamaka.Ch27V01.refinement_trans
#print axioms Madhyamaka.Ch27V01.duplicate_window_no_gain
#print axioms Madhyamaka.Ch27V01.duplicate_window_constant_iff
#print axioms Madhyamaka.Ch27V01.joint_constant_of_separation
#print axioms Madhyamaka.Ch27V01.downstream_no_recovery
#print axioms Madhyamaka.Ch27V01.downstream_factor_implies_upstream_factor
#print axioms Madhyamaka.Ch27V01.left_inverse_requires_injective
#print axioms Madhyamaka.Ch27V01.no_left_inverse_of_collision
#print axioms Madhyamaka.Ch27V01.observable_invariance_not_identity
#print axioms Madhyamaka.Ch27V01.continuity_with_change
#print axioms Madhyamaka.Ch27V01.incompatible_past_no_total_classifier
#print axioms Madhyamaka.Ch27V01.record_collision_but_independent_archive
#print axioms Madhyamaka.Ch27V01.current_record_not_past_truth
#print axioms Madhyamaka.Ch27V01.missing_is_not_negative_evidence
#print axioms Madhyamaka.Ch27V01.joint_windows_not_single
#print axioms Madhyamaka.Ch27V01.factor_unique_on_realized
#print axioms Madhyamaka.Ch27V01.pair_separation_iff
