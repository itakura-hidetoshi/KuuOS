import Lean
namespace Madhyamaka.Ch24V25

universe u v
variable {S : Type u} {T : Type v}
inductive Path (R : S → S → Prop) : Nat → S → S → Prop where
  | nil (s : S) : Path R 0 s s
  | step {n : Nat} {s t z : S} : R s t → Path R n t z → Path R (n+1) s z

def EmptyGoal (G : S → Prop) : Prop := ∀ t, ¬ G t
def Reaches (R : S → S → Prop) (G : S → Prop) (s : S) : Prop :=
  ∃ n t, Path R n s t ∧ G t
def NewReach (R : S → S → Prop) (G : S → Prop) (s : S) : Prop :=
  ¬ G s ∧ Reaches R G s
def Acts (R : S → S → Prop) (s : S) : Prop := ∃ t, R s t

theorem empty_goal_no_success (R : S → S → Prop) (G : S → Prop)
    (h : EmptyGoal G) (s : S) : ¬ Reaches R G s := by
  intro ⟨_,t,_,ht⟩
  exact h t ht

theorem empty_goal_iff_no_success_everywhere (R : S → S → Prop) (G : S → Prop) :
    EmptyGoal G ↔ ∀ s, ¬ Reaches R G s := by
  constructor
  · exact empty_goal_no_success R G
  · intro h s hs
    exact h s ⟨0,s,.nil s,hs⟩

theorem success_goal_nonempty (R : S → S → Prop) (G : S → Prop) (s : S)
    (h : Reaches R G s) : ∃ t, G t := by
  obtain ⟨_,t,_,ht⟩ := h
  exact ⟨t,ht⟩

theorem path_zero_eq (R : S → S → Prop) {s t : S} (h : Path R 0 s t) : s = t := by
  cases h
  rfl

theorem path_positive_if_different (R : S → S → Prop) {n : Nat} {s t : S}
    (h : Path R n s t) (d : s ≠ t) : 0 < n := by
  cases n with
  | zero => exact False.elim (d (path_zero_eq R h))
  | succ n => exact Nat.zero_lt_succ n

theorem new_success_positive (R : S → S → Prop) (G : S → Prop) (s : S)
    (h : NewReach R G s) : ∃ n t, 0 < n ∧ Path R n s t ∧ G t := by
  obtain ⟨hn,⟨n,t,hp,hg⟩⟩ := h
  refine ⟨n,t,path_positive_if_different R hp ?_,hp,hg⟩
  intro he
  exact hn (he.symm ▸ hg)

theorem initial_goal_reaches_zero (R : S → S → Prop) (G : S → Prop) (s : S)
    (h : G s) : Path R 0 s s ∧ Reaches R G s ∧ ¬ NewReach R G s :=
  ⟨.nil s,⟨0,s,.nil s,h⟩,fun hn => hn.1 h⟩

theorem positive_path_need_not_new (R : S → S → Prop) (G : S → Prop) (s : S)
    (h : R s s) (hg : G s) : Path R 1 s s ∧ ¬ NewReach R G s :=
  ⟨.step h (.nil _),fun hn => hn.1 hg⟩

theorem new_success_first_step (R : S → S → Prop) (G : S → Prop) (s : S)
    (h : NewReach R G s) : Acts R s := by
  obtain ⟨n,t,hn,hp,_⟩ := new_success_positive R G s h
  cases hp with
  | nil => omega
  | step hr _ => exact ⟨_,hr⟩

theorem path_preserves (R : S → S → Prop) (P : S → Prop)
    (closed : ∀ s t, P s → R s t → P t)
    {n : Nat} {s t : S} (h : Path R n s t) (hs : P s) : P t := by
  induction h with
  | nil => exact hs
  | step hr _ ih => exact ih (closed _ _ hs hr)

theorem barrier_no_success (R : S → S → Prop) (G P : S → Prop)
    (closed : ∀ s t, P s → R s t → P t)
    (sep : ∀ t, P t → ¬ G t) (s : S) (hs : P s) : ¬ Reaches R G s := by
  intro ⟨_,t,hp,hg⟩
  exact sep t (path_preserves R P closed hp hs) hg

