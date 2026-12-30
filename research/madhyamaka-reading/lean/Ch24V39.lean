import Lean
#eval Lean.versionString
namespace Madhyamaka.Ch24V39

inductive Reach {S : Type} (R : S → S → Prop) : S → S → Prop where
  | refl (x : S) : Reach R x x
  | tail {x y z : S} : Reach R x y → R y z → Reach R x z

theorem reach_step {S : Type} {R : S → S → Prop} {x y : S}
    (h : R x y) : Reach R x y := .tail (.refl x) h
theorem reach_trans {S : Type} {R : S → S → Prop} {x y z : S}
    (h : Reach R x y) (k : Reach R y z) : Reach R x z := by
  induction k with
  | refl => exact h
  | tail _ e ih => exact .tail ih e
theorem reach_monotone {S : Type} {R T : S → S → Prop}
    (sub : ∀ x y, R x y → T x y) {x y : S} (h : Reach R x y) : Reach T x y := by
  induction h with
  | refl => exact .refl _
  | tail _ e ih => exact .tail ih (sub _ _ e)

def Closed {S : Type} (R : S → S → Prop) (P : S → Prop) :=
  ∀ x y, R x y → P x → P y
def Invariant {S : Type} (R : S → S → Prop) (P : S → Prop) :=
  ∀ x y, R x y → (P x ↔ P y)

theorem closed_reach {S : Type} {R : S → S → Prop} {P : S → Prop}
    (h : Closed R P) {x y : S} (r : Reach R x y) (p : P x) : P y := by
  induction r with
  | refl => exact p
  | tail _ e ih => exact h _ _ e ih
theorem closed_of_reach {S : Type} {R : S → S → Prop} {P : S → Prop}
    (h : ∀ x y, Reach R x y → P x → P y) : Closed R P :=
  fun x y e p => h x y (reach_step e) p
theorem invariant_positive {S : Type} {R : S → S → Prop} {P : S → Prop}
    (h : Invariant R P) : Closed R P := fun x y e p => (h x y e).1 p
theorem invariant_negative {S : Type} {R : S → S → Prop} {P : S → Prop}
    (h : Invariant R P) : Closed R (fun x => ¬ P x) :=
  fun x y e p q => p ((h x y e).2 q)
theorem invariant_reach {S : Type} {R : S → S → Prop} {P : S → Prop}
    (h : Invariant R P) {x y : S} (r : Reach R x y) : P x ↔ P y := by
  induction r with
  | refl => exact Iff.rfl
  | tail _ e ih => exact ih.trans (h _ _ e)

def Attain {S : Type} (R : S → S → Prop) (G : S → Prop) (x : S) :=
  ∃ y, Reach R x y ∧ G y
def NewlyAttain {S : Type} (R : S → S → Prop) (G : S → Prop) (x : S) :=
  ¬ G x ∧ Attain R G x
def Eliminate {S : Type} (R : S → S → Prop) (B : S → Prop) (x : S) :=
  B x ∧ Attain R (fun y => ¬ B y) x

theorem invariant_no_new_attainment {S : Type} {R : S → S → Prop} {G : S → Prop}
    (h : Invariant R G) (x : S) : ¬ NewlyAttain R G x := by
  rintro ⟨hn,y,r,hy⟩
  exact hn ((invariant_reach h r).2 hy)
theorem invariant_no_elimination {S : Type} {R : S → S → Prop} {B : S → Prop}
    (h : Invariant R B) (x : S) : ¬ Eliminate R B x := by
  rintro ⟨hb,y,r,hn⟩
  exact hn ((invariant_reach h r).1 hb)
theorem attained_refutes_invariant {S : Type} {R : S → S → Prop} {G : S → Prop}
    {x : S} (h : NewlyAttain R G x) : ¬ Invariant R G :=
  fun hi => invariant_no_new_attainment hi x h
theorem eliminated_refutes_invariant {S : Type} {R : S → S → Prop} {B : S → Prop}
    {x : S} (h : Eliminate R B x) : ¬ Invariant R B :=
  fun hi => invariant_no_elimination hi x h
theorem hypothesis_refuted_by_gain {S : Type} {R : S → S → Prop} {G : S → Prop} {H : Prop}
    (bridge : H → Invariant R G) {x : S} (h : NewlyAttain R G x) : ¬ H :=
  fun hh => attained_refutes_invariant h (bridge hh)
