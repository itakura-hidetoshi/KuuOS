import Lean
namespace Madhyamaka.Ch24V18

-- A comparison relation is supplied independently from the output.
def Invariant (R : X → X → Prop) (f : X → Y) : Prop :=
  ∀ x y, R x y → f x = f y
def Dependence (R : X → X → Prop) (f : X → Y) : Prop :=
  ∃ x y, R x y ∧ f x ≠ f y

theorem witness_refutes_invariant (R : X → X → Prop) (f : X → Y) :
    Dependence R f → ¬ Invariant R f := by
  rintro ⟨x,y,h,d⟩ i
  exact d (i x y h)

theorem not_invariant_has_witness (R : X → X → Prop) (f : X → Y) :
    ¬ Invariant R f → Dependence R f := by
  classical
  intro h
  apply Classical.byContradiction
  intro no
  apply h
  intro x y edge
  apply Classical.byContradiction
  intro ne
  exact no ⟨x,y,edge,ne⟩

theorem restrict_invariance (R S : X → X → Prop) (f : X → Y)
    (h : ∀ x y, S x y → R x y) :
    Invariant R f → Invariant S f := by
  intro i x y e
  exact i x y (h x y e)

theorem dependence_extends (R S : X → X → Prop) (f : X → Y)
    (h : ∀ x y, S x y → R x y) :
    Dependence S f → Dependence R f := by
  rintro ⟨x,y,e,d⟩
  exact ⟨x,y,h x y e,d⟩

theorem stable_single_context (f : X → Y) (p : X) :
    Invariant (fun x y => x = p ∧ y = p) f := by
  rintro x y ⟨hx,hy⟩
  rw [hx,hy]

theorem both_witnesses_exclude_extremes (f : X → Bool)
    (yes : ∃ x, f x = true) (no : ∃ y, f y = false) :
    (¬ ∀ x, f x = true) ∧ (¬ ∀ x, f x = false) := by
  obtain ⟨x,hx⟩ := yes
  obtain ⟨y,hy⟩ := no
  exact ⟨fun h => Bool.noConfusion (hy.symm.trans (h y)),
    fun h => Bool.noConfusion (hx.symm.trans (h x))⟩

structure Parts where
  wheel : Bool
  frame : Bool
  joined : Bool
  deriving DecidableEq
def assembled (p : Parts) : Bool := p.wheel && p.frame && p.joined
-- One admissible change: the other two physical inputs are held fixed.
def wheelChange (p q : Parts) : Prop :=
  p.frame = q.frame ∧ p.joined = q.joined ∧ p.wheel ≠ q.wheel
def frameChange (p q : Parts) : Prop :=
  p.wheel = q.wheel ∧ p.joined = q.joined ∧ p.frame ≠ q.frame
def joinChange (p q : Parts) : Prop :=
  p.wheel = q.wheel ∧ p.frame = q.frame ∧ p.joined ≠ q.joined

theorem assembled_iff (p : Parts) :
    assembled p = true ↔ p.wheel = true ∧ p.frame = true ∧ p.joined = true := by
  cases p with | mk w f j => cases w <;> cases f <;> cases j <;> simp [assembled]

theorem missing_wheel_blocks (p : Parts) (h : p.wheel = false) :
    assembled p = false := by simp [assembled,h]
theorem missing_frame_blocks (p : Parts) (h : p.frame = false) :
    assembled p = false := by simp [assembled,h]
theorem missing_join_blocks (p : Parts) (h : p.joined = false) :
    assembled p = false := by simp [assembled,h]

def complete : Parts := ⟨true,true,true⟩
def noWheel : Parts := ⟨false,true,true⟩
def noFrame : Parts := ⟨true,false,true⟩
def loose : Parts := ⟨true,true,false⟩

theorem assembled_example : assembled complete = true := by decide
theorem unassembled_with_parts : loose.wheel = true ∧ loose.frame = true ∧
    assembled loose = false := by decide
theorem wheel_dependence : Dependence wheelChange assembled :=
  ⟨complete,noWheel,⟨rfl,rfl,by decide⟩,by decide⟩