def Identity (s t : Bool) : Prop := s = t
def Goal (s : Bool) : Prop := s = true

theorem nonempty_inaccessible :
    (∃ t, Goal t) ∧ ¬ Reaches Identity Goal false := by
  refine ⟨⟨true,rfl⟩,?_⟩
  apply barrier_no_success Identity Goal (fun b => b = false)
  · intro s t hs he
    exact he.symm.trans hs
  · intro t ht hg
    exact Bool.noConfusion (ht.symm.trans hg)
  · rfl

theorem activity_without_goal :
    Acts Identity false ∧ ¬ Reaches Identity (fun _ => False) false :=
  ⟨⟨false,rfl⟩,empty_goal_no_success Identity _ (fun _ h => h) false⟩

theorem different_destination_same_path :
    Path Identity 1 false false ∧
    Reaches Identity (fun b => b = false) false ∧ ¬ Reaches Identity Goal false :=
  ⟨.step rfl (.nil _),⟨1,false,.step rfl (.nil _),rfl⟩,nonempty_inaccessible.2⟩

theorem target_inclusion (R : S → S → Prop) (G H : S → Prop)
    (inc : ∀ t, G t → H t) (s : S) : Reaches R G s → Reaches R H s := by
  intro ⟨n,t,hp,hg⟩
  exact ⟨n,t,hp,inc t hg⟩

theorem intersection_success_both (R : S → S → Prop) (G H : S → Prop) (s : S)
    (h : Reaches R (fun t => G t ∧ H t) s) : Reaches R G s ∧ Reaches R H s :=
  ⟨target_inclusion R _ G (fun _ h => h.1) s h,target_inclusion R _ H (fun _ h => h.2) s h⟩

theorem separate_success_not_joint :
    Reaches (fun (_ _ : Bool) => True) Goal false ∧
    Reaches (fun (_ _ : Bool) => True) (fun b => b = false) false ∧
    ¬ Reaches (fun (_ _ : Bool) => True) (fun b => Goal b ∧ b = false) false := by
  refine ⟨⟨1,true,.step trivial (.nil _),rfl⟩,⟨0,false,.nil _,rfl⟩,?_⟩
  apply empty_goal_no_success
  intro b h
  exact Bool.noConfusion (h.1.symm.trans h.2)

theorem map_path (R : S → S → Prop) (Q : T → T → Prop) (f : S → T)
    (pres : ∀ s t, R s t → Q (f s) (f t))
    {n : Nat} {s t : S} (h : Path R n s t) : Path Q n (f s) (f t) := by
  induction h with
  | nil => exact .nil _
  | step hr _ ih => exact .step (pres _ _ hr) ih

theorem map_success (R : S → S → Prop) (Q : T → T → Prop) (f : S → T)
    (G : S → Prop) (H : T → Prop)
    (pres : ∀ s t, R s t → Q (f s) (f t))
    (target : ∀ t, G t → H (f t)) (s : S) (h : Reaches R G s) :
    Reaches Q H (f s) := by
  obtain ⟨n,t,hp,hg⟩ := h
  exact ⟨n,f t,map_path R Q f pres hp,target t hg⟩

theorem lift_path (R : S → S → Prop) (Q : T → T → Prop) (f : S → T)
    (lift : ∀ s z, Q (f s) z → ∃ t, R s t ∧ f t = z)
    {n : Nat} {x z : T} (h : Path Q n x z) :
    ∀ s, f s = x → ∃ t, Path R n s t ∧ f t = z := by
  induction h with
  | nil => intro s hs; exact ⟨s,.nil s,hs⟩
  | step hxy _ ih =>
    intro s hs
    have hv : Q (f s) _ := hs.symm ▸ hxy
    obtain ⟨t,ht,hft⟩ := lift s _ hv
    obtain ⟨v,hv,hfv⟩ := ih t hft
    exact ⟨v,.step ht hv,hfv⟩