theorem attainable_trans {S : Type} {R : S → S → Prop} {G : S → Prop}
    {x y : S} (r : Reach R x y) (h : Attain R G y) : Attain R G x := by
  obtain ⟨z,k,g⟩ := h
  exact ⟨z,reach_trans r k,g⟩
theorem attained_now {S : Type} {R : S → S → Prop} {G : S → Prop} {x : S}
    (h : G x) : Attain R G x := ⟨x,.refl x,h⟩
theorem joint_projects {S : Type} {R : S → S → Prop} {G H : S → Prop} {x : S}
    (h : Attain R (fun y => G y ∧ H y) x) : Attain R G x ∧ Attain R H x := by
  obtain ⟨y,r,g,h⟩ := h
  exact ⟨⟨y,r,g⟩,⟨y,r,h⟩⟩
theorem sequential_joint {S : Type} {R : S → S → Prop} {G H : S → Prop} {x : S}
    (cg : Closed R G) (hg : Attain R G x)
    (later : ∀ y, Reach R x y → G y → Attain R H y) :
    Attain R (fun z => G z ∧ H z) x := by
  obtain ⟨y,r,g⟩ := hg
  obtain ⟨z,k,h⟩ := later y r g
  exact ⟨z,reach_trans r k,closed_reach cg k g,h⟩

def Stable {S : Type} (R : S → S → Prop) (G : S → Prop) (x : S) :=
  ∀ y, Reach R x y → G y
theorem stable_now {S : Type} {R : S → S → Prop} {G : S → Prop} {x : S}
    (h : Stable R G x) : G x := h x (.refl x)
theorem stable_after {S : Type} {R : S → S → Prop} {G : S → Prop} {x y : S}
    (h : Stable R G x) (r : Reach R x y) : Stable R G y :=
  fun z k => h z (reach_trans r k)
theorem stable_of_closed {S : Type} {R : S → S → Prop} {G : S → Prop} {x : S}
    (h : Closed R G) (g : G x) : Stable R G x := fun _ r => closed_reach h r g
theorem stable_joint {S : Type} {R : S → S → Prop} {G H : S → Prop} {x : S}
    (h : Stable R G x) (k : Stable R H x) : Stable R (fun y => G y ∧ H y) x :=
  fun y r => ⟨h y r,k y r⟩
theorem joint_closed {S : Type} {R : S → S → Prop} {G H : S → Prop}
    (g : Closed R G) (h : Closed R H) : Closed R (fun y => G y ∧ H y) :=
  fun x y e p => ⟨g x y e p.1,h x y e p.2⟩
theorem joint_recovery_stable {S : Type} {R : S → S → Prop} {G H : S → Prop} {x : S}
    (g : Closed R G) (h : Closed R H) (hg : Attain R G x)
    (later : ∀ y, Reach R x y → G y → Attain R H y) :
    Attain R (Stable R (fun z => G z ∧ H z)) x := by
  obtain ⟨z,r,p⟩ := sequential_joint g hg later
  exact ⟨z,r,stable_of_closed (joint_closed g h) p⟩

inductive World where | start | acquired | cleared | both deriving DecidableEq
open World
def G : World → Prop := fun x => x = acquired ∨ x = both
def H : World → Prop := fun x => x = cleared ∨ x = both
def Fork (x y : World) := x = start ∧ (y = acquired ∨ y = cleared)
theorem fork_gain : Attain Fork G start :=
  ⟨acquired,reach_step ⟨rfl,Or.inl rfl⟩,Or.inl rfl⟩
theorem fork_clear : Attain Fork H start :=
  ⟨cleared,reach_step ⟨rfl,Or.inr rfl⟩,Or.inl rfl⟩
theorem fork_not_both : Closed Fork (fun x => x ≠ both) := by
  intro x y e hn
  rcases e.2 with h | h
  · subst y; decide
  · subst y; decide
theorem joint_requires_both {x : World} (p : G x ∧ H x) : x = both := by
  rcases p.1 with h | h
  · rcases p.2 with k | k
    · exact False.elim (by cases h.symm.trans k)
    · exact k
  · exact h