theorem frame_dependence : Dependence frameChange assembled :=
  ⟨complete,noFrame,⟨rfl,rfl,by decide⟩,by decide⟩
theorem join_dependence : Dependence joinChange assembled :=
  ⟨complete,loose,⟨rfl,rfl,by decide⟩,by decide⟩
theorem conditional_neither_extreme :
    (¬ ∀ p, assembled p = true) ∧ (¬ ∀ p, assembled p = false) :=
  both_witnesses_exclude_extremes assembled ⟨complete,by decide⟩ ⟨loose,by decide⟩
theorem parts_present_not_sufficient :
    ¬ (∀ p : Parts, p.wheel = true → p.frame = true → assembled p = true) := by
  intro h
  exact Bool.noConfusion (h loose rfl rfl)
theorem wheel_masked (p q : Parts) (h : p.joined = false) (k : q.joined = false) :
    assembled p = assembled q :=
  (missing_join_blocks p h).trans (missing_join_blocks q k).symm

inductive Label where | cart | carriage deriving DecidableEq
inductive Origin where | first | second deriving DecidableEq
structure Rule where
  evidence : Bool
  accepted : Bool
  word : Label
  deriving DecidableEq
def active (r : Rule) : Bool := r.evidence && r.accepted
structure World where
  parts : Parts
  rule : Rule
  origin : Origin
  visible : Bool
  deriving DecidableEq

def grounded (w : World) : Option Label :=
  if assembled w.parts && active w.rule then some w.rule.word else none
def rawWord (w : World) : Label := w.rule.word
def observed (w : World) : Option Bool :=
  if w.visible then some (assembled w.parts) else none

theorem active_iff (r : Rule) :
    active r = true ↔ r.evidence = true ∧ r.accepted = true := by
  cases r with | mk e a w => cases e <;> cases a <;> simp [active]
theorem grounded_iff (w : World) :
    (∃ n, grounded w = some n) ↔ assembled w.parts = true ∧ active w.rule = true := by
  by_cases h : assembled w.parts = true <;> by_cases k : active w.rule = true <;>
    simp_all [grounded]
theorem grounded_requires_parts (w : World) (n : Label) (h : grounded w = some n) :
    assembled w.parts = true := ((grounded_iff w).mp ⟨n,h⟩).1
theorem grounded_requires_rule (w : World) (n : Label) (h : grounded w = some n) :
    active w.rule = true := ((grounded_iff w).mp ⟨n,h⟩).2
theorem grounded_requires_rule_evidence (w : World) (n : Label) (h : grounded w = some n) :
    w.rule.evidence = true := ((active_iff w.rule).mp (grounded_requires_rule w n h)).1
theorem grounded_requires_rule_acceptance (w : World) (n : Label) (h : grounded w = some n) :
    w.rule.accepted = true := ((active_iff w.rule).mp (grounded_requires_rule w n h)).2

theorem no_assembly_no_grounding (w : World) (h : assembled w.parts = false) :
    grounded w = none := by simp [grounded,h]
theorem inactive_no_grounding (w : World) (h : active w.rule = false) :
    grounded w = none := by simp [grounded,h]
theorem missing_rule_evidence (r : Rule) (h : r.evidence = false) :
    active r = false := by simp [active,h]
theorem missing_rule_acceptance (r : Rule) (h : r.accepted = false) :
    active r = false := by simp [active,h]
theorem grounds_name (w : World) (h : assembled w.parts = true) (k : active w.rule = true) :
    grounded w = some (rawWord w) := by simp [grounded,h,k,rawWord]

def named : World := ⟨complete,⟨true,true,.cart⟩,.first,true⟩
def renamed : World := {named with rule := {named.rule with word := .carriage}}
def otherOrigin : World := {named with origin := .second}
def withdrawn : World := {named with rule := {named.rule with evidence := false}}
def rejected : World := {named with rule := {named.rule with accepted := false}}
def unbuilt : World := {named with parts := loose}
def unseen : World := {named with visible := false}
def unseenUnbuilt : World := {unbuilt with visible := false}

