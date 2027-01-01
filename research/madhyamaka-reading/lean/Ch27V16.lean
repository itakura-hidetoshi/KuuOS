import Lean
namespace Madhyamaka.Ch27V16
#eval Lean.versionString

def Compose {A B C : Type} (r : A → B → Prop) (s : B → C → Prop) (x : A) (z : C) :=
  ∃ y, r x y ∧ s y z
def DisjointLink {A B : Type} (r : A → B → Prop) := ∀ x y, ¬ r x y
def Subrel {A B : Type} (r s : A → B → Prop) := ∀ x y, r x y → s x y

theorem compose_intro {A B C : Type} (r : A → B → Prop) (s : B → C → Prop)
    (x : A) (y : B) (z : C) (h : r x y) (k : s y z) : Compose r s x z :=
  ⟨y,h,k⟩

theorem compose_left_cut {A B C : Type} (r : A → B → Prop) (s : B → C → Prop)
    (h : DisjointLink r) (x : A) (z : C) : ¬ Compose r s x z := by
  intro ⟨y,hy,_⟩
  exact h x y hy

theorem compose_right_cut {A B C : Type} (r : A → B → Prop) (s : B → C → Prop)
    (h : DisjointLink s) (x : A) (z : C) : ¬ Compose r s x z := by
  intro ⟨y,_,hz⟩
  exact h y z hz

theorem compose_assoc {A B C D : Type} (r : A → B → Prop) (s : B → C → Prop)
    (t : C → D → Prop) (a : A) (d : D) :
    Compose (Compose r s) t a d ↔ Compose r (Compose s t) a d := by
  constructor
  · intro ⟨c,⟨b,hr,hs⟩,ht⟩
    exact ⟨b,hr,⟨c,hs,ht⟩⟩
  · intro ⟨b,hr,⟨c,hs,ht⟩⟩
    exact ⟨c,⟨b,hr,hs⟩,ht⟩

theorem compose_mono {A B C : Type} (r r' : A → B → Prop) (s s' : B → C → Prop)
    (hr : Subrel r r') (hs : Subrel s s') (x : A) (z : C) :
    Compose r s x z → Compose r' s' x z := by
  intro ⟨y,h,k⟩
  exact ⟨y,hr x y h,hs y z k⟩

theorem both_local_no_shared_middle :
    (∃ y : Bool, y = false) ∧ (∃ y : Bool, y = true) ∧
    ¬ Compose (fun (_ : Unit) y => y = false) (fun y (_ : Unit) => y = true) () () := by
  refine ⟨⟨false,rfl⟩,⟨true,rfl⟩,?_⟩
  intro ⟨y,h,k⟩
  have e : false = true := h.symm.trans k
  cases e

theorem same_mid_key_not_join :
    ∃ (k : Bool → Unit) (y z : Bool),
      k y = k z ∧ y ≠ z ∧ ¬ (∃ w, w = y ∧ w = z) := by
  refine ⟨fun _ => (),false,true,rfl,by decide,?_⟩
  intro ⟨w,h,g⟩
  have e := h.symm.trans g
  cases e

inductive Reach {A : Type} (r : A → A → Prop) : A → A → Prop where
  | refl (x : A) : Reach r x x
  | step {x y z : A} : Reach r x y → r y z → Reach r x z

theorem reach_edge {A : Type} (r : A → A → Prop) (x y : A) (h : r x y) :
    Reach r x y := .step (.refl x) h

theorem reach_trans {A : Type} (r : A → A → Prop) {x y z : A}
    (h : Reach r x y) (k : Reach r y z) : Reach r x z := by
  induction k with
  | refl => exact h
  | step _ e ih => exact .step ih e

theorem reach_mono {A : Type} (r s : A → A → Prop) (h : Subrel r s)
    {x y : A} (p : Reach r x y) : Reach s x y := by
  induction p with
  | refl => exact .refl x
  | step _ e ih => exact .step ih (h _ _ e)

def Closed {A : Type} (r : A → A → Prop) (p : A → Prop) :=
  ∀ x y, r x y → p x → p y

