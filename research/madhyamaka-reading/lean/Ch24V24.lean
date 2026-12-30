import Lean
namespace Madhyamaka.Ch24V24

universe u
variable {S : Type u}
def Fixed (m : S → Nat) : Prop := ∀ s t, m s = m t
def Improves (m : S → Nat) (s t : S) : Prop := m s < m t

theorem fixed_no_improvement (m : S → Nat) (h : Fixed m) (s t : S) : ¬ Improves m s t := by
  unfold Improves
  rw [h s t]
  exact Nat.lt_irrefl _

theorem improvement_not_fixed (m : S → Nat) (s t : S) (hi : Improves m s t) : ¬ Fixed m :=
  fun hf => fixed_no_improvement m hf s t hi

theorem bridge_excludes_improvement (ess : Prop) (m : S → Nat)
    (bridge : ess → Fixed m) (he : ess) (s t : S) : ¬ Improves m s t :=
  fixed_no_improvement m (bridge he) s t

inductive Steps (R : S → S → Prop) : Nat → S → S → Prop where
  | nil (s : S) : Steps R 0 s s
  | cons {n : Nat} {s t v : S} : R s t → Steps R n t v → Steps R (n+1) s v

def Reach (R : S → S → Prop) (s t : S) : Prop := ∃ n, Steps R n s t
def GoalReach (R : S → S → Prop) (G : S → Prop) (s : S) : Prop :=
  ∃ t, Reach R s t ∧ G t
def Closed (R : S → S → Prop) (P : S → Prop) : Prop :=
  ∀ s t, P s → R s t → P t

theorem reach_refl (R : S → S → Prop) (s : S) : Reach R s s := ⟨0, .nil s⟩
theorem reach_one (R : S → S → Prop) {s t : S} (h : R s t) : Reach R s t :=
  ⟨1, .cons h (.nil t)⟩

theorem steps_append (R : S → S → Prop) {m n : Nat} {s t v : S}
    (h : Steps R m s t) (k : Steps R n t v) : Steps R (n+m) s v := by
  induction h with
  | nil => exact k
  | cons hst _ ih => exact .cons hst (ih k)

theorem reach_trans (R : S → S → Prop) {s t v : S} (h : Reach R s t)
    (k : Reach R t v) : Reach R s v := by
  obtain ⟨m,hm⟩ := h
  obtain ⟨n,hn⟩ := k
  exact ⟨n+m, steps_append R hm hn⟩

theorem steps_closed (R : S → S → Prop) (P : S → Prop) (hc : Closed R P)
    {n : Nat} {s t : S} (h : Steps R n s t) (hs : P s) : P t := by
  induction h with
  | nil => exact hs
  | cons he _ ih => exact ih (hc _ _ hs he)

theorem reach_closed (R : S → S → Prop) (P : S → Prop) (hc : Closed R P)
    {s t : S} (h : Reach R s t) (hs : P s) : P t := by
  obtain ⟨n,hn⟩ := h
  exact steps_closed R P hc hn hs

theorem closed_blocks_goal (R : S → S → Prop) (P G : S → Prop)
    (hc : Closed R P) (disj : ∀ t, P t → ¬ G t) (s : S) (hs : P s) :
    ¬ GoalReach R G s := by
  intro ⟨t,ht,hg⟩
  exact disj t (reach_closed R P hc ht hs) hg

theorem goal_already (R : S → S → Prop) (G : S → Prop) (s : S) (h : G s) :
    GoalReach R G s := ⟨s,reach_refl R s,h⟩

theorem goal_via_step (R : S → S → Prop) (G : S → Prop) {s t : S}
    (h : R s t) (k : GoalReach R G t) : GoalReach R G s := by
  obtain ⟨v,hv,hg⟩ := k
  exact ⟨v,reach_trans R (reach_one R h) hv,hg⟩

theorem reachable_goal_bounded (R : S → S → Prop) (G : S → Prop)
    (rank : S → Nat) (progress : ∀ s, ¬ G s → ∃ t, R s t ∧ rank t < rank s) :
    ∀ fuel s, rank s < fuel → ∃ n t, Steps R n s t ∧ G t ∧ n ≤ rank s := by
  intro fuel
  induction fuel with
  | zero => intro s h; omega
  | succ k ih =>
    intro s hs
    by_cases hg : G s
    · exact ⟨0,s,.nil s,hg,Nat.zero_le _⟩
    · obtain ⟨t,hrt,hl⟩ := progress s hg
      have hk : rank t < k := by omega
      obtain ⟨n,v,hpath,hgoal,hbound⟩ := ih t hk
      exact ⟨n+1,v,.cons hrt hpath,hgoal,by omega⟩