theorem name_exists : grounded named = some .cart := by decide
theorem conditional_name_change :
    grounded named = some .cart ∧ grounded renamed = some .carriage ∧
    assembled named.parts = assembled renamed.parts ∧ named.origin = renamed.origin := by decide
theorem same_name_other_origin :
    grounded named = grounded otherOrigin ∧ named.origin ≠ otherOrigin.origin := by decide
theorem name_does_not_identify_world : named ≠ otherOrigin := by decide
theorem no_origin_decoder :
    ¬ ∃ d : Label → Origin, ∀ w n, grounded w = some n → d n = w.origin := by
  rintro ⟨d,h⟩
  have a := h named .cart (by decide)
  have b := h otherOrigin .cart (by decide)
  have e : Origin.first = Origin.second := a.symm.trans b
  exact Origin.noConfusion e
theorem raw_word_not_existence :
    rawWord named = rawWord unbuilt ∧ assembled named.parts ≠ assembled unbuilt.parts := by decide
theorem supported_rule_not_existence :
    active unbuilt.rule = true ∧ assembled unbuilt.parts = false ∧ grounded unbuilt = none := by decide
theorem withdrawn_name_not_object :
    grounded named ≠ grounded withdrawn ∧ assembled withdrawn.parts = true ∧
    rawWord named = rawWord withdrawn := by decide
theorem acceptance_change_not_object :
    grounded named ≠ grounded rejected ∧ assembled rejected.parts = true ∧
    rawWord named = rawWord rejected := by decide
theorem same_word_rule_support_changes :
    rawWord named = rawWord withdrawn ∧ active named.rule ≠ active withdrawn.rule := by decide
theorem same_assembly_rule_support_changes :
    assembled named.parts = assembled withdrawn.parts ∧ active named.rule ≠ active withdrawn.rule := by decide
theorem same_rule_assembly_changes :
    named.rule = unbuilt.rule ∧ assembled named.parts ≠ assembled unbuilt.parts := by decide

theorem hidden_observation (w : World) (h : w.visible = false) :
    observed w = none := by simp [observed,h]
theorem revealed_observation (w : World) (h : w.visible = true) :
    observed w = some (assembled w.parts) := by simp [observed,h]
theorem missing_not_nonexistence :
    observed unseen = none ∧ assembled unseen.parts = true := by decide
theorem missing_same_different_world :
    observed unseen = observed unseenUnbuilt ∧
    assembled unseen.parts ≠ assembled unseenUnbuilt.parts := by decide
theorem false_observation_not_missing :
    observed unbuilt = some false ∧ observed unseenUnbuilt = none := by decide
theorem unobserved_but_named :
    observed unseen = none ∧ grounded unseen = some .cart := by decide
theorem observed_but_unnamed :
    observed withdrawn = some true ∧ grounded withdrawn = none := by decide

def qualified (w : World) : Option (Origin × Label) :=
  (grounded w).map (fun n => (w.origin,n))
theorem qualified_sound (w : World) (o : Origin) (n : Label)
    (h : qualified w = some (o,n)) : w.origin = o := by
  unfold qualified at h
  cases k : grounded w <;> simp_all
theorem qualified_distinguishes_origins :
    qualified named ≠ qualified otherOrigin := by decide
theorem same_origin_different_names :
    named.origin = renamed.origin ∧ rawWord named ≠ rawWord renamed := by decide

-- The general decoder obstruction does not identify all naming schemes as lossy.
theorem collision_blocks_left_inverse (label : A → L) (x y : A)
    (ne : x ≠ y) (same : label x = label y) :
    ¬ ∃ decode : L → A, ∀ z, decode (label z) = z := by
  rintro ⟨decode,h⟩
  exact ne ((h x).symm.trans ((congrArg decode same).trans (h y)))
theorem injective_given_left_inverse (label : A → L) (decode : L → A)
    (h : ∀ x, decode (label x) = x) (x y : A) (e : label x = label y) :
    x = y := (h x).symm.trans ((congrArg decode e).trans (h y))

