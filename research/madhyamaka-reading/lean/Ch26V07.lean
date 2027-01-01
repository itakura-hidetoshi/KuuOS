import Lean
namespace Madhyamaka.Ch26V07
-- Distinguish evidence provenance, multiplicity, aggregate and joint effects.
def Join {A : Type} (p q : A → Prop) (x : A) := p x ∨ q x
def Incl {A : Type} (p q : A → Prop) := ∀ x, p x → q x
theorem join_left {A : Type} (p q : A → Prop) : Incl p (Join p q) :=
  fun _ h => Or.inl h
theorem join_right {A : Type} (p q : A → Prop) : Incl q (Join p q) :=
  fun _ h => Or.inr h
theorem join_least {A : Type} {p q r : A → Prop} (hp : Incl p r) (hq : Incl q r) :
    Incl (Join p q) r := fun x h => h.elim (hp x) (hq x)
theorem join_idempotent {A : Type} (p : A → Prop) (x : A) :
    Join p p x ↔ p x := ⟨fun h => h.elim id id, Or.inl⟩
theorem join_comm {A : Type} (p q : A → Prop) (x : A) :
    Join p q x ↔ Join q p x := ⟨fun h => h.elim Or.inr Or.inl, fun h => h.elim Or.inr Or.inl⟩
theorem join_assoc {A : Type} (p q r : A → Prop) (x : A) :
    Join (Join p q) r x ↔ Join p (Join q r) x := by
  unfold Join
  exact or_assoc
def Count (x y : Bool) : Nat := (if x then 1 else 0) + (if y then 1 else 0)
def SameRoot (x y : Bool) : Bool := x == y
theorem repeat_report_count : ([true,true] : List Bool).length = 2 := rfl
theorem same_root_duplicate : SameRoot true true = true := rfl
theorem equal_report_count_different_root :
    ([true,true] : List Bool).length = ([true,false] : List Bool).length ∧
    SameRoot true true ≠ SameRoot true false := by decide
def Factors {A B C : Type} (o : A → B) (f : A → C) :=
  ∃ d : B → C, ∀ x, d (o x) = f x
theorem factor_fiber {A B C : Type} {o : A → B} {f : A → C}
    (h : Factors o f) {x y : A} (e : o x = o y) : f x = f y := by
  obtain ⟨d,hd⟩ := h
  rw [← hd x, ← hd y,e]
theorem collision_blocks {A B C : Type} {o : A → B} {f : A → C}
    {x y : A} (e : o x = o y) (n : f x ≠ f y) : ¬ Factors o f :=
  fun h => n (factor_fiber h e)
theorem count_cannot_identify_shared_source : ¬ Factors
    (fun p : Bool × Bool => ([p.1,p.2] : List Bool).length)
    (fun p => SameRoot p.1 p.2) :=
  collision_blocks (x := (true,true)) (y := (true,false)) rfl (by decide)
theorem equal_count_different_component : Count true false = Count false true ∧
    (true : Bool) ≠ false := by decide
theorem count_cannot_identify_first : ¬ Factors
    (fun p : Bool × Bool => Count p.1 p.2) Prod.fst :=
  collision_blocks (x := (true,false)) (y := (false,true)) rfl (by decide)
theorem factor_on_section {A B C : Type} {o : A → B} {f : A → C}
    (s : B → A) (hs : ∀ b, o (s b) = b)
    (hf : ∀ x y, o x = o y → f x = f y) : Factors o f :=
  ⟨fun b => f (s b),fun x => hf _ _ (hs (o x))⟩
-- Grounded least closure includes joint support, not only unary edges.
inductive Derives {A : Type} (roots : A → Prop) (edge : A → A → Prop)
    (joint : A → A → A → Prop) : A → Prop
  | root {a} : roots a → Derives roots edge joint a
  | unary {a b} : Derives roots edge joint a → edge a b → Derives roots edge joint b
  | binary {a b c} : Derives roots edge joint a → Derives roots edge joint b →
      joint a b c → Derives roots edge joint c

theorem closure_mono {A : Type} {r s : A → Prop} {e : A → A → Prop}
    {j : A → A → A → Prop} (h : Incl r s) {x : A} (d : Derives r e j x) :
    Derives s e j x := by
  induction d with
  | root hr => exact .root (h _ hr)
  | unary _ he ih => exact .unary ih he
  | binary _ _ hj ih1 ih2 => exact .binary ih1 ih2 hj
