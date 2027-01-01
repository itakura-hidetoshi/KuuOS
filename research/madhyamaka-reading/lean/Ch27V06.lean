import Lean
#eval Lean.versionString
namespace Madhyamaka.Ch27V06
universe u v w
variable {S : Type u} {K : Type v} {A : Type w}

def Static (run : Nat → S) : Prop := ∀ t u, run t = run u
def Changed (run : Nat → S) : Prop := ∃ t, run (t+1) ≠ run t
def FixedLabel (run : Nat → S) (k : S → K) : Prop :=
  ∀ t u, k (run t) = k (run u)

theorem static_no_change {r : Nat → S} (h : Static r) : ¬ Changed r := by
  rintro ⟨t,ne⟩
  exact ne (h (t+1) t)

theorem change_no_static {r : Nat → S} (h : Changed r) : ¬ Static r :=
  fun q => static_no_change q h

theorem static_of_pointwise_identity {r q : Nat → S}
    (h : Static q) (e : ∀ t, r t = q t) : Static r := by
  intro t u
  rw [e t,e u,h t u]

theorem changing_cannot_identify_fixed {r q : Nat → S}
    (h : Changed r) (g : Static q) : ¬ ∀ t, r t = q t :=
  fun e => change_no_static h (static_of_pointwise_identity g e)

theorem static_label {r : Nat → S} (h : Static r) (k : S → K) :
    FixedLabel r k := fun t u => congrArg k (h t u)

theorem fixed_label_requires_injective_for_static {r : Nat → S} {k : S → K}
    (h : FixedLabel r k) (inj : ∀ x y, k x = k y → x = y) : Static r :=
  fun t u => inj _ _ (h t u)

theorem change_of_observation {r : Nat → S} (p : S → K) {t : Nat}
    (h : p (r (t+1)) ≠ p (r t)) : Changed r :=
  ⟨t,fun e => h (congrArg p e)⟩

def Evolves (step : S → S) (r : Nat → S) : Prop :=
  ∀ t, r (t+1) = step (r t)

theorem same_rule_trajectory_unique {f : S → S} {r q : Nat → S}
    (hr : Evolves f r) (hq : Evolves f q) (e : r 0 = q 0) :
    ∀ n, r n = q n := by
  intro n
  induction n with
  | zero => exact e
  | succ n ih => rw [hr n,hq n,ih]

theorem stationary_of_fixed_initial {f : S → S} {r : Nat → S}
    (h : Evolves f r) (e : f (r 0) = r 0) : Static r := by
  have p : ∀ n, r n = r 0 := by
    intro n
    induction n with
    | zero => rfl
    | succ n ih => rw [h n,ih,e]
  intro n m
  exact (p n).trans (p m).symm

def Actor (R : S → S → Prop) (x : S) : Prop := ∃ y, R x y
def Target (R : S → S → Prop) (x : S) : Prop := ∃ y, R y x
def Irrefl (R : S → S → Prop) : Prop := ∀ x, ¬ R x x
def DisjointRoles (R : S → S → Prop) : Prop := ∀ x, Actor R x → ¬ Target R x
def Advancing (rank : S → Nat) (R : S → S → Prop) : Prop :=
  ∀ x y, R x y → rank x < rank y

theorem edge_actor {R : S → S → Prop} {x y : S} (h : R x y) : Actor R x := ⟨y,h⟩
theorem edge_target {R : S → S → Prop} {x y : S} (h : R x y) : Target R y := ⟨x,h⟩

theorem disjoint_roles_irrefl {R : S → S → Prop} (h : DisjointRoles R) :
    Irrefl R := fun x e => h x (edge_actor e) (edge_target e)

theorem irreflexive_edge_distinct {R : S → S → Prop} (h : Irrefl R)
    {x y : S} (e : R x y) : x ≠ y := by
  intro q
  subst y
  exact h x e

theorem self_edge_both_roles {R : S → S → Prop} {x : S} (h : R x x) :
    Actor R x ∧ Target R x := ⟨edge_actor h,edge_target h⟩

theorem disjoint_roles_no_two_steps {R : S → S → Prop} (h : DisjointRoles R)
    {x y z : S} (p : R x y) (q : R y z) : False :=
  h y (edge_actor q) (edge_target p)

theorem advancing_irrefl {R : S → S → Prop} {t : S → Nat} (h : Advancing t R) :
    Irrefl R := fun x e => Nat.lt_irrefl _ (h x x e)

theorem advancing_asymm {R : S → S → Prop} {t : S → Nat}
    (h : Advancing t R) {x y : S} (e : R x y) : ¬ R y x :=
  fun f => Nat.lt_asymm (h x y e) (h y x f)

theorem chain_overlap {R : S → S → Prop} {x y z : S} (p : R x y) (q : R y z) :
    Actor R y ∧ Target R y := ⟨edge_actor q,edge_target p⟩