theorem reach_closed {A : Type} (r : A → A → Prop) (p : A → Prop)
    (h : Closed r p) {x y : A} (path : Reach r x y) (hx : p x) : p y := by
  induction path with
  | refl => exact hx
  | step _ e ih => exact h _ _ e ih

theorem closed_cut {A : Type} (r : A → A → Prop) (p : A → Prop)
    (h : Closed r p) (x y : A) (hx : p x) (hy : ¬ p y) : ¬ Reach r x y :=
  fun path => hy (reach_closed r p h path hx)

theorem cut_characterization {A : Type} (r : A → A → Prop) (x y : A) :
    ¬ Reach r x y ↔ ∃ p : A → Prop, Closed r p ∧ p x ∧ ¬ p y := by
  constructor
  · intro h
    exact ⟨Reach r x,fun _ _ e reach => .step reach e,.refl x,h⟩
  · intro ⟨p,h,hx,hy⟩
    exact closed_cut r p h x y hx hy

theorem empty_reach_eq {A : Type} (x y : A)
    (h : Reach (fun (_ _ : A) => False) x y) : x = y := by
  cases h with
  | refl => rfl
  | step _ e => exact False.elim e

theorem distinct_linked :
    ∃ (r : Bool → Bool → Prop) (x y : Bool), x ≠ y ∧ Reach r x y :=
  ⟨fun a b => a = false ∧ b = true,false,true,by decide,
    reach_edge _ _ _ ⟨rfl,rfl⟩⟩

theorem identical_label_disconnected :
    ∃ (k : Bool → Unit) (r : Bool → Bool → Prop),
      k false = k true ∧ ¬ Reach r false true := by
  refine ⟨fun _ => (),fun _ _ => False,rfl,?_⟩
  intro h
  have e := empty_reach_eq false true h
  cases e

theorem reach_zero_not_eventful {A : Type} (x : A) :
    Reach (fun (_ _ : A) => False) x x ∧ ¬ (∃ y : A, False ∧ y = x) :=
  ⟨.refl x,fun ⟨_,h,_⟩ => h⟩

theorem reach_not_symmetric :
    ∃ r : Bool → Bool → Prop, Reach r false true ∧ ¬ Reach r true false := by
  refine ⟨fun a b => a = false ∧ b = true,reach_edge _ _ _ ⟨rfl,rfl⟩,?_⟩
  apply closed_cut _ (fun x => x = true) _ true false rfl (by decide)
  intro _ _ h _
  exact h.2

theorem possibility_not_actual :
    ∃ r s : Bool → Bool → Prop,
      Subrel r s ∧ Reach s false true ∧ ¬ Reach r false true := by
  refine ⟨fun _ _ => False, fun _ _ => True,fun _ _ h => False.elim h,
    reach_edge _ _ _ True.intro,?_⟩
  intro h
  have e := empty_reach_eq false true h
  cases e

def Trace {A : Type} (r : Nat → A → A → Prop) (s : Nat → A) :=
  ∀ t, r t (s t) (s (t+1))

theorem exact_time_trace_change :
    Trace (fun (_ : Nat) (x y : Nat) => y = x+1) id ∧
    (∀ t : Nat, t ≠ t+1) := by
  refine ⟨fun _ => rfl,?_⟩
  intro t h
  omega

theorem trace_edge_reach {A : Type} (r : A → A → Prop) (s : Nat → A)
    (tr : Trace (fun _ => r) s) (n : Nat) : Reach r (s 0) (s n) := by
  induction n with
  | zero => exact .refl _
  | succ n ih => exact .step ih (tr n)

theorem trace_not_fixed_label :
    ∃ (s : Nat → Bool) (k : Bool → Unit) (r : Nat → Bool → Bool → Prop),
      Trace r s ∧ (∀ t, k (s t) = k (s 0)) ∧ s 0 ≠ s 1 := by
  exact ⟨fun t => decide (0 < t),fun _ => (),fun _ _ _ => True,
    fun _ => True.intro,fun _ => rfl,by decide⟩