theorem closure_least {A : Type} {r p : A → Prop} {e : A → A → Prop}
    {j : A → A → A → Prop} (hr : Incl r p)
    (he : ∀ a b, p a → e a b → p b)
    (hj : ∀ a b c, p a → p b → j a b c → p c)
    {x : A} (d : Derives r e j x) : p x := by
  induction d with
  | root h => exact hr _ h
  | unary _ h ih => exact he _ _ ih h
  | binary _ _ h ih1 ih2 => exact hj _ _ _ ih1 ih2 h
theorem closure_has_root {A : Type} {r : A → Prop} {e : A → A → Prop}
    {j : A → A → A → Prop} {x : A} (d : Derives r e j x) : ∃ y, r y := by
  induction d with
  | root h => exact ⟨_,h⟩
  | unary _ _ ih => exact ih
  | binary _ _ _ ih1 _ => exact ih1
theorem closure_empty {A : Type} {e : A → A → Prop} {j : A → A → A → Prop}
    (x : A) : ¬ Derives (fun _ => False) e j x := by
  intro d
  obtain ⟨_,h⟩ := closure_has_root d
  exact h
theorem closure_union_contains_left {A : Type} {r s : A → Prop}
    {e : A → A → Prop} {j : A → A → A → Prop} {x : A}
    (d : Derives r e j x) : Derives (Join r s) e j x := closure_mono (join_left r s) d
theorem closure_union_contains_right {A : Type} {r s : A → Prop}
    {e : A → A → Prop} {j : A → A → A → Prop} {x : A}
    (d : Derives s e j x) : Derives (Join r s) e j x := closure_mono (join_right r s) d
inductive Node where | a | b | z deriving DecidableEq
def LeftRoot (x : Node) := x = .a
def RightRoot (x : Node) := x = .b
def NoEdge (_ _ : Node) : Prop := False
def JointRule (x y w : Node) : Prop := x = .a ∧ y = .b ∧ w = .z
theorem left_cannot_derive_b : ¬ Derives LeftRoot NoEdge JointRule Node.b := by
  intro d
  cases d with
  | root h => exact (by decide : Node.b ≠ Node.a) h
  | unary _ h => exact h
  | binary _ _ h => exact (by decide : Node.b ≠ Node.z) h.2.2
theorem right_cannot_derive_a : ¬ Derives RightRoot NoEdge JointRule Node.a := by
  intro d
  cases d with
  | root h => exact (by decide : Node.a ≠ Node.b) h
  | unary _ h => exact h
  | binary _ _ h => exact (by decide : Node.a ≠ Node.z) h.2.2
theorem left_cannot_derive_z : ¬ Derives LeftRoot NoEdge JointRule Node.z := by
  intro d
  cases d with
  | root h => exact (by decide : Node.z ≠ Node.a) h
  | unary _ h => exact h
  | binary da db h => rw [h.2.1] at db; exact left_cannot_derive_b db
theorem right_cannot_derive_z : ¬ Derives RightRoot NoEdge JointRule Node.z := by
  intro d
  cases d with
  | root h => exact (by decide : Node.z ≠ Node.b) h
  | unary _ h => exact h
  | binary da db h => rw [h.1] at da; exact right_cannot_derive_a da
theorem union_derives_z : Derives (Join LeftRoot RightRoot) NoEdge JointRule Node.z :=
  .binary (.root (Or.inl rfl)) (.root (Or.inr rfl)) ⟨rfl,rfl,rfl⟩
theorem closure_not_distributive :
    Derives (Join LeftRoot RightRoot) NoEdge JointRule Node.z ∧
    ¬ (Derives LeftRoot NoEdge JointRule Node.z ∨ Derives RightRoot NoEdge JointRule Node.z) :=
  ⟨union_derives_z, fun h => h.elim left_cannot_derive_z right_cannot_derive_z⟩
-- Observational windows may be chosen from hypotheses already accepted.
def Selected (a b : Bool) := a = b
def J (a b : Bool) := a && b
def O (a b : Bool) := a || b
theorem selected_agreement (a b : Bool) (h : Selected a b) : J a b = O a b := by
  change a = b at h
  subst b
  cases a <;> rfl
