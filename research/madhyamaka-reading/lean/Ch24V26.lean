import Lean
namespace Madhyamaka.Ch24V26

universe u v
variable {W : Type u} {O : Type v}
def Known (P : W → Prop) (q : W → Bool) (b : Bool) : Prop :=
  (∃ w, P w) ∧ ∀ w, P w → q w = b
def Ambiguous (P : W → Prop) (q : W → Bool) : Prop :=
  (∃ w, P w ∧ q w = true) ∧ (∃ w, P w ∧ q w = false)
def Inconsistent (P : W → Prop) : Prop := ∀ w, ¬ P w
def Refine (P : W → Prop) (obs : W → O) (o : O) : W → Prop :=
  fun w => P w ∧ obs w = o

theorem known_factive (P : W → Prop) (q : W → Bool) (b : Bool) (w : W)
    (h : Known P q b) (hw : P w) : q w = b := h.2 w hw

theorem known_unique (P : W → Prop) (q : W → Bool) (a b : Bool)
    (ha : Known P q a) (hb : Known P q b) : a = b := by
  obtain ⟨w,hw⟩ := ha.1
  exact (ha.2 w hw).symm.trans (hb.2 w hw)

theorem empty_not_known (P : W → Prop) (q : W → Bool) (b : Bool)
    (h : Inconsistent P) : ¬ Known P q b := by
  intro hk
  obtain ⟨w,hw⟩ := hk.1
  exact h w hw

theorem empty_vacuous_agreement (P : W → Prop) (q : W → Bool) (b : Bool)
    (h : Inconsistent P) : ∀ w, P w → q w = b := by
  intro w hw
  exact False.elim (h w hw)

theorem refinement_retains (P Q : W → Prop) (q : W → Bool) (b : Bool)
    (inc : ∀ w, Q w → P w) (inh : ∃ w, Q w) (h : Known P q b) :
    Known Q q b := ⟨inh,fun w hw => h.2 w (inc w hw)⟩

theorem actual_refinement (P : W → Prop) (obs : W → O) (w : W) (h : P w) :
    Refine P obs (obs w) w := ⟨h,rfl⟩

theorem correct_observation_preserves (P : W → Prop) (q : W → Bool)
    (obs : W → O) (w : W) (b : Bool) (hw : P w) (h : Known P q b) :
    Known (Refine P obs (obs w)) q b :=
  refinement_retains P _ q b (fun _ h => h.1) ⟨w,actual_refinement P obs w hw⟩ h

theorem refinement_order (P : W → Prop) (f g : W → O) (a b : O) (w : W) :
    Refine (Refine P f a) g b w ↔ Refine (Refine P g b) f a w := by
  constructor
  · intro ⟨⟨hp,hf⟩,hg⟩
    exact ⟨⟨hp,hg⟩,hf⟩
  · intro ⟨⟨hp,hg⟩,hf⟩
    exact ⟨⟨hp,hf⟩,hg⟩

theorem ambiguity_excludes_known (P : W → Prop) (q : W → Bool) (b : Bool)
    (h : Ambiguous P q) : ¬ Known P q b := by
  intro hk
  obtain ⟨⟨x,hx,ht⟩,⟨y,hy,hf⟩⟩ := h
  have a := (hk.2 x hx).symm.trans ht
  have c := (hk.2 y hy).symm.trans hf
  exact Bool.noConfusion (a.symm.trans c)

theorem nonempty_cases (P : W → Prop) (q : W → Bool) (h : ∃ w, P w) :
    Known P q true ∨ Known P q false ∨ Ambiguous P q := by
  classical
  by_cases ht : ∀ w, P w → q w = true
  · exact Or.inl ⟨h,ht⟩
  · by_cases hf : ∀ w, P w → q w = false
    · exact Or.inr (Or.inl ⟨h,hf⟩)
    · right; right
      constructor
      · apply Classical.byContradiction
        intro hn
        apply hf
        intro w hw
        cases hq : q w
        · rfl
        · exact False.elim (hn ⟨w,hw,hq⟩)
      · apply Classical.byContradiction
        intro hn
        apply ht
        intro w hw
        cases hq : q w
        · exact False.elim (hn ⟨w,hw,hq⟩)
        · rfl

theorem unknown_not_false (P : W → Prop) (q : W → Bool) (h : Ambiguous P q) :
    ¬ Known P q true ∧ ¬ Known P q false :=
  ⟨ambiguity_excludes_known _ _ _ h,ambiguity_excludes_known _ _ _ h⟩