theorem fork_no_joint : ¬ Attain Fork (fun z => G z ∧ H z) start := by
  rintro ⟨z,r,p⟩
  exact (closed_reach fork_not_both r (by decide : start ≠ both)) (joint_requires_both p)
theorem separate_not_joint : Attain Fork G start ∧ Attain Fork H start ∧
    ¬ Attain Fork (fun z => G z ∧ H z) start :=
  ⟨fork_gain,fork_clear,fork_no_joint⟩

def Relapse (x y : Bool) := y = !x
def Well (x : Bool) := x = false
theorem relapse_eliminate : Eliminate Relapse (fun x => x = true) true :=
  ⟨rfl,false,reach_step rfl,by decide⟩
theorem relapse_not_stable : ¬ Stable Relapse Well false := by
  intro h
  have hh := h true (reach_step (by rfl : Relapse false true))
  cases hh
theorem attained_not_stable : Attain Relapse Well true ∧ ¬ Stable Relapse Well false :=
  ⟨⟨false,reach_step rfl,rfl⟩,relapse_not_stable⟩
theorem relapse_reachable_again : Reach Relapse true true :=
  .tail (reach_step (by rfl : Relapse true false)) (by rfl : Relapse false true)

def NoEdge (_x _y : Bool) : Prop := False
theorem noedge_reach_eq {x y : Bool} (h : Reach NoEdge x y) : x = y := by
  cases h with
  | refl => rfl
  | tail _ e => exact False.elim e
def OneWay (x y : Bool) := x = false ∧ y = true
theorem change_exists_off_start : ¬ Invariant OneWay (fun x => x = false) := by
  intro h
  have hf := (h false true ⟨rfl,rfl⟩).1 rfl
  cases hf
theorem noninvariant_not_desired_gain :
    ¬ Invariant OneWay (fun x => x = false) ∧
      ¬ Attain OneWay (fun x => x = false) true := by
  refine ⟨change_exists_off_start,?_⟩
  intro h
  obtain ⟨y,r,p⟩ := h
  have cl : Closed OneWay (fun x => x = true) := by
    intro x y e _
    exact e.2
  have ht := closed_reach cl r rfl
  cases ht.symm.trans p

def NoneObserved {S I : Type} (obs : S → I → Prop) (x : S) :=
  ∀ i, ¬ obs x i
def AllClear {S I : Type} (bad : S → I → Prop) (x : S) :=
  ∀ i, ¬ bad x i
theorem observed_clear {S I : Type} {bad obs : S → I → Prop} {x : S}
    (cover : ∀ i, bad x i → obs x i) (h : NoneObserved obs x) : AllClear bad x :=
  fun i b => h i (cover i b)
theorem actual_clear_no_records {S I : Type} {bad obs : S → I → Prop} {x : S}
    (sound : ∀ i, obs x i → bad x i) (h : AllClear bad x) : NoneObserved obs x :=
  fun i o => h i (sound i o)
theorem empty_observation_hidden_bad :
    NoneObserved (fun (_ : Unit) (_ : Unit) => False) () ∧
    ¬ AllClear (fun (_ : Unit) (_ : Unit) => True) () :=
  ⟨fun _ h => h,fun h => h () trivial⟩
theorem stable_clear_iff_all_future {S I : Type} {bad : S → I → Prop} {R : S → S → Prop} {x : S} :
    Stable R (AllClear bad) x ↔ ∀ y, Reach R x y → ∀ i, ¬ bad y i := Iff.rfl
theorem sequential_joint_witness {S : Type} {R : S → S → Prop} {G H : S → Prop}
    {x : S} (h : Attain R G x)
    (later : ∀ y, Reach R x y → G y →
      ∃ z, Reach R y z ∧ G z ∧ H z) :
    Attain R (fun z => G z ∧ H z) x := by
  obtain ⟨y,r,g⟩ := h
  obtain ⟨z,k,gz,hz⟩ := later y r g
  exact ⟨z,reach_trans r k,gz,hz⟩

theorem all_clear_closed {S I : Type} {R : S → S → Prop} {bad : S → I → Prop}
    (h : ∀ i, Closed R (fun x => ¬ bad x i)) : Closed R (AllClear bad) :=
  fun x y e p i => h i x y e (p i)