def adjacent (x y : Nat) : Prop := y = x + 1

theorem adjacent_advancing : Advancing id adjacent := by
  intro x y h
  change y = x + 1 at h
  change x < y
  omega

theorem increasing_not_disjoint :
    Advancing id adjacent ∧ ¬ DisjointRoles adjacent := by
  refine ⟨adjacent_advancing,?_⟩
  intro h
  exact disjoint_roles_no_two_steps h (x := 0) (y := 1) (z := 2) rfl rfl

theorem irreflexive_not_disjoint :
    Irrefl adjacent ∧ ¬ DisjointRoles adjacent :=
  ⟨advancing_irrefl adjacent_advancing,increasing_not_disjoint.2⟩

def selfRel (x y : Bool) : Prop := x = y
def toggleRel (x y : Bool) : Prop := y = !x

theorem self_action_exists : Actor selfRel false ∧ Target selfRel false :=
  self_edge_both_roles rfl

theorem toggle_has_two_way : toggleRel false true ∧ toggleRel true false :=
  ⟨rfl,rfl⟩

theorem toggle_irrefl : Irrefl toggleRel := by
  intro x h
  cases x <;> cases h

theorem irreflexive_not_asymmetric :
    Irrefl toggleRel ∧ ∃ x y, toggleRel x y ∧ toggleRel y x :=
  ⟨toggle_irrefl,⟨false,true,toggle_has_two_way⟩⟩

def path (R : S → S → Prop) (x : S) : Nat → S → Prop
  | 0, z => x = z
  | n+1, z => ∃ y, path R x n y ∧ R y z

theorem rank_path {R : S → S → Prop} {t : S → Nat} (h : Advancing t R)
    {x y : S} {n : Nat} (p : path R x n y) : t x + n ≤ t y := by
  induction n generalizing y with
  | zero => change x = y at p; subst y; simp
  | succ n ih =>
    obtain ⟨z,q,e⟩ := p
    have a := ih q
    have b := h z y e
    omega

theorem ranked_no_positive_cycle {R : S → S → Prop} {t : S → Nat}
    (h : Advancing t R) {x : S} {n : Nat} (hn : 0 < n) :
    ¬ path R x n x := by
  intro p
  have a := rank_path h p
  omega

def Projected (q : S → K) (R : S → S → Prop) (a b : K) : Prop :=
  ∃ x y, R x y ∧ q x = a ∧ q y = b

theorem projected_edge {q : S → K} {R : S → S → Prop}
    {x y : S} (h : R x y) : Projected q R (q x) (q y) := ⟨x,y,h,rfl,rfl⟩

theorem projected_self_iff_collision (q : S → K) (R : S → S → Prop) :
    (∃ a, Projected q R a a) ↔ ∃ x y, R x y ∧ q x = q y := by
  constructor
  · rintro ⟨a,x,y,h,e,f⟩
    exact ⟨x,y,h,e.trans f.symm⟩
  · rintro ⟨x,y,h,e⟩
    exact ⟨q x,x,y,h,rfl,e.symm⟩

theorem projection_can_create_self_loop :
    Advancing id adjacent ∧ Projected (fun _ : Nat => ()) adjacent () () :=
  ⟨adjacent_advancing,⟨0,1,rfl,rfl,rfl⟩⟩

theorem observed_rank_lifts_irrefl {q : S → K} {R : S → S → Prop}
    (t : K → Nat) (h : Advancing (t ∘ q) R) :
    Irrefl (Projected q R) := by
  intro a ⟨x,y,e,hx,hy⟩
  have ne : q x ≠ q y := by
    intro f
    have g := h x y e
    change t (q x) < t (q y) at g
    rw [f] at g
    exact Nat.lt_irrefl _ g
  exact ne (hx.trans hy.symm)

def toggleRun : Nat → Bool
  | 0 => false
  | n+1 => !(toggleRun n)

theorem toggle_evolves : Evolves Bool.not toggleRun := fun _ => rfl
theorem toggle_changes_each (n : Nat) : toggleRun (n+1) ≠ toggleRun n := by
  change (Bool.not (toggleRun n)) ≠ toggleRun n
  cases toggleRun n <;> decide

theorem fixed_label_with_change :
    FixedLabel toggleRun (fun _ => ()) ∧ Changed toggleRun ∧ Evolves Bool.not toggleRun :=
  ⟨fun _ _ => rfl,⟨0,toggle_changes_each 0⟩,toggle_evolves⟩

theorem toggle_self_observing_feedback :
    ∀ n, toggleRun (n+1) = !(id (toggleRun n)) := fun _ => rfl

theorem temporal_feedback_ranks :
    Advancing Prod.fst (fun x y : Nat × Bool => y.1 = x.1+1 ∧ y.2 = !x.2) := by
  intro x y h
  change x.1 < y.1
  have e := h.1
  omega

