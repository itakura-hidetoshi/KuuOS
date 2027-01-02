import Lean
namespace Madhyamaka.Ch27V21
variable {A : Type}
def InternalEnd (R : A → A → Prop) (U : A → Prop) (x : A) : Prop :=
  ∀ y, U y → ¬ R x y
def Terminal (R : A → A → Prop) (x : A) : Prop := ∀ y, ¬ R x y
def Closed (R : A → A → Prop) (U : A → Prop) : Prop :=
  ∀ x y, U x → R x y → U y
def Escape (R : A → A → Prop) (U : A → Prop) (x : A) : Prop :=
  ∃ y, ¬ U y ∧ R x y
def Bridge (R : A → A → Prop) (U V : A → Prop) : Prop :=
  ∃ x y, U x ∧ V y ∧ R x y
def Live (R : A → A → Prop) (U : A → Prop) : Prop :=
  ∀ x, U x → ∃ y, U y ∧ R x y
def Trajectory (R : A → A → Prop) (f : Nat → A) : Prop :=
  ∀ n, R (f n) (f (n+1))
def Contained (U : A → Prop) (f : Nat → A) : Prop := ∀ n, U (f n)
variable {R : A → A → Prop} {U V : A → Prop} {x : A}
theorem terminal_internal (h : Terminal R x) : InternalEnd R U x :=
  fun y _ => h y
theorem terminal_no_escape (h : Terminal R x) : ¬ Escape R U x := by
  intro ⟨y,_,e⟩
  exact h y e
theorem internal_escape_not_terminal (h : Escape R U x) : ¬ Terminal R x := by
  intro e
  exact terminal_no_escape e h
theorem closed_no_escape (h : Closed R U) (hx : U x) : ¬ Escape R U x := by
  intro ⟨y,hy,e⟩
  exact hy (h x y hx e)
theorem closed_internal_terminal (h : Closed R U) (hx : U x) (he : InternalEnd R U x) :
    Terminal R x := fun y e => he y (h x y hx e) e
theorem internal_no_escape_terminal (h : InternalEnd R U x) (e : ¬ Escape R U x) :
    Terminal R x := by
  classical
  intro y hy
  by_cases m : U y
  · exact h y m hy
  · exact e ⟨y,m,hy⟩
theorem nonterminal_internal_escape (h : InternalEnd R U x) (nt : ¬ Terminal R x) :
    Escape R U x := by
  classical
  apply Classical.byContradiction
  intro hn
  exact nt (internal_no_escape_terminal h hn)
theorem bridge_source (h : Bridge R U V) : ∃ x, U x := by
  obtain ⟨a,_,ha,_,_⟩ := h
  exact ⟨a,ha⟩
theorem bridge_target (h : Bridge R U V) : ∃ x, V x := by
  obtain ⟨_,b,_,hb,_⟩ := h
  exact ⟨b,hb⟩
theorem closed_disjoint_no_bridge (h : Closed R U) (disj : ∀ x, U x → ¬ V x) :
    ¬ Bridge R U V := by
  intro ⟨a,b,ha,hb,e⟩
  exact disj b (h a b ha e) hb
theorem live_no_internal_end (h : Live R U) (hx : U x) : ¬ InternalEnd R U x := by
  intro he
  obtain ⟨y,hy,e⟩ := h x hx
  exact he y hy e
theorem empty_live : Live R (fun _ => False) := by
  intro _ h
  exact h.elim
theorem trajectory_step_nonterminal {f : Nat → A} (h : Trajectory R f) (n : Nat) :
    ¬ Terminal R (f n) := fun e => e (f (n+1)) (h n)
theorem contained_no_internal_end {f : Nat → A} (h : Trajectory R f) (c : Contained U f) (n : Nat) :
    ¬ InternalEnd R U (f n) := fun e => e (f (n+1)) (c (n+1)) (h n)
inductive Reach (R : A → A → Prop) : A → A → Prop
  | refl (x : A) : Reach R x x
  | step {x y z : A} : R x y → Reach R y z → Reach R x z
theorem closed_reachable {a b : A} (h : Closed R U) (p : Reach R a b) (ha : U a) : U b := by
  induction p with
  | refl => exact ha
  | step e _ ih => exact ih (h _ _ ha e)
