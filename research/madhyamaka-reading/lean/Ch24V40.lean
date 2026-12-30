import Lean
#eval Lean.versionString
namespace Madhyamaka.Ch24V40

def Supported {W : Type} (C P : W → Prop) := ∀ w, C w → P w
def Possible {W : Type} (C P : W → Prop) := ∃ w, C w ∧ P w
def Joint {W : Type} (D O N M : W → Prop) (w : W) :=
  D w ∧ O w ∧ N w ∧ M w

theorem support_sound {W : Type} {C P : W → Prop} {w : W}
    (h : Supported C P) (hw : C w) : P w := h w hw
theorem support_weaken {W : Type} {C C' P : W → Prop}
    (h : Supported C P) (sub : ∀ w, C' w → C w) : Supported C' P :=
  fun w hw => h w (sub w hw)
theorem support_transport {W : Type} {C P Q : W → Prop}
    (h : Supported C P) (bridge : ∀ w, C w → P w → Q w) : Supported C Q :=
  fun w hw => bridge w hw (h w hw)
theorem support_joint {W : Type} {C D O N M : W → Prop}
    (a : Supported C D) (b : Supported C O) (c : Supported C N) (d : Supported C M) :
    Supported C (Joint D O N M) :=
  fun w h => ⟨a w h,b w h,c w h,d w h⟩
theorem joint_components {W : Type} {C D O N M : W → Prop}
    (h : Supported C (Joint D O N M)) :
    Supported C D ∧ Supported C O ∧ Supported C N ∧ Supported C M :=
  ⟨fun w hw => (h w hw).1,fun w hw => (h w hw).2.1,
    fun w hw => (h w hw).2.2.1,fun w hw => (h w hw).2.2.2⟩
theorem joint_sound {W : Type} {C D O N M : W → Prop} {w : W}
    (h : Supported C (Joint D O N M)) (hw : C w) : Joint D O N M w := h w hw
theorem empty_support {W : Type} (P : W → Prop) : Supported (fun _ => False) P :=
  fun _ h => False.elim h
theorem nonempty_no_contradiction {W : Type} {C P : W → Prop}
    (hne : ∃ w, C w) (hp : Supported C P) (hn : Supported C (fun w => ¬ P w)) : False := by
  obtain ⟨w,hw⟩ := hne
  exact hn w hw (hp w hw)
theorem supported_possible {W : Type} {C P : W → Prop}
    (hne : ∃ w, C w) (h : Supported C P) : Possible C P := by
  obtain ⟨w,hw⟩ := hne
  exact ⟨w,hw,h w hw⟩
theorem separate_possible_not_joint :
    Possible (fun _ : Bool => True) (fun w => w = false) ∧
    Possible (fun _ : Bool => True) (fun w => w = true) ∧
    ¬ Possible (fun _ : Bool => True) (fun w => w = false ∧ w = true) := by
  refine ⟨⟨false,trivial,rfl⟩,⟨true,trivial,rfl⟩,?_⟩
  rintro ⟨w,_,h,k⟩
  cases h.symm.trans k

def Refine {W Y : Type} (C : W → Prop) (obs : W → Y) (v : Y) (w : W) :=
  C w ∧ obs w = v
theorem refine_subset {W Y : Type} {C : W → Prop} {obs : W → Y} {v : Y} {w : W}
    (h : Refine C obs v w) : C w := h.1
theorem true_retained {W Y : Type} {C : W → Prop} {obs : W → Y} {w : W}
    (h : C w) : Refine C obs (obs w) w := ⟨h,rfl⟩
theorem refine_preserves {W Y : Type} {C P : W → Prop} {obs : W → Y} {v : Y}
    (h : Supported C P) : Supported (Refine C obs v) P :=
  fun w hw => h w hw.1
theorem refine_separates {W Y : Type} {C P : W → Prop} {obs : W → Y} {w : W}
    (p : P w) (sep : ∀ z, C z → obs z = obs w → (P z ↔ P w)) :
    Supported (Refine C obs (obs w)) P :=
  fun z hz => (sep z hz.1 hz.2).2 p
theorem true_refinement_nonempty {W Y : Type} {C : W → Prop} {obs : W → Y} {w : W}
    (h : C w) : ∃ z, Refine C obs (obs w) z := ⟨w,true_retained h⟩
theorem bridge_four {W : Type} {C E D O N M : W → Prop}
    (he : Supported C E)
    (bd : ∀ w, C w → E w → D w) (bo : ∀ w, C w → E w → O w)
    (bn : ∀ w, C w → E w → N w) (bm : ∀ w, C w → E w → M w) :
    Supported C (Joint D O N M) :=
  support_joint (support_transport he bd) (support_transport he bo)
    (support_transport he bn) (support_transport he bm)

structure Model where
  graph : Bool
  harm : Bool
  contrastHarm : Bool
  comparable : Bool
  postHarm : Bool
  noRelapse : Bool
  available : Bool
  authorized : Bool
  performed : Bool

def D (m : Model) := m.harm = true
def O (m : Model) := m.harm = true ∧ m.contrastHarm = false ∧ m.comparable = true
def N (m : Model) := m.postHarm = false ∧ m.noRelapse = true
def M (m : Model) := m.available = true ∧ m.authorized = true ∧ m.postHarm = false
def SameGraph (x y : Model) := x.graph = y.graph

def good : Model := ⟨true,true,false,true,false,true,true,true,false⟩
def noHarm : Model := {good with harm := false}
def noContrast : Model := {good with contrastHarm := true}
def noControl : Model := {good with comparable := false}
def relapse : Model := {good with noRelapse := false}
def denied : Model := {good with authorized := false}
def blocked : Model := {good with available := false}
def badPost : Model := {good with postHarm := true}

theorem good_joint : Joint D O N M good := ⟨rfl,⟨rfl,rfl,rfl⟩,⟨rfl,rfl⟩,⟨rfl,rfl,rfl⟩⟩
theorem good_not_executed : good.performed = false := rfl
theorem origin_harm {m : Model} (h : O m) : D m := h.1
theorem graph_same_harm_diff : SameGraph good noHarm ∧ D good ∧ ¬ D noHarm := by
  exact ⟨rfl,rfl,by unfold D; decide⟩
theorem graph_same_origin_diff : SameGraph good noContrast ∧ O good ∧ ¬ O noContrast := by
  exact ⟨rfl,⟨rfl,rfl,rfl⟩,by unfold O; decide⟩
theorem graph_same_cessation_diff : SameGraph good relapse ∧ N good ∧ ¬ N relapse := by
  exact ⟨rfl,⟨rfl,rfl⟩,by unfold N; decide⟩
theorem graph_same_path_diff : SameGraph good denied ∧ M good ∧ ¬ M denied := by
  exact ⟨rfl,⟨rfl,rfl,rfl⟩,by unfold M; decide⟩

theorem no_graph_classifier {P : Model → Prop} {x y : Model}
    (h : SameGraph x y) (p : P x) (n : ¬ P y) :
    ¬ ∃ f : Bool → Bool, ∀ m, f m.graph = true ↔ P m := by
  rintro ⟨f,hf⟩
  exact n ((hf y).1 ((congrArg f h).symm.trans ((hf x).2 p)))
theorem graph_no_harm_classifier : ¬ ∃ f : Bool → Bool, ∀ m, f m.graph = true ↔ D m :=
  no_graph_classifier graph_same_harm_diff.1 graph_same_harm_diff.2.1 graph_same_harm_diff.2.2
theorem graph_no_origin_classifier : ¬ ∃ f : Bool → Bool, ∀ m, f m.graph = true ↔ O m :=
  no_graph_classifier graph_same_origin_diff.1 graph_same_origin_diff.2.1 graph_same_origin_diff.2.2
theorem graph_no_cessation_classifier : ¬ ∃ f : Bool → Bool, ∀ m, f m.graph = true ↔ N m :=
  no_graph_classifier graph_same_cessation_diff.1 graph_same_cessation_diff.2.1 graph_same_cessation_diff.2.2
theorem graph_no_path_classifier : ¬ ∃ f : Bool → Bool, ∀ m, f m.graph = true ↔ M m :=
  no_graph_classifier graph_same_path_diff.1 graph_same_path_diff.2.1 graph_same_path_diff.2.2
theorem graph_no_joint_classifier :
    ¬ ∃ f : Bool → Bool, ∀ m, f m.graph = true ↔ Joint D O N M m :=
  no_graph_classifier (show SameGraph good denied from rfl) good_joint
    (fun h => graph_same_path_diff.2.2 h.2.2.2)

theorem same_contrast_no_causal_bridge :
    noControl.harm = good.harm ∧ noControl.contrastHarm = good.contrastHarm ∧
      ¬ O noControl := by exact ⟨rfl,rfl,by unfold O; decide⟩
theorem no_harm_post_not_stable : relapse.postHarm = false ∧ ¬ N relapse := by
  exact ⟨rfl,by unfold N; decide⟩
theorem cessation_not_path : N denied ∧ ¬ M denied := by
  exact ⟨⟨rfl,rfl⟩,by unfold M; decide⟩
theorem path_not_stable : M relapse ∧ ¬ N relapse := by
  exact ⟨⟨rfl,rfl,rfl⟩,by unfold N; decide⟩
theorem authorized_not_available : blocked.authorized = true ∧ ¬ M blocked := by
  exact ⟨rfl,by unfold M; decide⟩
theorem available_not_authorized : denied.available = true ∧ ¬ M denied := by
  exact ⟨rfl,by unfold M; decide⟩
theorem path_not_actual : M good ∧ good.performed = false := ⟨⟨rfl,rfl,rfl⟩,rfl⟩

def Candidate (w : Model) := SameGraph good w
theorem candidate_true : Candidate good := rfl
theorem candidate_not_support_joint : ¬ Supported Candidate (Joint D O N M) := by
  intro h
  exact graph_same_path_diff.2.2 ((h denied rfl).2.2.2)
theorem candidate_joint_possible : Possible Candidate (Joint D O N M) :=
  ⟨good,rfl,good_joint⟩
def Obs (m : Model) :=
  (m.harm,m.contrastHarm,m.comparable,m.postHarm,m.noRelapse,m.available,m.authorized)
theorem obs_support_joint :
    Supported (Refine Candidate Obs (Obs good)) (Joint D O N M) := by
  intro w hw
  have a := congrArg Prod.fst hw.2
  have b := congrArg (fun p => p.2.1) hw.2
  have c := congrArg (fun p => p.2.2.1) hw.2
  have d := congrArg (fun p => p.2.2.2.1) hw.2
  have e := congrArg (fun p => p.2.2.2.2.1) hw.2
  have f := congrArg (fun p => p.2.2.2.2.2.1) hw.2
  have g := congrArg (fun p => p.2.2.2.2.2.2) hw.2
  exact ⟨a,⟨a,b,c⟩,⟨d,e⟩,⟨f,g,d⟩⟩
theorem obs_not_execution :
    ∃ x y, Obs x = Obs y ∧ x.performed ≠ y.performed := by
  exact ⟨good,{good with performed := true},rfl,by decide⟩
theorem actual_evidence_separate :
    ∃ w, Refine Candidate Obs (Obs good) w ∧ Joint D O N M w ∧ w.performed = false :=
  ⟨good,true_retained candidate_true,good_joint,rfl⟩
theorem wrong_observation_excludes {W Y : Type} {C : W → Prop} {obs : W → Y}
    {w : W} {v : Y} (h : obs w ≠ v) : ¬ Refine C obs v w :=
  fun k => h k.2
theorem support_not_truth_without_membership :
    ∃ C P : Bool → Prop, Supported C P ∧ ¬ P false ∧ ¬ C false :=
  ⟨fun w => w = true,fun w => w = true,fun w h => h,by decide,by decide⟩
theorem no_observation_not_negative :
    ∃ obs : Model → Option Bool, obs good = none ∧ D good :=
  ⟨fun _ => none,rfl,rfl⟩
theorem different_context_support_not_transport :
    ∃ C C' P : Bool → Prop, Supported C P ∧ ¬ Supported C' P := by
  refine ⟨fun w => w = true,fun w => w = false,fun w => w = true,
    fun w h => h,?_⟩
  intro h
  cases h false rfl
theorem independent_action_witness_not_common :
    (∀ w : Bool, ∃ a : Bool, a = w) ∧ ¬ (∃ a : Bool, ∀ w : Bool, a = w) := by
  refine ⟨fun w => ⟨w,rfl⟩,?_⟩
  rintro ⟨a,h⟩
  cases (h false).symm.trans (h true)
theorem common_action_actual_scope {W A : Type} {C : W → Prop} {Safe : W → A → Prop}
    {w : W} (hw : C w) (h : ∃ a, ∀ z, C z → Safe z a) : ∃ a, Safe w a := by
  obtain ⟨a,ha⟩ := h
  exact ⟨a,ha w hw⟩
def Certified {W : Type} (C P : W → Prop) := (∃ w, C w) ∧ Supported C P
theorem certified_joint {W : Type} {C D O N M : W → Prop}
    (hne : ∃ w, C w) (hd : Supported C D) (ho : Supported C O)
    (hn : Supported C N) (hm : Supported C M) : Certified C (Joint D O N M) :=
  ⟨hne,support_joint hd ho hn hm⟩
theorem observation_constancy_iff {W Y : Type} (C P : W → Prop) (obs : W → Y) :
    (∀ x y, C x → C y → obs x = obs y → (P x ↔ P y)) ↔
    (∀ x, C x → P x → Supported (Refine C obs (obs x)) P) := by
  constructor
  · intro h x hx hp
    exact refine_separates hp (fun z hz eq => h z x hz hx eq)
  · intro h x y hx hy eq
    exact ⟨fun px => h x hx px y ⟨hy,eq.symm⟩,
      fun py => h y hy py x ⟨hx,eq⟩⟩
theorem expanded_candidates_may_revoke :
    ∃ C C' P : Bool → Prop, (∀ w, C w → C' w) ∧ Supported C P ∧
      ¬ Supported C' P := by
  refine ⟨fun w => w = true,fun _ => True,fun w => w = true,
    fun _ _ => trivial,fun _ h => h,?_⟩
  intro h
  cases h false trivial

def Depends (f : Bool → Bool) := f false ≠ f true
def Reduces (f : Bool → Bool) := f true = true ∧ f false = false
theorem same_dependence_opposite_effect :
    Depends id ∧ Depends not ∧ Reduces id ∧ ¬ Reduces not := by
  unfold Depends Reduces
  decide
theorem dependence_no_effect_classifier :
    ¬ ∃ f : Bool, (f = true ↔ Reduces id) ∧ (f = true ↔ Reduces not) := by
  rintro ⟨f,hi,hn⟩
  exact same_dependence_opposite_effect.2.2.2 (hn.1 (hi.2 same_dependence_opposite_effect.2.2.1))
end Madhyamaka.Ch24V40
#print axioms Madhyamaka.Ch24V40.support_sound
#print axioms Madhyamaka.Ch24V40.support_weaken
#print axioms Madhyamaka.Ch24V40.support_transport
#print axioms Madhyamaka.Ch24V40.support_joint
#print axioms Madhyamaka.Ch24V40.joint_components
#print axioms Madhyamaka.Ch24V40.joint_sound
#print axioms Madhyamaka.Ch24V40.empty_support
#print axioms Madhyamaka.Ch24V40.nonempty_no_contradiction
#print axioms Madhyamaka.Ch24V40.supported_possible
#print axioms Madhyamaka.Ch24V40.separate_possible_not_joint
#print axioms Madhyamaka.Ch24V40.refine_subset
#print axioms Madhyamaka.Ch24V40.true_retained
#print axioms Madhyamaka.Ch24V40.refine_preserves
#print axioms Madhyamaka.Ch24V40.refine_separates
#print axioms Madhyamaka.Ch24V40.true_refinement_nonempty
#print axioms Madhyamaka.Ch24V40.bridge_four
#print axioms Madhyamaka.Ch24V40.good_joint
#print axioms Madhyamaka.Ch24V40.good_not_executed
#print axioms Madhyamaka.Ch24V40.origin_harm
#print axioms Madhyamaka.Ch24V40.graph_same_harm_diff
#print axioms Madhyamaka.Ch24V40.graph_same_origin_diff
#print axioms Madhyamaka.Ch24V40.graph_same_cessation_diff
#print axioms Madhyamaka.Ch24V40.graph_same_path_diff
#print axioms Madhyamaka.Ch24V40.no_graph_classifier
#print axioms Madhyamaka.Ch24V40.graph_no_harm_classifier
#print axioms Madhyamaka.Ch24V40.graph_no_origin_classifier
#print axioms Madhyamaka.Ch24V40.graph_no_cessation_classifier
#print axioms Madhyamaka.Ch24V40.graph_no_path_classifier
#print axioms Madhyamaka.Ch24V40.graph_no_joint_classifier
#print axioms Madhyamaka.Ch24V40.same_contrast_no_causal_bridge
#print axioms Madhyamaka.Ch24V40.no_harm_post_not_stable
#print axioms Madhyamaka.Ch24V40.cessation_not_path
#print axioms Madhyamaka.Ch24V40.path_not_stable
#print axioms Madhyamaka.Ch24V40.authorized_not_available
#print axioms Madhyamaka.Ch24V40.available_not_authorized
#print axioms Madhyamaka.Ch24V40.path_not_actual
#print axioms Madhyamaka.Ch24V40.candidate_true
#print axioms Madhyamaka.Ch24V40.candidate_not_support_joint
#print axioms Madhyamaka.Ch24V40.candidate_joint_possible
#print axioms Madhyamaka.Ch24V40.obs_support_joint
#print axioms Madhyamaka.Ch24V40.obs_not_execution
#print axioms Madhyamaka.Ch24V40.actual_evidence_separate
#print axioms Madhyamaka.Ch24V40.wrong_observation_excludes
#print axioms Madhyamaka.Ch24V40.support_not_truth_without_membership
#print axioms Madhyamaka.Ch24V40.no_observation_not_negative
#print axioms Madhyamaka.Ch24V40.different_context_support_not_transport
#print axioms Madhyamaka.Ch24V40.independent_action_witness_not_common
#print axioms Madhyamaka.Ch24V40.common_action_actual_scope
#print axioms Madhyamaka.Ch24V40.certified_joint
#print axioms Madhyamaka.Ch24V40.observation_constancy_iff
#print axioms Madhyamaka.Ch24V40.expanded_candidates_may_revoke
#print axioms Madhyamaka.Ch24V40.same_dependence_opposite_effect
#print axioms Madhyamaka.Ch24V40.dependence_no_effect_classifier