theorem stable_all_clear {S I : Type} {R : S → S → Prop} {bad : S → I → Prop}
    (h : ∀ i, Closed R (fun x => ¬ bad x i)) {x : S} (p : AllClear bad x) :
    Stable R (AllClear bad) x := stable_of_closed (all_clear_closed h) p
theorem all_clear_not_cause_absence :
    ∃ bad cause : Bool → Prop, ¬ bad false ∧ cause false :=
  ⟨fun _ => False,fun _ => True,fun h => h,trivial⟩
theorem cleared_each_not_joint :
    (∀ i : Bool, Attain Fork (fun z => ¬ (if i then ¬ G z else ¬ H z)) start) ∧
      ¬ Attain Fork (fun z => G z ∧ H z) start := by
  constructor
  · intro i
    cases i
    · obtain ⟨y,r,h⟩ := fork_clear
      exact ⟨y,r,fun hn => hn h⟩
    · obtain ⟨y,r,g⟩ := fork_gain
      exact ⟨y,r,fun hn => hn g⟩
  · exact fork_no_joint
end Madhyamaka.Ch24V39
#print axioms Madhyamaka.Ch24V39.reach_step
#print axioms Madhyamaka.Ch24V39.reach_trans
#print axioms Madhyamaka.Ch24V39.reach_monotone
#print axioms Madhyamaka.Ch24V39.closed_reach
#print axioms Madhyamaka.Ch24V39.closed_of_reach
#print axioms Madhyamaka.Ch24V39.invariant_positive
#print axioms Madhyamaka.Ch24V39.invariant_negative
#print axioms Madhyamaka.Ch24V39.invariant_reach
#print axioms Madhyamaka.Ch24V39.invariant_no_new_attainment
#print axioms Madhyamaka.Ch24V39.invariant_no_elimination
#print axioms Madhyamaka.Ch24V39.attained_refutes_invariant
#print axioms Madhyamaka.Ch24V39.eliminated_refutes_invariant
#print axioms Madhyamaka.Ch24V39.hypothesis_refuted_by_gain
#print axioms Madhyamaka.Ch24V39.attainable_trans
#print axioms Madhyamaka.Ch24V39.attained_now
#print axioms Madhyamaka.Ch24V39.joint_projects
#print axioms Madhyamaka.Ch24V39.sequential_joint
#print axioms Madhyamaka.Ch24V39.stable_now
#print axioms Madhyamaka.Ch24V39.stable_after
#print axioms Madhyamaka.Ch24V39.stable_of_closed
#print axioms Madhyamaka.Ch24V39.stable_joint
#print axioms Madhyamaka.Ch24V39.joint_closed
#print axioms Madhyamaka.Ch24V39.joint_recovery_stable
#print axioms Madhyamaka.Ch24V39.fork_gain
#print axioms Madhyamaka.Ch24V39.fork_clear
#print axioms Madhyamaka.Ch24V39.fork_not_both
#print axioms Madhyamaka.Ch24V39.joint_requires_both
#print axioms Madhyamaka.Ch24V39.fork_no_joint
#print axioms Madhyamaka.Ch24V39.separate_not_joint
#print axioms Madhyamaka.Ch24V39.relapse_eliminate
#print axioms Madhyamaka.Ch24V39.relapse_not_stable
#print axioms Madhyamaka.Ch24V39.attained_not_stable
#print axioms Madhyamaka.Ch24V39.relapse_reachable_again
#print axioms Madhyamaka.Ch24V39.noedge_reach_eq
#print axioms Madhyamaka.Ch24V39.change_exists_off_start
#print axioms Madhyamaka.Ch24V39.noninvariant_not_desired_gain
#print axioms Madhyamaka.Ch24V39.observed_clear
#print axioms Madhyamaka.Ch24V39.actual_clear_no_records
#print axioms Madhyamaka.Ch24V39.empty_observation_hidden_bad
#print axioms Madhyamaka.Ch24V39.stable_clear_iff_all_future
#print axioms Madhyamaka.Ch24V39.sequential_joint_witness
#print axioms Madhyamaka.Ch24V39.all_clear_closed
#print axioms Madhyamaka.Ch24V39.stable_all_clear
#print axioms Madhyamaka.Ch24V39.all_clear_not_cause_absence
#print axioms Madhyamaka.Ch24V39.cleared_each_not_joint