theorem disagreement_off_window : J true false ≠ O true false ∧ ¬ Selected true false := by unfold Selected; decide
theorem selected_not_global : (∀ a b, Selected a b → J a b = O a b) ∧
    ¬ (∀ a b, J a b = O a b) :=
  ⟨selected_agreement,fun h => disagreement_off_window.1 (h true false)⟩
theorem selected_preserves_both_outcomes :
    Selected true true ∧ Selected false false ∧ J true true = true ∧ J false false = false :=
  ⟨rfl,rfl,rfl,rfl⟩
def ObservationsAgree {A B : Type} (p : A → Prop) (f g : A → B) :=
  ∀ x, p x → f x = g x
theorem restrict_agreement {A B : Type} {p q : A → Prop} {f g : A → B}
    (h : ObservationsAgree q f g) (i : Incl p q) : ObservationsAgree p f g :=
  fun x hx => h x (i x hx)
theorem cover_agreement {A B : Type} {p q : A → Prop} {f g : A → B}
    (h : ObservationsAgree p f g) (k : ObservationsAgree q f g)
    (cover : ∀ x, p x ∨ q x) (x : A) : f x = g x :=
  (cover x).elim (h x) (k x)
theorem counterexample_needs_new_window {A B : Type} {p : A → Prop} {f g : A → B}
    (h : ObservationsAgree p f g) {x : A} (n : f x ≠ g x) : ¬ p x :=
  fun hp => n (h x hp)
-- A scalar additive representation cannot capture a pure two-way interaction.
theorem pure_interaction_not_additive :
    ¬ ∃ f g : Bool → Nat, ∀ a b, f a + g b = (if J a b then 1 else 0) := by
  intro h
  obtain ⟨f,g,h⟩ := h
  have h00 := h false false
  have h10 := h true false
  have h01 := h false true
  have h11 := h true true
  simp [J] at h00 h10 h01 h11
  omega
def corr : List (Bool × Bool) := [(false,false),(true,true)]
def anti : List (Bool × Bool) := [(false,true),(true,false)]
theorem same_marginal_different_joint :
    (corr.filter (fun p => p.1)).length = (anti.filter (fun p => p.1)).length ∧
    (corr.filter (fun p => p.2)).length = (anti.filter (fun p => p.2)).length ∧
    (corr.filter (fun p => p.1 && p.2)).length ≠ (anti.filter (fun p => p.1 && p.2)).length := by decide
-- The support result is relative to this chosen rule system.
theorem joint_rule_retraction : ¬ Derives (Join LeftRoot RightRoot) NoEdge
    (fun _ _ _ => False) Node.z := by
  intro d
  cases d with
  | root h =>
    exact h.elim (by decide : Node.z ≠ Node.a) (by decide : Node.z ≠ Node.b)
  | unary _ h => exact h
  | binary _ _ h => exact h
-- Different report identifiers may depend on the same latent bit.
def readRoot (_ : Bool) (latent : Bool) := latent
theorem distinct_tags_same_latent (v : Bool) :
    (false : Bool) ≠ true ∧ readRoot false v = readRoot true v := ⟨by decide,rfl⟩
theorem pairwise_constraints_individually :
    (∃ a b : Bool, a = b) ∧ (∃ b c : Bool, b = c) ∧ (∃ a c : Bool, a ≠ c) :=
  ⟨⟨false,false,rfl⟩,⟨true,true,rfl⟩,⟨false,true,by decide⟩⟩
theorem even_two_constraints_can_hold :
    (∃ a b c : Bool, a = b ∧ b = c) ∧
    (∃ a b c : Bool, a = b ∧ a ≠ c) ∧
    (∃ a b c : Bool, b = c ∧ a ≠ c) :=
  ⟨⟨false,false,false,rfl,rfl⟩,⟨false,false,true,rfl,by decide⟩,⟨false,true,true,rfl,by decide⟩⟩
theorem no_global_assignment :
    ¬ ∃ a b c : Bool, a = b ∧ b = c ∧ a ≠ c := by
  intro h
  obtain ⟨a,b,c,hab,hbc,hac⟩ := h
  exact hac (hab.trans hbc)
theorem refinement_preserves_distinction {A B C : Type} {old : A → B} {newer : A → C}
    (h : Factors newer old) {x y : A} (n : old x ≠ old y) : newer x ≠ newer y :=
  fun e => n (factor_fiber h e)