theorem reflect_success (R : S → S → Prop) (Q : T → T → Prop) (f : S → T)
    (G : S → Prop) (H : T → Prop)
    (lift : ∀ s z, Q (f s) z → ∃ t, R s t ∧ f t = z)
    (target : ∀ t, H (f t) → G t) (s : S) (h : Reaches Q H (f s)) :
    Reaches R G s := by
  obtain ⟨n,z,hp,hz⟩ := h
  obtain ⟨t,ht,he⟩ := lift_path R Q f lift hp s rfl
  exact ⟨n,t,ht,target t (he.symm ▸ hz)⟩

theorem no_lift_counter :
    (∀ s t, Identity s t → True) ∧
    Reaches (fun (_ _ : Bool) => True) Goal false ∧ ¬ Reaches Identity Goal false :=
  ⟨fun _ _ _ => trivial,⟨1,true,.step trivial (.nil _),rfl⟩,nonempty_inaccessible.2⟩

def collapse (_ : Bool) : Unit := ()
theorem collapse_success_not_reflection :
    Reaches (fun (_ _ : Unit) => True) (fun _ => True) (collapse false) ∧
    ¬ Reaches Identity Goal false :=
  ⟨⟨0,(),.nil (),trivial⟩,nonempty_inaccessible.2⟩

def Death (p q : Bool) : Prop := p = true ∧ q = false
def Absent (p : Bool) : Prop := p = false
theorem death_implies_absent (p q : Bool) (h : Death p q) : Absent q := h.2
theorem initial_absent_not_death : Absent false ∧ ¬ Death false false :=
  ⟨rfl,fun h => Bool.noConfusion h.1⟩
theorem absent_goal_reaches_without_death :
    Reaches Identity Absent false ∧ ¬ NewReach Identity Absent false :=
  ⟨⟨0,false,.nil _,rfl⟩,fun h => h.1 rfl⟩
theorem new_absence_is_endpoint_death {R : Bool → Bool → Prop} (s : Bool)
    (h : NewReach R Absent s) : ∃ n t, Path R n s t ∧ Death s t := by
  obtain ⟨hn,⟨n,t,hp,hg⟩⟩ := h
  have hs : s = true := by cases s <;> simp [Absent] at *
  exact ⟨n,t,hp,hs,hg⟩

def Stable (f : Nat → Bool) (n : Nat) : Prop := ∀ k, f (n+k) = false
theorem stable_implies_absent (f : Nat → Bool) (n : Nat) (h : Stable f n) : Absent (f n) := h 0
def transient (n : Nat) : Bool := decide (n ≠ 1)
theorem temporary_death : Death (transient 0) (transient 1) := ⟨rfl,rfl⟩
theorem temporary_not_stable : ¬ Stable transient 1 := by
  intro h
  exact (by decide : transient 2 ≠ false) (h 1)
theorem stable_without_death : Stable (fun _ => false) 0 ∧ ¬ Death false false :=
  ⟨fun _ => rfl,initial_absent_not_death.2⟩

def observe (visible success : Bool) : Option Bool := if visible then some success else none
theorem missing_not_false : observe false true ≠ some false := by decide
theorem missing_success_same : observe false true = observe false false := by decide
theorem seen_success_reflects (v b : Bool) (h : observe v b = some true) : b = true := by
  cases v <;> cases b <;> simp_all [observe]
theorem visible_goal_reports (b : Bool) : observe true b = some b := rfl

def deliver (target recipient : Bool) (done : Bool) : Bool := (target == recipient) && done
theorem execution_wrong_recipient : deliver true false true = false := by decide
theorem right_recipient_no_execution : deliver true true false = false := by decide
theorem deliver_iff (t r d : Bool) : deliver t r d = true ↔ t = r ∧ d = true := by
  cases t <;> cases r <;> cases d <;> decide

def Scope (inside pass : Bool) : Bool := inside && pass
theorem out_of_scope_not_success : Scope false true = false := by decide
theorem criterion_change_same_endpoint : Scope true true ≠ Scope false true := by decide
theorem independent_scope_may_vary : Scope true false = Scope false true := by decide