def Possible (T : S → A → S → Prop) (s : S) (a : A) := ∃ z, T s a z
def Guaranteed (T : S → A → S → Prop) (s : S) (a : A) (G : S → Prop) :=
  Possible T s a ∧ ∀ z, T s a z → G z

theorem guaranteed_implies_possible {T : S → A → S → Prop}
    {x : S} {a : A} {G : S → Prop} (h : Guaranteed T x a G) :
    Possible T x a := h.1

theorem actual_success_of_guarantee {T : S → A → S → Prop}
    {x z : S} {a : A} {G : S → Prop} (h : Guaranteed T x a G) (e : T x a z) :
    G z := h.2 z e

theorem no_guarantee_of_bad_outcome {T : S → A → S → Prop}
    {x z : S} {a : A} {G : S → Prop} (e : T x a z) (n : ¬ G z) :
    ¬ Guaranteed T x a G := fun h => n (h.2 z e)

theorem no_vacuous_guarantee {T : S → A → S → Prop}
    {x : S} {a : A} {G : S → Prop} (h : ¬ Possible T x a) :
    ¬ Guaranteed T x a G := fun e => h e.1

def selectable (x : Bool) (_ : Unit) (z : Bool) : Prop := x = true ∧ z = false

theorem same_intent_changed_availability :
    Possible selectable true () ∧ ¬ Possible selectable false () :=
  ⟨⟨false,rfl,rfl⟩,fun ⟨_,h⟩ => Bool.noConfusion h.1⟩

def mixed (_ : Bool) (_ : Unit) (_ : Bool) : Prop := True

theorem possible_and_success_not_guarantee :
    Possible mixed false () ∧ mixed false () true ∧
    ¬ Guaranteed mixed false () (fun z => z = true) :=
  ⟨⟨true,trivial⟩,trivial,no_guarantee_of_bad_outcome (z := false) trivial (by decide)⟩

theorem no_movement_not_no_role :
    Static (fun _ => false) ∧ Actor selfRel false :=
  ⟨fun _ _ => rfl,⟨false,rfl⟩⟩


def noEdges (_ _ : Nat) : Prop := False

theorem advancing_vacuously_no_actor :
    Advancing id noEdges ∧ ¬ ∃ x, Actor noEdges x :=
  ⟨fun _ _ e => False.elim e,fun ⟨_,_,e⟩ => e⟩

theorem advanced_not_transitive :
    adjacent 0 1 ∧ adjacent 1 2 ∧ ¬ adjacent 0 2 :=
  ⟨rfl,rfl,by change ¬ (2 = 0+1); decide⟩

def Trace (R : S → S → Prop) : List S → Prop
  | [] => True
  | [_] => True
  | x :: y :: rest => R x y ∧ Trace R (y :: rest)

theorem paths_same_end_different_history :
    ∃ p q : List Nat, p ≠ q ∧ p.head? = q.head? ∧ p.getLast? = q.getLast? ∧
    Trace (fun x y => x < y) p ∧ Trace (fun x y => x < y) q := by
  refine ⟨[0,1,3],[0,2,3],by decide,rfl,rfl,?_,?_⟩
  · exact ⟨by decide,by decide,trivial⟩
  · exact ⟨by decide,by decide,trivial⟩

def RealizedWithin (Allowed Actual : S → A → S → Prop) : Prop :=
    ∀ x a y, Actual x a y → Allowed x a y

theorem executed_implies_possible {T R : S → A → S → Prop}
    (h : RealizedWithin T R) {x y : S} {a : A} (e : R x a y) :
    Possible T x a := ⟨y,h x a y e⟩

theorem possible_not_executed :
    RealizedWithin mixed (fun _ _ _ => False) ∧
      Possible mixed false () ∧ ¬ Possible (fun _ : Bool => fun _ : Unit => fun _ : Bool => False) false () :=
  ⟨fun _ _ _ e => False.elim e,⟨true,trivial⟩,fun ⟨_,e⟩ => e⟩

theorem intention_not_enablement :
    (fun _ : Unit => True) () ∧ ¬ Possible selectable false () :=
  ⟨trivial,same_intent_changed_availability.2⟩

theorem state_pair_rank_reflects_time_order :
    ¬ path (fun x y : Nat × Bool => y.1 = x.1+1 ∧ y.2 = !x.2)
      (0,false) 2 (0,false) :=
  ranked_no_positive_cycle temporal_feedback_ranks (by decide)

theorem periodic_state_has_cycle : path toggleRel false 2 false :=
  ⟨true,⟨false,rfl,rfl⟩,rfl⟩