theorem constant_observation_no_gain (P : W → Prop) (q : W → Bool)
    (obs : W → O) (o : O) (hc : ∀ w, P w → obs w = o) (b : Bool) :
    Known (Refine P obs o) q b ↔ Known P q b := by
  constructor
  · intro ⟨⟨w,hw,_⟩,h⟩
    exact ⟨⟨w,hw⟩,fun w hp => h w ⟨hp,hc w hp⟩⟩
  · intro ⟨⟨w,hw⟩,h⟩
    exact ⟨⟨w,hw,hc w hw⟩,fun w hp => h w hp.1⟩

theorem observation_separation_gives_knowledge (P : W → Prop) (q : W → Bool)
    (obs : W → O) (w : W) (hw : P w)
    (separates : ∀ v, P v → obs v = obs w → q v = q w) :
    Known (Refine P obs (obs w)) q (q w) :=
  ⟨⟨w,actual_refinement P obs w hw⟩,fun v hv => separates v hv.1 hv.2⟩

theorem indistinguishable_no_decoder (obs : W → O) (q : W → Bool)
    (x y : W) (h : obs x = obs y) (diff : q x ≠ q y) :
    ¬ ∃ f : O → Bool, ∀ w, f (obs w) = q w := by
  intro ⟨f,hf⟩
  exact diff ((hf x).symm.trans ((congrArg f h).trans (hf y)))

theorem same_obs_refinement (P : W → Prop) (obs : W → O) (x y : W)
    (h : obs x = obs y) (v : W) :
    Refine P obs (obs x) v ↔ Refine P obs (obs y) v := by rw [h]

theorem indistinguishable_blocks_known (P : W → Prop) (q : W → Bool)
    (obs : W → O) (x y : W) (hx : P x) (hy : P y)
    (eq : obs x = obs y) (ne : q x ≠ q y) (b : Bool) :
    ¬ Known (Refine P obs (obs x)) q b := by
  intro h
  exact ne ((h.2 x ⟨hx,rfl⟩).trans (h.2 y ⟨hy,eq.symm⟩).symm)

def All (_b : Bool) : Prop := True
def Ask (b : Bool) : Bool := b
def Blind (_ : Bool) : Unit := ()
def Read (b : Bool) : Bool := b

theorem blind_ambiguous : Ambiguous All Ask :=
  ⟨⟨true,trivial,rfl⟩,⟨false,trivial,rfl⟩⟩

theorem blind_reobserve_no_gain (b : Bool) :
    ¬ Known (Refine All Blind ()) Ask b := by
  intro h
  exact ambiguity_excludes_known All Ask b blind_ambiguous
    ((constant_observation_no_gain All Ask Blind () (fun _ _ => rfl) b).mp h)

theorem read_true_learns : Known (Refine All Read true) Ask true := by
  exact ⟨⟨true,trivial,rfl⟩,fun v hv => hv.2⟩

theorem read_false_learns : Known (Refine All Read false) Ask false := by
  exact ⟨⟨false,trivial,rfl⟩,fun v hv => hv.2⟩

theorem contradictory_observations_empty :
    Inconsistent (Refine (Refine All Read true) Read false) := by
  intro w h
  exact Bool.noConfusion (h.1.2.symm.trans h.2)

theorem contradictory_observations_not_known (b : Bool) :
    ¬ Known (Refine (Refine All Read true) Read false) Ask b :=
  empty_not_known _ _ _ contradictory_observations_empty

theorem actual_world_stays_same_new_knowledge :
    Ask true = true ∧ ¬ Known All Ask true ∧ Known (Refine All Read true) Ask true :=
  ⟨rfl,ambiguity_excludes_known _ _ _ blind_ambiguous,read_true_learns⟩

def Observe (visible : Bool) (truth : Bool) : Option Bool :=
  if visible then some truth else none
theorem missing_not_false : Observe false true ≠ some false := by decide
theorem missing_truths_equal : Observe false true = Observe false false := by decide
theorem visible_reflects (v w : Bool) (r : Observe v w = some true) : w = true := by
  cases v <;> cases w <;> simp_all [Observe]

def Update (P : W → Prop) (obs : W → O) (r : Option O) : W → Prop :=
  fun w => P w ∧ match r with
    | none => True
    | some value => obs w = value