theorem no_success_iff_disjoint_reach (R : S → S → Prop) (G : S → Prop) (s : S) :
    ¬ Reaches R G s ↔ ∀ n t, Path R n s t → ¬ G t := by
  constructor
  · intro h n t hp hg
    exact h ⟨n,t,hp,hg⟩
  · intro h ⟨n,t,hp,hg⟩
    exact h n t hp hg

theorem new_success_map (R : S → S → Prop) (Q : T → T → Prop) (f : S → T)
    (G : S → Prop) (H : T → Prop)
    (pres : ∀ s t, R s t → Q (f s) (f t))
    (target : ∀ t, G t → H (f t))
    (s : S) (reflect : H (f s) → G s) (h : NewReach R G s) : NewReach Q H (f s) :=
  ⟨fun hg => h.1 (reflect hg),map_success R Q f G H pres target s h.2⟩

theorem new_reach_can_collapse :
    NewReach (fun (_ _ : Bool) => True) Goal false ∧
    Reaches (fun (_ _ : Unit) => True) (fun _ => True) (collapse false) ∧
    ¬ NewReach (fun (_ _ : Unit) => True) (fun _ => True) (collapse false) := by
  refine ⟨⟨fun h => Bool.noConfusion h,⟨1,true,.step trivial (.nil _),rfl⟩⟩,
    collapse_success_not_reflection.1,?_⟩
  intro h
  exact h.1 trivial

abbrev TableGoal := Bool × Bool
def tableMember (G : TableGoal) (b : Bool) : Bool := if b then G.2 else G.1
def revealGoal (v : Bool) (G : TableGoal) : Option TableGoal := if v then some G else none
theorem unknown_goal_not_known_empty : revealGoal false (true,true) ≠ some (false,false) := by decide
theorem unknown_goal_masks_difference :
    revealGoal false (true,true) = revealGoal false (false,false) := by decide
theorem no_unknown_goal_decoder :
    ¬ ∃ f : Option TableGoal → Bool, ∀ v G, f (revealGoal v G) = (G.1 || G.2) := by
  intro ⟨f,h⟩
  have e := (h false (true,true)).symm.trans (h false (false,false))
  exact Bool.noConfusion e

def AllFuture (R : S → S → Prop) (G : S → Prop) (s : S) : Prop :=
  ∀ n t, Path R n s t → G t

theorem all_future_includes_current (R : S → S → Prop) (G : S → Prop) (s : S)
    (h : AllFuture R G s) : G s := h 0 s (.nil s)

theorem closed_goal_all_future (R : S → S → Prop) (G : S → Prop)
    (closed : ∀ s t, G s → R s t → G t) (s : S) (hs : G s) : AllFuture R G s :=
  fun _ _ p => path_preserves R G closed p hs

theorem all_future_iff_no_bad_reach (R : S → S → Prop) (G : S → Prop) (s : S) :
    AllFuture R G s ↔ ¬ Reaches R (fun t => ¬ G t) s := by
  constructor
  · intro h ⟨n,t,hp,hng⟩
    exact hng (h n t hp)
  · intro h n t hp
    exact Classical.byContradiction (fun hn => h ⟨n,t,hp,hn⟩)

theorem one_good_world_not_all_future :
    Reaches (fun (_ _ : Bool) => True) Absent false ∧
    ¬ AllFuture (fun (_ _ : Bool) => True) Absent false := by
  refine ⟨⟨0,false,.nil _,rfl⟩,?_⟩
  intro h
  exact Bool.noConfusion (h 1 true (.step trivial (.nil _)))

def Actual (performed spontaneous : Bool) : Bool := performed || spontaneous
theorem success_does_not_identify_action :
    Actual true false = Actual false true := by decide
theorem effect_can_be_masked : Actual true true = Actual false true := by decide

def knows (truth evidence : Bool) : Bool := truth && evidence
theorem unchanged_target_new_knowledge :
    knows true false = false ∧ knows true true = true := by decide