theorem reachable_goal_of_progress (R : S → S → Prop) (G : S → Prop)
    (rank : S → Nat) (progress : ∀ s, ¬ G s → ∃ t, R s t ∧ rank t < rank s) (s : S) :
    GoalReach R G s := by
  obtain ⟨n,t,hp,hg,_⟩ := reachable_goal_bounded R G rank progress (rank s+1) s (Nat.lt_succ_self _)
  exact ⟨t,⟨n,hp⟩,hg⟩

theorem subset_reach {R Q : S → S → Prop} (inc : ∀ s t, R s t → Q s t)
    {n : Nat} {s t : S} (h : Steps R n s t) : Steps Q n s t := by
  induction h with
  | nil => exact .nil _
  | cons he _ ih => exact .cons (inc _ _ he) ih

theorem closed_goal_stable (R : S → S → Prop) (G : S → Prop)
    (h : Closed R G) {s t : S} (hs : G s) (ht : Reach R s t) : G t :=
  reach_closed R G h ht hs

def Stagnant (s t : Bool) : Prop := s = t
def Hit (s : Bool) : Prop := s = true

theorem stagnant_closed : Closed Stagnant (fun s => s = false) := by
  intro s t hs h
  exact h.symm.trans hs

theorem nonfixed_not_reachable :
    (¬ Fixed (fun b : Bool => if b then 1 else 0)) ∧
    ¬ GoalReach Stagnant Hit false := by
  constructor
  · intro h
    exact (by decide : (0 : Nat) ≠ 1) (h false true)
  · exact closed_blocks_goal Stagnant _ Hit stagnant_closed (fun t ht hg => Bool.noConfusion (ht.symm.trans hg)) false rfl

theorem decreasing_alone_vacuous :
    (∀ s t : Bool, False → (if t then 1 else 0) < (if s then 1 else 0)) ∧
    ¬ GoalReach (fun (_ _ : Bool) => False) Hit false := by
  constructor
  · intro _ _ hf; contradiction
  · apply closed_blocks_goal _ (fun b => b = false) Hit
    · intro _ _ _ hf; contradiction
    · intro t ht hg; exact Bool.noConfusion (ht.symm.trans hg)
    · rfl

inductive Action where | prepare | train | idle | forget deriving DecidableEq, Repr
structure State where
  ready : Bool
  skill : Bool
  deriving DecidableEq, Repr

def init : State := ⟨false,false⟩
def prepared : State := ⟨true,false⟩
def trained : State := ⟨true,true⟩
def move (s : State) (a : Action) : State :=
  match a with
  | .prepare => {s with ready := true}
  | .train => {s with skill := s.skill || s.ready}
  | .idle => s
  | .forget => {s with skill := false}

def Effort (s : State) : Nat := if s.skill then 1 else 0
def Target (s : State) : Prop := s.skill = true
def AnyMove (s t : State) : Prop := ∃ a, move s a = t
def TrainingOnly (s t : State) : Prop := move s .train = t

theorem preparation_changes_condition : move init .prepare = prepared := by decide
theorem preparation_not_skill : Effort (move init .prepare) = Effort init := by decide
theorem training_without_condition_stalls : move init .train = init := by decide
theorem prepared_training : move prepared .train = trained := by decide
theorem trained_training_no_increase : Effort (move trained .train) = Effort trained := by decide
theorem trained_forgetting : move trained .forget = prepared := by decide

theorem two_step_cultivation : Steps AnyMove 2 init trained :=
  .cons ⟨.prepare,preparation_changes_condition⟩ (.cons ⟨.train,prepared_training⟩ (.nil _))

theorem cultivation_reaches_target : GoalReach AnyMove Target init :=
  ⟨trained,⟨2,two_step_cultivation⟩,rfl⟩

theorem target_not_closed : ¬ Closed AnyMove Target := by
  intro h
  have bad := h trained prepared rfl ⟨.forget,trained_forgetting⟩
  exact Bool.noConfusion bad

theorem train_only_closed_at_init : Closed TrainingOnly (fun s => s = init) := by
  intro s t hs h
  subst s
  exact h.symm

theorem train_only_failure : ¬ GoalReach TrainingOnly Target init := by
  apply closed_blocks_goal TrainingOnly (fun s => s = init) Target train_only_closed_at_init
  · intro t ht hg
    subst t
    exact Bool.noConfusion hg
  · rfl

theorem prepare_then_train_not_reverse :
    move (move init .prepare) .train ≠ move (move init .train) .prepare := by decide