theorem update_none (P : W → Prop) (obs : W → O) (w : W) :
    Update P obs none w ↔ P w := by
  exact ⟨fun h => h.1,fun h => ⟨h,trivial⟩⟩

theorem update_some (P : W → Prop) (obs : W → O) (o : O) (w : W) :
    Update P obs (some o) w ↔ Refine P obs o w := Iff.rfl

theorem missing_no_new_fact (P : W → Prop) (q : W → Bool)
    (obs : W → O) (b : Bool) :
    Known (Update P obs none) q b ↔ Known P q b := by
  constructor
  · intro ⟨⟨w,hw⟩,h⟩
    exact ⟨⟨w,hw.1⟩,fun w hp => h w ⟨hp,trivial⟩⟩
  · intro ⟨⟨w,hw⟩,h⟩
    exact ⟨⟨w,hw,trivial⟩,fun w hp => h w hp.1⟩

theorem wrong_report_not_truth :
    Known (Refine All Read false) Ask false ∧ Ask true = true ∧
    ¬ Refine All Read false true :=
  ⟨read_false_learns,rfl,fun h => Bool.noConfusion h.2⟩

def TwoWindows (observer w : Bool) : Option Bool := Observe observer w
theorem observers_differ_same_world : TwoWindows true true ≠ TwoWindows false true := by decide

inductive Path (R : W → W → Prop) : W → W → Prop where
  | nil (w : W) : Path R w w
  | step {a b c : W} : R a b → Path R b c → Path R a c

def Inv (R : W → W → Prop) (K : W → Prop) : Prop := ∀ a b, R a b → (K a ↔ K b)
theorem path_invariant (R : W → W → Prop) (K : W → Prop) (h : Inv R K)
    {a b : W} (p : Path R a b) : K a ↔ K b := by
  induction p with
  | nil => rfl
  | step e _ ih => exact (h _ _ e).trans ih

theorem invariant_no_new (R : W → W → Prop) (K : W → Prop) (h : Inv R K)
    {a b : W} (p : Path R a b) (ha : ¬ K a) : ¬ K b :=
  fun hb => ha ((path_invariant R K h p).mpr hb)

theorem bridge_no_new (ess : Prop) (R : W → W → Prop) (K : W → Prop)
    (bridge : ess → Inv R K) (he : ess) {a b : W}
    (p : Path R a b) (hn : ¬ K a) : ¬ K b :=
  invariant_no_new R K (bridge he) p hn

def KnownAt (evidence : Bool) : Prop := evidence = true
theorem world_constant_not_knowledge_invariant :
    Inv (fun (_ _ : Bool) => True) (fun _ => True) ∧
    ¬ Inv (fun (_ _ : Bool) => True) KnownAt := by
  refine ⟨fun _ _ _ => Iff.rfl,?_⟩
  intro h
  have k := (h false true trivial).mpr (by rfl)
  exact Bool.noConfusion k

theorem new_label_not_new_knowledge :
    (false : Bool) ≠ true ∧ (True ↔ True) := ⟨by decide,Iff.rfl⟩

theorem invariant_not_required_for_single_failure :
    (¬ Inv (fun (_ _ : Bool) => True) KnownAt) ∧ ¬ KnownAt false :=
  ⟨world_constant_not_knowledge_invariant.2,fun h => Bool.noConfusion h⟩


def NoGain (R : W → W → Prop) (K : W → Prop) : Prop :=
  ∀ a b, R a b → ¬ K a → ¬ K b

theorem no_gain_paths (R : W → W → Prop) (K : W → Prop)
    (h : NoGain R K) {a b : W} (p : Path R a b) (ha : ¬ K a) : ¬ K b := by
  induction p with
  | nil => exact ha
  | step e _ ih => exact ih (h _ _ e ha)

theorem no_gain_iff_paths (R : W → W → Prop) (K : W → Prop) :
    NoGain R K ↔ ∀ a b, Path R a b → ¬ K a → ¬ K b := by
  constructor
  · intro h a b p ha
    exact no_gain_paths R K h p ha
  · intro h a b e ha
    exact h a b (.step e (.nil _)) ha

theorem invariant_implies_no_gain (R : W → W → Prop) (K : W → Prop) (h : Inv R K) :
    NoGain R K := fun a b e ha hb => ha ((h a b e).mpr hb)