theorem closed_trajectory {f : Nat → A} (h : Closed R U) (p : Trajectory R f) (ha : U (f 0)) :
    Contained U f := by
  intro n
  induction n with
  | zero => exact ha
  | succ n ih => exact h _ _ ih (p n)
def Step (x y : Nat) : Prop := y = x+1
def Prefix (N : Nat) (x : Nat) : Prop := x ≤ N
theorem prefix_end (N : Nat) : InternalEnd Step (Prefix N) N := by
  intro y hy e
  unfold Prefix at hy
  unfold Step at e
  omega
theorem prefix_escape (N : Nat) : Escape Step (Prefix N) N := by
  refine ⟨N+1,?_,rfl⟩
  unfold Prefix
  omega
theorem prefix_not_terminal (N : Nat) : ¬ Terminal Step N := internal_escape_not_terminal (prefix_escape N)
theorem prefix_not_closed (N : Nat) : ¬ Closed Step (Prefix N) := by
  intro h
  exact closed_no_escape h (Nat.le_refl N) (prefix_escape N)
theorem prefix_bridge (N : Nat) : Bridge Step (Prefix N) (fun n => N < n) :=
  ⟨N,N+1,Nat.le_refl _,Nat.lt_succ_self _,rfl⟩
def EndStep (N : Nat) (x y : Nat) : Prop := Step x y ∧ y ≤ N
theorem capped_terminal (N : Nat) : Terminal (EndStep N) N := by
  intro y ⟨e,h⟩
  unfold Step at e
  omega
theorem capped_closed (N : Nat) : Closed (EndStep N) (Prefix N) := by
  intro _ _ _ h
  exact h.2
theorem same_prefix (N x y : Nat) (hy : Prefix N y) : EndStep N x y ↔ Step x y :=
  ⟨And.left,fun e => ⟨e,hy⟩⟩
theorem finite_observation_not_terminal (N : Nat) :
    (∀ x y, Prefix N x → Prefix N y → (EndStep N x y ↔ Step x y)) ∧
    Terminal (EndStep N) N ∧ ¬ Terminal Step N :=
  ⟨fun x y _ hy => same_prefix N x y hy,capped_terminal N,prefix_not_terminal N⟩
theorem no_bridge_despite_nonempty :
    (∃ x : Bool, x = false) ∧ (∃ y : Bool, y = true) ∧
    ¬ Bridge (fun (_ _ : Bool) => False) (fun x => x = false) (fun x => x = true) := by
  exact ⟨⟨false,rfl⟩,⟨true,rfl⟩,fun ⟨_,_,_,_,e⟩ => e⟩
def Tick (_ _ : Bool) : Prop := True
def parity (n : Nat) : Bool := n % 2 == 1
theorem finite_state_infinite_trajectory :
    Trajectory Tick parity ∧ (∀ n, parity n = false ∨ parity n = true) := by
  refine ⟨fun _ => trivial,?_⟩
  intro n
  cases parity n <;> simp
theorem finite_trajectory_repeats : parity 0 = parity 2 ∧ parity 0 ≠ parity 1 := by decide
def Stay (x y : Nat) : Prop := y = x
theorem infinite_carrier_closed_singleton : Closed Stay (fun n => n = 0) := by
  intro x y hx hy
  exact hy.trans hx
theorem singleton_reachable (y : Nat) : Reach Stay 0 y ↔ y = 0 := by
  constructor
  · intro h
    exact closed_reachable (R := Stay) (U := fun n => n = 0) (a := 0) (b := y) infinite_carrier_closed_singleton h rfl
  · intro h
    subst y
    exact Reach.refl _
theorem infinite_carrier_unbounded : ∀ n : Nat, ∃ y : Nat, n < y := fun n => ⟨n+1,Nat.lt_succ_self n⟩
theorem singleton_live : Live Stay (fun n => n = 0) := by
  intro x hx
  exact ⟨x,hx,rfl⟩
def Branch (a b : Nat × Bool) : Prop :=
  b.1 = a.1+1 ∧ (a.2 = false ∨ b.2 = true)
def Old (a : Nat × Bool) : Prop := a.2 = false
def New (a : Nat × Bool) : Prop := a.2 = true
theorem old_trajectory : Trajectory Branch (fun n => (n,false)) := by
  intro n
  exact ⟨rfl,Or.inl rfl⟩