def executed (available selected authorized : Bool) : Bool := available && selected && authorized
def run (s : State) (a : Action) (available selected authorized : Bool) : State :=
  if executed available selected authorized then move s a else s

theorem not_available_keeps_state (s : State) (a : Action) (b c : Bool) :
    run s a false b c = s := by simp [run, executed]
theorem not_selected_keeps_state (s : State) (a : Action) (b c : Bool) :
    run s a b false c = s := by cases b <;> simp [run, executed]
theorem not_authorized_keeps_state (s : State) (a : Action) (b c : Bool) :
    run s a b c false = s := by cases b <;> cases c <;> simp [run, executed]
theorem all_three_do_move (s : State) (a : Action) : run s a true true true = move s a := rfl

theorem executed_training_can_stall : run init .train true true true = init := by decide
theorem authorized_not_enough : run prepared .train false false true = prepared := by decide

def intervention (s : State) (doTrain : Bool) : State :=
  if doTrain then move s .train else move s .idle

theorem training_effect_prepared :
    Effort (intervention prepared true) > Effort (intervention prepared false) := by decide
theorem training_effect_absent :
    Effort (intervention init true) = Effort (intervention init false) := by decide

def ModelA (practice _context : Bool) : Bool := practice
def ModelB (_practice context : Bool) : Bool := context
theorem observational_agreement : ∀ b, ModelA b b = ModelB b b := by intro b; rfl
theorem controlled_effect_differs : ModelA true false ≠ ModelA false false ∧
    ModelB true false = ModelB false false := by decide

def seen (visible : Bool) (s : State) : Option Bool := if visible then some s.skill else none
theorem hidden_skills_same : seen false init = seen false trained := by decide
theorem missing_is_not_failure : seen false trained ≠ some false := by decide
theorem visible_different_skill : seen true init ≠ seen true trained := by decide
theorem revealed_not_changed : seen false trained ≠ seen true trained ∧ move trained .idle = trained := by decide


def Rank (s : State) : Nat := if s.skill then 0 else if s.ready then 1 else 2
theorem rank_progress (s : State) (hn : ¬ Target s) :
    ∃ t, AnyMove s t ∧ Rank t < Rank s := by
  cases s with
  | mk r k =>
    cases k
    · cases r
      · exact ⟨prepared,⟨.prepare,rfl⟩,by decide⟩
      · exact ⟨trained,⟨.train,rfl⟩,by decide⟩
    · exact False.elim (hn rfl)

theorem all_states_reachable (s : State) : GoalReach AnyMove Target s :=
  reachable_goal_of_progress AnyMove Target Rank rank_progress s

def NoForget (s t : State) : Prop := ∃ a, a ≠ .forget ∧ move s a = t
theorem no_forget_preserves_target : Closed NoForget Target := by
  intro s t hs ⟨a,ha,he⟩
  subst t
  cases a
  · exact hs
  · simp [Target, move, Target] at *
    simp [hs]
  · exact hs
  · exact False.elim (ha rfl)

theorem no_forget_subset : ∀ s t, NoForget s t → AnyMove s t := by
  intro s t ⟨a,_,h⟩
  exact ⟨a,h⟩

theorem idle_can_delay_reachable_goal :
    GoalReach AnyMove Target init ∧ (∀ _n : Nat, move init .idle = init) ∧ ¬ Target init := by
  exact ⟨cultivation_reaches_target,fun _ => rfl, by unfold Target; decide⟩

def DeadEnd (s t : Nat) : Prop := s = 0 ∧ t = 1
theorem local_progress_not_global :
    (∃ s t, DeadEnd s t ∧ s < t) ∧ ¬ GoalReach DeadEnd (fun n => n = 2) 0 := by
  refine ⟨⟨0,1,⟨rfl,rfl⟩,by decide⟩,?_⟩
  apply closed_blocks_goal DeadEnd (fun n => n ≤ 1) (fun n => n = 2)
  · intro s t _ he
    rw [he.2]
    exact Nat.le_refl _
  · intro t ht hg
    rw [hg] at ht
    omega
  · decide

theorem target_condition_does_not_identify_state :
    Effort init = Effort prepared ∧ init ≠ prepared := by decide

theorem observable_improvement_not_training_cause :
    ModelB false false = false ∧ ModelB false true = true := by decide

theorem no_fixed_measure_not_enough_for_target :
    Improves Effort prepared trained ∧ ¬ GoalReach TrainingOnly Target init :=
  ⟨by unfold Improves; decide,train_only_failure⟩

theorem initially_goal_no_cultivation_needed : Steps AnyMove 0 trained trained ∧ Target trained :=
  ⟨.nil _, rfl⟩