theorem refinement_selective_not_full : ¬ Factors
    (fun p : Bool × Bool => p.1) (fun p => p.2) :=
  collision_blocks (x := (false,false)) (y := (false,true)) rfl (by decide)
def fairPairs : List (Bool × Bool) := [(false,false),(false,true),(true,false),(true,true)]
def selectedPairs := fairPairs.filter (fun p => p.1 == p.2)
theorem selected_size : selectedPairs.length = 2 := by decide
theorem selected_match_count :
    (selectedPairs.filter (fun p => p.1 == p.2)).length = 2 := by decide
theorem unselected_match_count : (fairPairs.filter (fun p => p.1 == p.2)).length = 2 ∧
    fairPairs.length = 4 := by decide
theorem selected_marginals :
    (selectedPairs.filter (fun p => p.1)).length = 1 ∧
    (selectedPairs.filter (fun p => p.2)).length = 1 := by decide
end Madhyamaka.Ch26V07
#eval Lean.versionString
#print axioms Madhyamaka.Ch26V07.join_left
#print axioms Madhyamaka.Ch26V07.join_right
#print axioms Madhyamaka.Ch26V07.join_least
#print axioms Madhyamaka.Ch26V07.join_idempotent
#print axioms Madhyamaka.Ch26V07.join_comm
#print axioms Madhyamaka.Ch26V07.join_assoc
#print axioms Madhyamaka.Ch26V07.repeat_report_count
#print axioms Madhyamaka.Ch26V07.same_root_duplicate
#print axioms Madhyamaka.Ch26V07.equal_report_count_different_root
#print axioms Madhyamaka.Ch26V07.factor_fiber
#print axioms Madhyamaka.Ch26V07.collision_blocks
#print axioms Madhyamaka.Ch26V07.count_cannot_identify_shared_source
#print axioms Madhyamaka.Ch26V07.equal_count_different_component
#print axioms Madhyamaka.Ch26V07.count_cannot_identify_first
#print axioms Madhyamaka.Ch26V07.factor_on_section
#print axioms Madhyamaka.Ch26V07.closure_mono
#print axioms Madhyamaka.Ch26V07.closure_least
#print axioms Madhyamaka.Ch26V07.closure_has_root
#print axioms Madhyamaka.Ch26V07.closure_empty
#print axioms Madhyamaka.Ch26V07.closure_union_contains_left
#print axioms Madhyamaka.Ch26V07.closure_union_contains_right
#print axioms Madhyamaka.Ch26V07.left_cannot_derive_b
#print axioms Madhyamaka.Ch26V07.right_cannot_derive_a
#print axioms Madhyamaka.Ch26V07.left_cannot_derive_z
#print axioms Madhyamaka.Ch26V07.right_cannot_derive_z
#print axioms Madhyamaka.Ch26V07.union_derives_z
#print axioms Madhyamaka.Ch26V07.closure_not_distributive
#print axioms Madhyamaka.Ch26V07.selected_agreement
#print axioms Madhyamaka.Ch26V07.disagreement_off_window
#print axioms Madhyamaka.Ch26V07.selected_not_global
#print axioms Madhyamaka.Ch26V07.selected_preserves_both_outcomes
#print axioms Madhyamaka.Ch26V07.restrict_agreement
#print axioms Madhyamaka.Ch26V07.cover_agreement
#print axioms Madhyamaka.Ch26V07.counterexample_needs_new_window
#print axioms Madhyamaka.Ch26V07.pure_interaction_not_additive
#print axioms Madhyamaka.Ch26V07.same_marginal_different_joint
#print axioms Madhyamaka.Ch26V07.joint_rule_retraction
#print axioms Madhyamaka.Ch26V07.distinct_tags_same_latent
#print axioms Madhyamaka.Ch26V07.pairwise_constraints_individually
#print axioms Madhyamaka.Ch26V07.even_two_constraints_can_hold
#print axioms Madhyamaka.Ch26V07.no_global_assignment
#print axioms Madhyamaka.Ch26V07.refinement_preserves_distinction
#print axioms Madhyamaka.Ch26V07.refinement_selective_not_full
#print axioms Madhyamaka.Ch26V07.selected_size
#print axioms Madhyamaka.Ch26V07.selected_match_count
#print axioms Madhyamaka.Ch26V07.unselected_match_count
#print axioms Madhyamaka.Ch26V07.selected_marginals