theorem old_contained : Contained Old (fun n => (n,false)) := fun _ => rfl
theorem old_live : Live Branch Old := by
  intro a h
  exact ⟨(a.1+1,false),rfl,⟨rfl,Or.inl h⟩⟩
theorem old_to_new : Bridge Branch Old New :=
  ⟨(0,false),(1,true),rfl,rfl,⟨rfl,Or.inl rfl⟩⟩
theorem new_closed : Closed Branch New := by
  intro a b ha h
  rcases h.2 with h|h
  · unfold New at ha
    rw [ha] at h
    contradiction
  · exact h
theorem new_to_old_no_bridge : ¬ Bridge Branch New Old := by
  apply closed_disjoint_no_bridge new_closed
  intro a ha ho
  unfold New at ha
  unfold Old at ho
  rw [ha] at ho
  contradiction
theorem continuing_with_new : Live Branch Old ∧ Bridge Branch Old New ∧ ¬ Bridge Branch New Old :=
  ⟨old_live,old_to_new,new_to_old_no_bridge⟩
def FinStep (N : Nat) (x y : Fin (N+1)) : Prop := Step x.val y.val
def lastFin (N : Nat) : Fin (N+1) := ⟨N,Nat.lt_succ_self N⟩
theorem finite_last_terminal (N : Nat) : Terminal (FinStep N) (lastFin N) := by
  intro y h
  have b := y.isLt
  change y.val = N+1 at h
  omega
theorem finite_model_embedding (N : Nat) :
    Function.Injective (fun x : Fin (N+1) => x.val) := by
  intro a b h
  exact Fin.ext h
theorem finite_observation_agrees (N : Nat) (x y : Fin (N+1)) :
    FinStep N x y ↔ Step x.val y.val := Iff.rfl
theorem finite_infinite_boundary (N : Nat) :
    (∀ x y : Fin (N+1), FinStep N x y ↔ Step x.val y.val) ∧
    Terminal (FinStep N) (lastFin N) ∧ ¬ Terminal Step (lastFin N).val :=
  ⟨finite_observation_agrees N,finite_last_terminal N,prefix_not_terminal N⟩
theorem finite_model_no_distinct_extension (N : Nat) :
    ¬ ∃ x : Fin (N+1), N < x.val := by
  intro ⟨x,h⟩
  have b := x.isLt
  omega
theorem same_state_distinct_times : parity 0 = parity 2 ∧ (0 : Nat) ≠ 2 := by decide
theorem full_nat_trajectory : Trajectory Step id := fun _ => rfl
theorem full_nat_no_repeat : Function.Injective (id : Nat → Nat) := by
  intro _ _ h
  exact h
inductive PositiveReach (R : A → A → Prop) : A → A → Prop
  | one {x y : A} : R x y → PositiveReach R x y
  | cons {x y z : A} : R x y → PositiveReach R y z → PositiveReach R x z
def DirectTo (R : A → A → Prop) (x : A) (V : A → Prop) : Prop :=
  ∃ y, V y ∧ R x y
def PositiveTo (R : A → A → Prop) (x : A) (V : A → Prop) : Prop :=
  ∃ y, V y ∧ PositiveReach R x y
theorem direct_positive (h : DirectTo R x V) : PositiveTo R x V := by
  obtain ⟨y,hy,e⟩ := h
  exact ⟨y,hy,PositiveReach.one e⟩
theorem positive_target (h : PositiveTo R x V) : ∃ y, V y := by
  obtain ⟨y,hy,_⟩ := h
  exact ⟨y,hy⟩
theorem positive_not_direct :
    PositiveTo Step 0 (fun n => n = 2) ∧ ¬ DirectTo Step 0 (fun n => n = 2) := by
  constructor
  · exact ⟨2,rfl,PositiveReach.cons (y := 1) rfl (PositiveReach.one rfl)⟩
  · intro ⟨y,hy,h⟩
    unfold Step at h
    omega
theorem existing_target_not_positive :
    (∃ y : Bool, y = true) ∧ ¬ PositiveTo (fun (_ _ : Bool) => False) false (fun y => y = true) := by
  refine ⟨⟨true,rfl⟩,?_⟩
  intro ⟨_,_,p⟩
  cases p with
  | one e => exact e
  | cons e _ => exact e
def flipSeq : Nat → Bool
  | 0 => false
  | n+1 => !flipSeq n