-- A semantic criterion is supplied independently of administrative acceptance.
def ValidRule (spec : Label → Prop) (r : Rule) : Prop := spec r.word
theorem active_not_independent_validity :
    active named.rule = true ∧ ¬ ValidRule (fun _ => False) named.rule := by
  exact ⟨by decide,fun h => h⟩
theorem inactive_not_refutation :
    active withdrawn.rule = false ∧ ValidRule (fun _ => True) withdrawn.rule :=
  ⟨by decide,True.intro⟩
theorem self_acceptance_not_external_support :
    withdrawn.rule.accepted = true ∧ withdrawn.rule.evidence = false ∧
    active withdrawn.rule = false := by decide
theorem same_rule_value_different_semantic_criterion :
    ValidRule (fun _ => True) named.rule ∧ ¬ ValidRule (fun _ => False) named.rule :=
  ⟨True.intro,fun h => h⟩
theorem qualified_not_full_world_reconstruction :
    qualified named = qualified unseen ∧ named ≠ unseen := by decide
theorem qualified_no_world_decoder :
    ¬ ∃ d : Option (Origin × Label) → World, ∀ w, d (qualified w) = w :=
  collision_blocks_left_inverse qualified named unseen
    qualified_not_full_world_reconstruction.2 qualified_not_full_world_reconstruction.1
theorem labels_can_be_injective : ∃ l : Origin → Label, ∀ x y, l x = l y → x = y := by
  refine ⟨fun x => match x with | .first => .cart | .second => .carriage, ?_⟩
  intro x y h
  cases x <;> cases y <;> simp_all

#eval Lean.versionString
#print axioms witness_refutes_invariant
#print axioms not_invariant_has_witness
#print axioms restrict_invariance
#print axioms dependence_extends
#print axioms stable_single_context
#print axioms both_witnesses_exclude_extremes
#print axioms assembled_iff
#print axioms missing_wheel_blocks
#print axioms missing_frame_blocks
#print axioms missing_join_blocks
#print axioms assembled_example
#print axioms unassembled_with_parts
#print axioms wheel_dependence
#print axioms frame_dependence
#print axioms join_dependence
#print axioms conditional_neither_extreme
#print axioms parts_present_not_sufficient
#print axioms wheel_masked
#print axioms active_iff
#print axioms grounded_iff
#print axioms grounded_requires_parts
#print axioms grounded_requires_rule
#print axioms grounded_requires_rule_evidence
#print axioms grounded_requires_rule_acceptance
#print axioms no_assembly_no_grounding
#print axioms inactive_no_grounding
#print axioms missing_rule_evidence
#print axioms missing_rule_acceptance
#print axioms grounds_name
#print axioms name_exists
#print axioms conditional_name_change
#print axioms same_name_other_origin
#print axioms name_does_not_identify_world
#print axioms no_origin_decoder
#print axioms raw_word_not_existence
#print axioms supported_rule_not_existence
#print axioms withdrawn_name_not_object
#print axioms acceptance_change_not_object
#print axioms same_word_rule_support_changes
#print axioms same_assembly_rule_support_changes
#print axioms same_rule_assembly_changes
#print axioms hidden_observation
#print axioms revealed_observation
#print axioms missing_not_nonexistence
#print axioms missing_same_different_world
#print axioms false_observation_not_missing
#print axioms unobserved_but_named
#print axioms observed_but_unnamed
#print axioms qualified_sound
#print axioms qualified_distinguishes_origins
#print axioms same_origin_different_names
#print axioms collision_blocks_left_inverse
#print axioms injective_given_left_inverse
#print axioms active_not_independent_validity
#print axioms inactive_not_refutation
#print axioms self_acceptance_not_external_support
#print axioms same_rule_value_different_semantic_criterion
#print axioms qualified_not_full_world_reconstruction
#print axioms qualified_no_world_decoder
#print axioms labels_can_be_injective
end Madhyamaka.Ch24V18