theorem goal_unreachable_iff_barrier (R : S → S → Prop) (G : S → Prop) (s : S) :
    ¬ GoalReach R G s ↔ ∃ P : S → Prop, P s ∧ Closed R P ∧ (∀ t, P t → ¬ G t) := by
  constructor
  · intro h
    refine ⟨Reach R s, reach_refl R s, ?_, ?_⟩
    · intro x y hx he
      exact reach_trans R hx (reach_one R he)
    · intro t ht hg
      exact h ⟨t,ht,hg⟩
  · intro ⟨P,hs,hc,hd⟩
    exact closed_blocks_goal R P G hc hd s hs

def Suffering (_s : State) : Nat := 1
theorem suffering_fixed_skill_improves :
    Fixed Suffering ∧ Improves Effort prepared trained := by
  exact ⟨fun _ _ => rfl, by unfold Improves; decide⟩

theorem constant_coordinate_not_skill_fixed :
    Fixed (fun _ : State => 1) ∧ ¬ Fixed Effort := by
  exact ⟨fun _ _ => rfl, improvement_not_fixed Effort prepared trained (by unfold Improves; decide)⟩

theorem suffering_bridge_blocks_reduction (ess : Prop) (s t : State)
    (d : State → Nat) (bridge : ess → Fixed d) (he : ess) : ¬ d t < d s :=
  fixed_no_improvement d (bridge he) t s

def Labeled (s : State) (a : Action) (t : State) : Prop := move s a = t
theorem erased_action_label_not_identifiable :
    Labeled init .train init ∧ Labeled init .idle init ∧ Action.train ≠ Action.idle := by
  exact ⟨rfl,rfl,by decide⟩

def maintain (s : State) (practice : Bool) : State :=
  if practice then s else move s .forget
theorem maintenance_without_gain :
    Effort (maintain trained true) = Effort trained ∧
    Effort (maintain trained false) < Effort trained := by decide

theorem condition_observation_does_not_decode_effect :
    ¬ ∃ d : Nat → Bool, ∀ s, d (Effort s) = s.ready := by
  intro ⟨d,h⟩
  have e := (h init).symm.trans (h prepared)
  exact Bool.noConfusion e


#eval Lean.versionString
#print axioms fixed_no_improvement
#print axioms improvement_not_fixed
#print axioms bridge_excludes_improvement
#print axioms reach_refl
#print axioms reach_one
#print axioms steps_append
#print axioms reach_trans
#print axioms steps_closed
#print axioms reach_closed
#print axioms closed_blocks_goal
#print axioms goal_already
#print axioms goal_via_step
#print axioms reachable_goal_bounded
#print axioms reachable_goal_of_progress
#print axioms subset_reach
#print axioms closed_goal_stable
#print axioms stagnant_closed
#print axioms nonfixed_not_reachable
#print axioms decreasing_alone_vacuous
#print axioms preparation_changes_condition
#print axioms preparation_not_skill
#print axioms training_without_condition_stalls
#print axioms prepared_training
#print axioms trained_training_no_increase
#print axioms trained_forgetting
#print axioms two_step_cultivation
#print axioms cultivation_reaches_target
#print axioms target_not_closed
#print axioms train_only_closed_at_init
#print axioms train_only_failure
#print axioms prepare_then_train_not_reverse
#print axioms not_available_keeps_state
#print axioms not_selected_keeps_state
#print axioms not_authorized_keeps_state
#print axioms all_three_do_move
#print axioms executed_training_can_stall
#print axioms authorized_not_enough
#print axioms training_effect_prepared
#print axioms training_effect_absent
#print axioms observational_agreement
#print axioms controlled_effect_differs
#print axioms hidden_skills_same
#print axioms missing_is_not_failure
#print axioms visible_different_skill
#print axioms revealed_not_changed
#print axioms rank_progress
#print axioms all_states_reachable
#print axioms no_forget_preserves_target
#print axioms no_forget_subset
#print axioms idle_can_delay_reachable_goal
#print axioms local_progress_not_global
#print axioms target_condition_does_not_identify_state
#print axioms observable_improvement_not_training_cause
#print axioms no_fixed_measure_not_enough_for_target
#print axioms initially_goal_no_cultivation_needed
#print axioms goal_unreachable_iff_barrier
#print axioms suffering_fixed_skill_improves
#print axioms constant_coordinate_not_skill_fixed
#print axioms suffering_bridge_blocks_reduction
#print axioms erased_action_label_not_identifiable
#print axioms maintenance_without_gain
#print axioms condition_observation_does_not_decode_effect
end Madhyamaka.Ch24V24