theorem transport_iff_of_lift (R : S → S → Prop) (Q : T → T → Prop)
    (f : S → T) (G : S → Prop) (H : T → Prop)
    (pres : ∀ s t, R s t → Q (f s) (f t))
    (lift : ∀ s z, Q (f s) z → ∃ t, R s t ∧ f t = z)
    (agree : ∀ s, G s ↔ H (f s)) (s : S) :
    Reaches R G s ↔ Reaches Q H (f s) :=
  ⟨map_success R Q f G H pres (fun t => (agree t).mp) s,
   reflect_success R Q f G H lift (fun t => (agree t).mpr) s⟩

theorem new_transport_iff_of_lift (R : S → S → Prop) (Q : T → T → Prop)
    (f : S → T) (G : S → Prop) (H : T → Prop)
    (pres : ∀ s t, R s t → Q (f s) (f t))
    (lift : ∀ s z, Q (f s) z → ∃ t, R s t ∧ f t = z)
    (agree : ∀ s, G s ↔ H (f s)) (s : S) :
    NewReach R G s ↔ NewReach Q H (f s) := by
  constructor
  · intro h
    exact ⟨fun ht => h.1 ((agree s).mpr ht),
      (transport_iff_of_lift R Q f G H pres lift agree s).mp h.2⟩
  · intro h
    exact ⟨fun ht => h.1 ((agree s).mp ht),
      (transport_iff_of_lift R Q f G H pres lift agree s).mpr h.2⟩

def erroneousRead (claim _actual : Bool) : Option Bool := some claim
theorem false_report_not_actual_absence : erroneousRead false true = some false := rfl
theorem false_report_requires_soundness (r : Bool → Option Bool)
    (sound : ∀ b, r b = some false → b = false) (b : Bool) (h : r b = some false) :
    b = false := sound b h

theorem target_version_not_path_identity :
    Path Identity 1 false false ∧ Goal false = False ∧ Absent false := by
  refine ⟨.step rfl (.nil _),?_,rfl⟩
  apply propext
  exact ⟨fun h => Bool.noConfusion h,False.elim⟩


#eval Lean.versionString
#print axioms empty_goal_no_success
#print axioms empty_goal_iff_no_success_everywhere
#print axioms success_goal_nonempty
#print axioms path_zero_eq
#print axioms path_positive_if_different
#print axioms new_success_positive
#print axioms initial_goal_reaches_zero
#print axioms positive_path_need_not_new
#print axioms new_success_first_step
#print axioms path_preserves
#print axioms barrier_no_success
#print axioms nonempty_inaccessible
#print axioms activity_without_goal
#print axioms different_destination_same_path
#print axioms target_inclusion
#print axioms intersection_success_both
#print axioms separate_success_not_joint
#print axioms map_path
#print axioms map_success
#print axioms lift_path
#print axioms reflect_success
#print axioms no_lift_counter
#print axioms collapse_success_not_reflection
#print axioms death_implies_absent
#print axioms initial_absent_not_death
#print axioms absent_goal_reaches_without_death
#print axioms new_absence_is_endpoint_death
#print axioms stable_implies_absent
#print axioms temporary_death
#print axioms temporary_not_stable
#print axioms stable_without_death
#print axioms missing_not_false
#print axioms missing_success_same
#print axioms seen_success_reflects
#print axioms visible_goal_reports
#print axioms execution_wrong_recipient
#print axioms right_recipient_no_execution
#print axioms deliver_iff
#print axioms out_of_scope_not_success
#print axioms criterion_change_same_endpoint
#print axioms independent_scope_may_vary
#print axioms no_success_iff_disjoint_reach
#print axioms new_success_map
#print axioms new_reach_can_collapse
#print axioms unknown_goal_not_known_empty
#print axioms unknown_goal_masks_difference
#print axioms no_unknown_goal_decoder
#print axioms all_future_includes_current
#print axioms closed_goal_all_future
#print axioms all_future_iff_no_bad_reach
#print axioms one_good_world_not_all_future
#print axioms success_does_not_identify_action
#print axioms effect_can_be_masked
#print axioms unchanged_target_new_knowledge
#print axioms transport_iff_of_lift
#print axioms new_transport_iff_of_lift
#print axioms false_report_not_actual_absence
#print axioms false_report_requires_soundness
#print axioms target_version_not_path_identity
end Madhyamaka.Ch24V25