theorem no_change_implies_static {r : Nat → S} (h : ¬ Changed r) : Static r := by
  have e : ∀ t, r (t+1) = r t := fun t =>
    Classical.byContradiction (fun ne => h ⟨t,ne⟩)
  have same : ∀ t, r t = r 0 := by
    intro t
    induction t with
    | zero => rfl
    | succ t ih => rw [e t,ih]
  intro t u
  exact (same t).trans (same u).symm

theorem arbitrary_change_iff_adjacent (r : Nat → S) :
    (∃ t u, r t ≠ r u) ↔ Changed r := by
  constructor
  · rintro ⟨t,u,h⟩
    exact Classical.byContradiction (fun n => h (no_change_implies_static n t u))
  · rintro ⟨t,h⟩
    exact ⟨t+1,t,h⟩

end Madhyamaka.Ch27V06

#print axioms Madhyamaka.Ch27V06.static_no_change
#print axioms Madhyamaka.Ch27V06.change_no_static
#print axioms Madhyamaka.Ch27V06.static_of_pointwise_identity
#print axioms Madhyamaka.Ch27V06.changing_cannot_identify_fixed
#print axioms Madhyamaka.Ch27V06.static_label
#print axioms Madhyamaka.Ch27V06.fixed_label_requires_injective_for_static
#print axioms Madhyamaka.Ch27V06.change_of_observation
#print axioms Madhyamaka.Ch27V06.same_rule_trajectory_unique
#print axioms Madhyamaka.Ch27V06.stationary_of_fixed_initial
#print axioms Madhyamaka.Ch27V06.edge_actor
#print axioms Madhyamaka.Ch27V06.edge_target
#print axioms Madhyamaka.Ch27V06.disjoint_roles_irrefl
#print axioms Madhyamaka.Ch27V06.irreflexive_edge_distinct
#print axioms Madhyamaka.Ch27V06.self_edge_both_roles
#print axioms Madhyamaka.Ch27V06.disjoint_roles_no_two_steps
#print axioms Madhyamaka.Ch27V06.advancing_irrefl
#print axioms Madhyamaka.Ch27V06.advancing_asymm
#print axioms Madhyamaka.Ch27V06.chain_overlap
#print axioms Madhyamaka.Ch27V06.adjacent_advancing
#print axioms Madhyamaka.Ch27V06.increasing_not_disjoint
#print axioms Madhyamaka.Ch27V06.irreflexive_not_disjoint
#print axioms Madhyamaka.Ch27V06.self_action_exists
#print axioms Madhyamaka.Ch27V06.toggle_has_two_way
#print axioms Madhyamaka.Ch27V06.toggle_irrefl
#print axioms Madhyamaka.Ch27V06.irreflexive_not_asymmetric
#print axioms Madhyamaka.Ch27V06.rank_path
#print axioms Madhyamaka.Ch27V06.ranked_no_positive_cycle
#print axioms Madhyamaka.Ch27V06.projected_edge
#print axioms Madhyamaka.Ch27V06.projected_self_iff_collision
#print axioms Madhyamaka.Ch27V06.projection_can_create_self_loop
#print axioms Madhyamaka.Ch27V06.observed_rank_lifts_irrefl
#print axioms Madhyamaka.Ch27V06.toggle_evolves
#print axioms Madhyamaka.Ch27V06.toggle_changes_each
#print axioms Madhyamaka.Ch27V06.fixed_label_with_change
#print axioms Madhyamaka.Ch27V06.toggle_self_observing_feedback
#print axioms Madhyamaka.Ch27V06.temporal_feedback_ranks
#print axioms Madhyamaka.Ch27V06.guaranteed_implies_possible
#print axioms Madhyamaka.Ch27V06.actual_success_of_guarantee
#print axioms Madhyamaka.Ch27V06.no_guarantee_of_bad_outcome
#print axioms Madhyamaka.Ch27V06.no_vacuous_guarantee
#print axioms Madhyamaka.Ch27V06.same_intent_changed_availability
#print axioms Madhyamaka.Ch27V06.possible_and_success_not_guarantee
#print axioms Madhyamaka.Ch27V06.no_movement_not_no_role

#print axioms Madhyamaka.Ch27V06.advancing_vacuously_no_actor
#print axioms Madhyamaka.Ch27V06.advanced_not_transitive
#print axioms Madhyamaka.Ch27V06.paths_same_end_different_history
#print axioms Madhyamaka.Ch27V06.executed_implies_possible
#print axioms Madhyamaka.Ch27V06.possible_not_executed
#print axioms Madhyamaka.Ch27V06.intention_not_enablement
#print axioms Madhyamaka.Ch27V06.state_pair_rank_reflects_time_order
#print axioms Madhyamaka.Ch27V06.periodic_state_has_cycle

#print axioms Madhyamaka.Ch27V06.no_change_implies_static
#print axioms Madhyamaka.Ch27V06.arbitrary_change_iff_adjacent