def ActualChain {A B C : Type} (r : A → B → Prop) (s : B → C → Prop)
    (a : A) (b : B) (c : C) := r a b ∧ s b c

theorem actual_chain_gives_possible {A B C : Type}
    (r : A → B → Prop) (s : B → C → Prop) (a : A) (b : B) (c : C)
    (h : ActualChain r s a b c) : Compose r s a c :=
  ⟨b,h.1,h.2⟩

theorem possible_not_given_chain :
    ∃ (r : Unit → Bool → Prop) (s : Bool → Unit → Prop),
      Compose r s () () ∧ ¬ ActualChain r s () false () := by
  refine ⟨fun _ b => b = true,fun b _ => b = true,⟨true,rfl,rfl⟩,?_⟩
  intro h
  have e : false = true := h.1
  cases e

theorem parallel_chains_not_unique :
    ∃ (r : Unit → Bool → Prop) (s : Bool → Unit → Prop),
      ActualChain r s () false () ∧ ActualChain r s () true () := by
  exact ⟨fun _ _ => True,fun _ _ => True,⟨True.intro,True.intro⟩,⟨True.intro,True.intro⟩⟩

theorem endpoint_no_direct_link :
    ∃ (r : Nat → Nat → Prop), Reach r 0 2 ∧ ¬ r 0 2 := by
  refine ⟨fun x y => y = x+1,.step (reach_edge _ 0 1 rfl) rfl,?_⟩
  decide

theorem unequal_type_composition :
    Compose (fun (_ : Unit) (b : Bool) => b = true)
      (fun (b : Bool) (n : Nat) => b = true ∧ n = 2) () 2 :=
  ⟨true,rfl,⟨rfl,rfl⟩⟩

theorem chain_preserves_condition {A B C : Type}
    (r : A → B → Prop) (s : B → C → Prop)
    (p : A → Prop) (q : B → Prop) (t : C → Prop)
    (h : ∀ x y, r x y → p x → q y) (k : ∀ y z, s y z → q y → t z)
    (x : A) (z : C) (path : Compose r s x z) (hx : p x) : t z := by
  obtain ⟨y,hy,hz⟩ := path
  exact k y z hz (h x y hy hx)

theorem chain_not_preserve_arbitrary :
    ∃ (r : Bool → Bool → Prop) (p : Bool → Prop), Reach r false true ∧ p false ∧ ¬ p true :=
  ⟨fun _ _ => True,fun b => b = false,reach_edge _ _ _ True.intro,rfl,by decide⟩


inductive History {A : Type} (r : A → A → Type) : A → A → Type where
  | nil (x : A) : History r x x
  | snoc {x y z : A} : History r x y → r y z → History r x z

def historyLength {A : Type} {r : A → A → Type} {x y : A} : History r x y → Nat
  | .nil _ => 0
  | .snoc p _ => historyLength p + 1

def historyReach {A : Type} {r : A → A → Type} {x y : A}
    (h : History r x y) : Reach (fun a b => Nonempty (r a b)) x y := by
  induction h with
  | nil => exact .refl x
  | snoc _ e ih => exact .step ih ⟨e⟩

def historyAppend {A : Type} {r : A → A → Type} {x y z : A}
    (p : History r x y) (q : History r y z) : History r x z :=
  match q with
  | .nil _ => p
  | .snoc q' e => .snoc (historyAppend p q') e

theorem history_append_length {A : Type} {r : A → A → Type} {x y z : A}
    (p : History r x y) (q : History r y z) :
    historyLength (historyAppend p q) = historyLength p + historyLength q := by
  induction q with
  | nil => rfl
  | snoc q e ih =>
    change historyLength (historyAppend p q) + 1 =
      historyLength p + (historyLength q + 1)
    rw [ih, Nat.add_assoc]

theorem identical_endpoint_histories_distinct :
    ∃ p q : History (fun (_ _ : Unit) => Unit) () (), p ≠ q := by
  refine ⟨.nil (),.snoc (.nil ()) (),?_⟩
  intro e
  have h := congrArg historyLength e
  contradiction