def Drop (_a b : Bool) : Prop := b = false

theorem loss_without_gain_not_invariant : NoGain Drop KnownAt ∧ ¬ Inv Drop KnownAt := by
  refine ⟨?_,?_⟩
  · intro a b e _ hb
    exact Bool.noConfusion (e.symm.trans hb)
  · intro h
    exact Bool.noConfusion ((h true false rfl).mp rfl)

theorem expansion_can_lose_knowledge :
    Known (Refine All Read true) Ask true ∧
    (∀ w, Refine All Read true w → All w) ∧ ¬ Known All Ask true :=
  ⟨read_true_learns,fun _ h => h.1,ambiguity_excludes_known _ _ _ blind_ambiguous⟩

theorem changing_question_loses_old_answer :
    Known (Refine All Read true) Ask true ∧
    Known (Refine All Read true) (fun w => !Ask w) false := by
  refine ⟨read_true_learns,⟨⟨true,trivial,rfl⟩,?_⟩⟩
  intro w hw
  have he : w = true := hw.2
  subst w
  rfl

def history (sensor : Nat → W → Bool) (policy : List Bool → Nat) (w : W) : Nat → List Bool
  | 0 => []
  | n+1 =>
    let prior := history sensor policy w n
    prior ++ [sensor (policy prior) w]

theorem adaptive_history_equal (sensor : Nat → W → Bool) (policy : List Bool → Nat)
    (x y : W) (h : ∀ i, sensor i x = sensor i y) (n : Nat) :
    history sensor policy x n = history sensor policy y n := by
  induction n with
  | zero => rfl
  | succ n ih =>
    simp only [history]
    rw [ih,h]

theorem adaptive_no_decoder (sensor : Nat → W → Bool) (policy : List Bool → Nat)
    (q : W → Bool) (x y : W) (h : ∀ i, sensor i x = sensor i y)
    (diff : q x ≠ q y) (n : Nat) : ¬ ∃ f : List Bool → Bool,
      ∀ w, f (history sensor policy w n) = q w :=
  indistinguishable_no_decoder (fun w => history sensor policy w n) q x y
    (adaptive_history_equal sensor policy x y h n) diff

def PairAll (_ : Bool × Bool) : Prop := True
theorem pair_separation_not_complete :
    Prod.fst (false,false) ≠ Prod.fst (true,true) ∧
    Prod.snd (false,false) ≠ Prod.snd (true,true) ∧
    ¬ Known (Refine PairAll Prod.fst true) Prod.snd true := by
  refine ⟨by decide,by decide,?_⟩
  intro h
  exact Bool.noConfusion (h.2 (true,false) ⟨trivial,rfl⟩)

theorem a_second_sensor_resolves :
    Known (Refine (Refine PairAll Prod.fst true) Prod.snd true) Prod.snd true :=
  ⟨⟨(true,true),⟨trivial,rfl⟩,rfl⟩,fun _w h => h.2⟩

theorem query_diff_means_not_same_observation_and_answer
    (q : W → Bool) (obs : W → O) (x y : W)
    (h : obs x = obs y) (dif : q x ≠ q y) :
    ¬ ∃ f : O → Bool, f (obs x) = q x ∧ f (obs y) = q y := by
  intro ⟨f,hx,hy⟩
  exact dif (hx.symm.trans ((congrArg f h).trans hy))

theorem unknown_actual_positive_and_negative_possible :
    (∃ w, All w ∧ Ask w = true) ∧ (∃ w, All w ∧ Ask w = false) ∧
    ¬ Known All Ask false := ⟨blind_ambiguous.1,blind_ambiguous.2,
      ambiguity_excludes_known _ _ _ blind_ambiguous⟩


theorem known_exists_iff_not_ambiguous (P : W → Prop) (q : W → Bool)
    (hn : ∃ w, P w) : (∃ b, Known P q b) ↔ ¬ Ambiguous P q := by
  constructor
  · intro ⟨b,h⟩ ha
    exact ambiguity_excludes_known P q b ha h
  · intro h
    rcases nonempty_cases P q hn with ht | hf | ha
    · exact ⟨true,ht⟩
    · exact ⟨false,hf⟩
    · exact False.elim (h ha)