theorem two_state_alternating : Trajectory (fun x y : Bool => y = !x) flipSeq :=
  fun _ => rfl
def NoEdges (_ _ : Nat) : Prop := False
theorem infinite_carrier_can_stop : Terminal NoEdges 0 ∧ (∀ n : Nat, ∃ y : Nat, n < y) :=
  ⟨fun _ h => h,infinite_carrier_unbounded⟩
end Madhyamaka.Ch27V21
#eval Lean.versionString
#print axioms Madhyamaka.Ch27V21.terminal_internal
#print axioms Madhyamaka.Ch27V21.terminal_no_escape
#print axioms Madhyamaka.Ch27V21.internal_escape_not_terminal
#print axioms Madhyamaka.Ch27V21.closed_no_escape
#print axioms Madhyamaka.Ch27V21.closed_internal_terminal
#print axioms Madhyamaka.Ch27V21.internal_no_escape_terminal
#print axioms Madhyamaka.Ch27V21.nonterminal_internal_escape
#print axioms Madhyamaka.Ch27V21.bridge_source
#print axioms Madhyamaka.Ch27V21.bridge_target
#print axioms Madhyamaka.Ch27V21.closed_disjoint_no_bridge
#print axioms Madhyamaka.Ch27V21.live_no_internal_end
#print axioms Madhyamaka.Ch27V21.empty_live
#print axioms Madhyamaka.Ch27V21.trajectory_step_nonterminal
#print axioms Madhyamaka.Ch27V21.contained_no_internal_end
#print axioms Madhyamaka.Ch27V21.closed_reachable
#print axioms Madhyamaka.Ch27V21.closed_trajectory
#print axioms Madhyamaka.Ch27V21.prefix_end
#print axioms Madhyamaka.Ch27V21.prefix_escape
#print axioms Madhyamaka.Ch27V21.prefix_not_terminal
#print axioms Madhyamaka.Ch27V21.prefix_not_closed
#print axioms Madhyamaka.Ch27V21.prefix_bridge
#print axioms Madhyamaka.Ch27V21.capped_terminal
#print axioms Madhyamaka.Ch27V21.capped_closed
#print axioms Madhyamaka.Ch27V21.same_prefix
#print axioms Madhyamaka.Ch27V21.finite_observation_not_terminal
#print axioms Madhyamaka.Ch27V21.no_bridge_despite_nonempty
#print axioms Madhyamaka.Ch27V21.finite_state_infinite_trajectory
#print axioms Madhyamaka.Ch27V21.finite_trajectory_repeats
#print axioms Madhyamaka.Ch27V21.infinite_carrier_closed_singleton
#print axioms Madhyamaka.Ch27V21.singleton_reachable
#print axioms Madhyamaka.Ch27V21.infinite_carrier_unbounded
#print axioms Madhyamaka.Ch27V21.singleton_live
#print axioms Madhyamaka.Ch27V21.old_trajectory
#print axioms Madhyamaka.Ch27V21.old_contained
#print axioms Madhyamaka.Ch27V21.old_live
#print axioms Madhyamaka.Ch27V21.old_to_new
#print axioms Madhyamaka.Ch27V21.new_closed
#print axioms Madhyamaka.Ch27V21.new_to_old_no_bridge
#print axioms Madhyamaka.Ch27V21.continuing_with_new
#print axioms Madhyamaka.Ch27V21.finite_last_terminal
#print axioms Madhyamaka.Ch27V21.finite_model_embedding
#print axioms Madhyamaka.Ch27V21.finite_observation_agrees
#print axioms Madhyamaka.Ch27V21.finite_infinite_boundary
#print axioms Madhyamaka.Ch27V21.finite_model_no_distinct_extension
#print axioms Madhyamaka.Ch27V21.same_state_distinct_times
#print axioms Madhyamaka.Ch27V21.full_nat_trajectory
#print axioms Madhyamaka.Ch27V21.full_nat_no_repeat
#print axioms Madhyamaka.Ch27V21.direct_positive
#print axioms Madhyamaka.Ch27V21.positive_target
#print axioms Madhyamaka.Ch27V21.positive_not_direct
#print axioms Madhyamaka.Ch27V21.existing_target_not_positive
#print axioms Madhyamaka.Ch27V21.two_state_alternating
#print axioms Madhyamaka.Ch27V21.infinite_carrier_can_stop