theorem time_order_not_cause :
    ∃ (cause : Nat → Nat → Prop), cause 0 1 ∧ cause 0 2 ∧ 1 < 2 ∧ ¬ cause 1 2 := by
  exact ⟨fun x y => x = 0 ∧ (y = 1 ∨ y = 2),
    ⟨rfl,Or.inl rfl⟩,⟨rfl,Or.inr rfl⟩,by decide,fun h => by cases h.1⟩

theorem strict_time_no_nonempty_loop {A : Type} (r : A → A → Prop) (time : A → Nat)
    (h : ∀ x y, r x y → time x < time y) (x : A) : ¬ r x x :=
  fun e => Nat.lt_irrefl _ (h x x e)

theorem reach_time_monotone {A : Type} (r : A → A → Prop) (time : A → Nat)
    (h : ∀ x y, r x y → time x < time y) {x y : A} (p : Reach r x y) :
    time x ≤ time y := by
  induction p with
  | refl => exact Nat.le_refl _
  | step _ e ih => exact Nat.le_trans ih (Nat.le_of_lt (h _ _ e))

theorem strict_time_return_impossible {A : Type} (r : A → A → Prop) (time : A → Nat)
    (h : ∀ x y, r x y → time x < time y) {x y : A} (e : r x y) :
    ¬ Reach r y x := by
  intro p
  have he := h x y e
  have hp := reach_time_monotone r time h p
  omega

end Madhyamaka.Ch27V16
#print axioms Madhyamaka.Ch27V16.compose_intro
#print axioms Madhyamaka.Ch27V16.compose_left_cut
#print axioms Madhyamaka.Ch27V16.compose_right_cut
#print axioms Madhyamaka.Ch27V16.compose_assoc
#print axioms Madhyamaka.Ch27V16.compose_mono
#print axioms Madhyamaka.Ch27V16.both_local_no_shared_middle
#print axioms Madhyamaka.Ch27V16.same_mid_key_not_join
#print axioms Madhyamaka.Ch27V16.reach_edge
#print axioms Madhyamaka.Ch27V16.reach_trans
#print axioms Madhyamaka.Ch27V16.reach_mono
#print axioms Madhyamaka.Ch27V16.reach_closed
#print axioms Madhyamaka.Ch27V16.closed_cut
#print axioms Madhyamaka.Ch27V16.cut_characterization
#print axioms Madhyamaka.Ch27V16.empty_reach_eq
#print axioms Madhyamaka.Ch27V16.distinct_linked
#print axioms Madhyamaka.Ch27V16.identical_label_disconnected
#print axioms Madhyamaka.Ch27V16.reach_zero_not_eventful
#print axioms Madhyamaka.Ch27V16.reach_not_symmetric
#print axioms Madhyamaka.Ch27V16.possibility_not_actual
#print axioms Madhyamaka.Ch27V16.exact_time_trace_change
#print axioms Madhyamaka.Ch27V16.trace_edge_reach
#print axioms Madhyamaka.Ch27V16.trace_not_fixed_label
#print axioms Madhyamaka.Ch27V16.actual_chain_gives_possible
#print axioms Madhyamaka.Ch27V16.possible_not_given_chain
#print axioms Madhyamaka.Ch27V16.parallel_chains_not_unique
#print axioms Madhyamaka.Ch27V16.endpoint_no_direct_link
#print axioms Madhyamaka.Ch27V16.unequal_type_composition
#print axioms Madhyamaka.Ch27V16.chain_preserves_condition
#print axioms Madhyamaka.Ch27V16.chain_not_preserve_arbitrary
#print axioms Madhyamaka.Ch27V16.historyReach
#print axioms Madhyamaka.Ch27V16.history_append_length
#print axioms Madhyamaka.Ch27V16.identical_endpoint_histories_distinct
#print axioms Madhyamaka.Ch27V16.time_order_not_cause
#print axioms Madhyamaka.Ch27V16.strict_time_no_nonempty_loop
#print axioms Madhyamaka.Ch27V16.reach_time_monotone
#print axioms Madhyamaka.Ch27V16.strict_time_return_impossible