theorem empty_conflict_not_world_absence (P : W → Prop) (obs : W → O)
    (a b : O) (ne : a ≠ b) (w : W) (hw : P w) :
    (∃ w, P w) ∧ Inconsistent (Refine (Refine P obs a) obs b) := by
  refine ⟨⟨w,hw⟩,?_⟩
  intro x hx
  exact ne (hx.1.2.symm.trans hx.2)

theorem separating_sensor_removes_rival (P : W → Prop) (obs : W → O)
    (w rival : W) (hw : P w) (hr : P rival) (ne : obs rival ≠ obs w) :
    Refine P obs (obs w) w ∧ P rival ∧ ¬ Refine P obs (obs w) rival :=
  ⟨⟨hw,rfl⟩,hr,fun h => ne h.2⟩

theorem query_agreement_under_same_semantics (P : W → Prop) (q r : W → Bool)
    (eq : ∀ w, P w → q w = r w) (b : Bool) :
    Known P q b ↔ Known P r b := by
  constructor
  · intro h
    exact ⟨h.1,fun w hw => (eq w hw).symm.trans (h.2 w hw)⟩
  · intro h
    exact ⟨h.1,fun w hw => (eq w hw).trans (h.2 w hw)⟩

theorem knowledge_from_complete_history (P : W → Prop) (q : W → Bool)
    (sensor : Nat → W → Bool) (policy : List Bool → Nat) (w : W) (hw : P w) (n : Nat)
    (sep : ∀ x, P x → history sensor policy x n = history sensor policy w n → q x = q w) :
    Known (Refine P (fun x => history sensor policy x n) (history sensor policy w n)) q (q w) :=
  observation_separation_gives_knowledge P q _ w hw sep

theorem no_new_knowledge_for_all_schedules (P : W → Prop) (q : W → Bool)
    (sensor : Nat → W → Bool) (x y : W) (hx : P x) (hy : P y)
    (h : ∀ i, sensor i x = sensor i y) (diff : q x ≠ q y) :
    ∀ (policy : List Bool → Nat) (n : Nat) (b : Bool),
      ¬ Known (Refine P (fun w => history sensor policy w n) (history sensor policy x n)) q b :=
  fun policy n b => indistinguishable_blocks_known P q _ x y hx hy
    (adaptive_history_equal sensor policy x y h n) diff b


#eval Lean.versionString
#print axioms known_factive
#print axioms known_unique
#print axioms empty_not_known
#print axioms empty_vacuous_agreement
#print axioms refinement_retains
#print axioms actual_refinement
#print axioms correct_observation_preserves
#print axioms refinement_order
#print axioms ambiguity_excludes_known
#print axioms nonempty_cases
#print axioms unknown_not_false
#print axioms constant_observation_no_gain
#print axioms observation_separation_gives_knowledge
#print axioms indistinguishable_no_decoder
#print axioms same_obs_refinement
#print axioms indistinguishable_blocks_known
#print axioms blind_ambiguous
#print axioms blind_reobserve_no_gain
#print axioms read_true_learns
#print axioms read_false_learns
#print axioms contradictory_observations_empty
#print axioms contradictory_observations_not_known
#print axioms actual_world_stays_same_new_knowledge
#print axioms missing_not_false
#print axioms missing_truths_equal
#print axioms visible_reflects
#print axioms update_none
#print axioms update_some
#print axioms missing_no_new_fact
#print axioms wrong_report_not_truth
#print axioms observers_differ_same_world
#print axioms path_invariant
#print axioms invariant_no_new
#print axioms bridge_no_new
#print axioms world_constant_not_knowledge_invariant
#print axioms new_label_not_new_knowledge
#print axioms invariant_not_required_for_single_failure
#print axioms no_gain_paths
#print axioms no_gain_iff_paths
#print axioms invariant_implies_no_gain
#print axioms loss_without_gain_not_invariant
#print axioms expansion_can_lose_knowledge
#print axioms changing_question_loses_old_answer
#print axioms adaptive_history_equal
#print axioms adaptive_no_decoder
#print axioms pair_separation_not_complete
#print axioms a_second_sensor_resolves
#print axioms query_diff_means_not_same_observation_and_answer
#print axioms unknown_actual_positive_and_negative_possible
#print axioms known_exists_iff_not_ambiguous
#print axioms empty_conflict_not_world_absence
#print axioms separating_sensor_removes_rival
#print axioms query_agreement_under_same_semantics
#print axioms knowledge_from_complete_history
#print axioms no_new_knowledge_for_all_schedules
end Madhyamaka.Ch24V26
