import Lean
namespace Madhyamaka.Ch24V13

-- The claim and its attribution are separate maps. Refutation is relative
-- to an independently specified observation/criterion, not a name.
def Fails {W A : Type} (claim expected : W → A) (w : W) : Prop :=
  claim w ≠ expected w

theorem failure_transport {W A : Type} (actual attributed expected : W → A) (w : W)
    (agree : actual w = attributed w) :
    Fails actual expected w ↔ Fails attributed expected w := by
  unfold Fails
  rw [agree]
theorem failure_transport_family {W A : Type} (actual attributed expected : W → A)
    (agree : ∀ w, actual w = attributed w) :
    (∃ w, Fails actual expected w) ↔ (∃ w, Fails attributed expected w) := by
  constructor
  · rintro ⟨w,h⟩
    exact ⟨w,(failure_transport actual attributed expected w (agree w)).mp h⟩
  · rintro ⟨w,h⟩
    exact ⟨w,(failure_transport actual attributed expected w (agree w)).mpr h⟩
theorem distinguishing_criterion {W A : Type} (actual attributed : W → A) (w : W)
    (different : actual w ≠ attributed w) :
    ¬ Fails actual actual w ∧ Fails attributed actual w := by
  exact ⟨fun h => h rfl, fun h => different h.symm⟩
theorem universal_failure_equivalence_implies_agree {W A : Type}
    (actual attributed : W → A) (w : W)
    (h : ∀ expected : W → A, Fails actual expected w ↔ Fails attributed expected w) :
    actual w = attributed w := by
  have hn : ¬ Fails actual actual w := fun hf => hf rfl
  have ha : ¬ Fails attributed actual w := fun hf => hn ((h actual).mpr hf)
  exact Classical.byContradiction (fun hneq => ha (fun e => hneq e.symm))

def dependent : Bool → Bool := id
def nihilist : Bool → Bool := fun _ => false
def reified : Bool → Bool := fun _ => true
def benchmark : Bool → Bool := id

theorem dependent_matches (w : Bool) : ¬ Fails dependent benchmark w := fun h => h rfl
theorem nihilist_fails_present : Fails nihilist benchmark true := by simp [Fails, nihilist, benchmark]
theorem nihilist_matches_absent : ¬ Fails nihilist benchmark false := by simp [Fails, nihilist, benchmark]
theorem reified_fails_absent : Fails reified benchmark false := by simp [Fails, reified, benchmark]
theorem reified_matches_present : ¬ Fails reified benchmark true := by simp [Fails, reified, benchmark]
theorem attributed_counterexample_not_actual :
    Fails nihilist benchmark true ∧ ¬ Fails dependent benchmark true :=
  ⟨nihilist_fails_present,dependent_matches true⟩
theorem one_context_agree_not_global :
    dependent false = nihilist false ∧ dependent true ≠ nihilist true := by decide
theorem legitimate_actual_criticism :
    Fails dependent (fun _ => false) true := by simp [Fails, dependent]
theorem legitimate_criticism_transfers :
    Fails dependent (fun _ => false) true ∧ Fails reified (fun _ => false) true := by simp [Fails, dependent, reified]
theorem no_claim_decoder_from_single_context :
    ¬ ∃ f : Bool → (Bool → Bool), ∀ claim : Bool → Bool, f (claim false) = claim := by
  rintro ⟨f,h⟩
  have a := h dependent
  have b := h nihilist
  change f false = dependent at a
  change f false = nihilist at b
  have e := congrFun (a.symm.trans b) true
  cases e

-- Finite derivations in an arbitrary unary support graph.
-- A graph edge is an inference permission, not actual evidence.
inductive Derives {N : Type} (seed : N → Prop) (edge : N → N → Prop) : N → Prop where
  | base {x : N} : seed x → Derives seed edge x
  | step {x y : N} : Derives seed edge x → edge x y → Derives seed edge y
inductive Reach {N : Type} (edge : N → N → Prop) : N → N → Prop where
  | refl (x : N) : Reach edge x x
  | step {x y z : N} : Reach edge x y → edge y z → Reach edge x z

theorem derivation_has_seed {N : Type} {s : N → Prop} {e : N → N → Prop} {x : N}
    (d : Derives s e x) : ∃ y, s y ∧ Reach e y x := by
  induction d with
  | @base x h => exact ⟨x,h,Reach.refl x⟩
  | @step x y d h ih =>
    obtain ⟨z,hz,hreach⟩ := ih
    exact ⟨z,hz,Reach.step hreach h⟩
theorem propagate_seed {N : Type} {s : N → Prop} {e : N → N → Prop} {x y : N}
    (h : s x) (r : Reach e x y) : Derives s e y := by
  induction r with
  | refl => exact Derives.base h
  | step _ he ih => exact Derives.step ih he
theorem derivation_iff_seed_path {N : Type} (s : N → Prop) (e : N → N → Prop) (x : N) :
    Derives s e x ↔ ∃ y, s y ∧ Reach e y x := by
  constructor
  · exact derivation_has_seed
  · rintro ⟨y,hy,hr⟩
    exact propagate_seed hy hr
theorem no_seed_no_derivation {N : Type} (s : N → Prop) (e : N → N → Prop)
    (h : ∀ x, ¬ s x) (x : N) : ¬ Derives s e x := by
  intro d
  obtain ⟨y,hy,_⟩ := derivation_has_seed d
  exact h y hy
theorem no_circular_seed {N : Type} (e : N → N → Prop) (x : N) :
    ¬ Derives (fun _ => False) e x :=
  no_seed_no_derivation _ e (fun _ h => h) x
theorem monotone_seed {N : Type} {s t : N → Prop} {e : N → N → Prop} {x : N}
    (h : ∀ y, s y → t y) (d : Derives s e x) : Derives t e x := by
  obtain ⟨y,hy,hr⟩ := derivation_has_seed d
  exact propagate_seed (h y hy) hr
theorem derivation_sound_if_model {N : Type} {s : N → Prop} {e : N → N → Prop}
    (truth : N → Prop) (hs : ∀ x, s x → truth x)
    (he : ∀ x y, truth x → e x y → truth y) {x : N}
    (d : Derives s e x) : truth x := by
  induction d with
  | base h => exact hs _ h
  | step _ h ih => exact he _ _ ih h
theorem self_edge_does_not_generate {N : Type} (x : N) :
    ¬ Derives (fun _ => False) (fun a b => a = b) x :=
  no_circular_seed _ _
theorem self_edge_preserves_existing {N : Type} {s : N → Prop} (x : N) (h : s x) :
    Derives s (fun a b => a = b) x :=
  Derives.step (Derives.base h) rfl

inductive Node where | observation | alternate | rule
  deriving DecidableEq, Repr

-- The two incoming edges are grounded only when their source has a seed.
-- Self-edge and return edge permit cycles; they are not base evidence.
def link (x y : Node) : Prop :=
  (x = .observation ∧ y = .rule) ∨
  (x = .alternate ∧ y = .rule) ∨
  (x = .rule ∧ (y = .rule ∨ y = .observation))
def inputs (a b ctx : Bool) (x : Node) : Prop :=
  (x = .observation ∧ a = true ∧ ctx = true) ∨
  (x = .alternate ∧ b = true ∧ ctx = true)

theorem entry_a (a b ctx : Bool) (ha : a = true) (hc : ctx = true) :
    Derives (inputs a b ctx) link Node.rule := by
  apply Derives.step (x := Node.observation)
  · apply Derives.base
    exact Or.inl ⟨rfl,ha,hc⟩
  · exact Or.inl ⟨rfl,rfl⟩
theorem entry_b (a b ctx : Bool) (hb : b = true) (hc : ctx = true) :
    Derives (inputs a b ctx) link Node.rule := by
  apply Derives.step (x := Node.alternate)
  · apply Derives.base
    exact Or.inr ⟨rfl,hb,hc⟩
  · exact Or.inr (Or.inl ⟨rfl,rfl⟩)
theorem rule_iff_conditions (a b ctx : Bool) :
    Derives (inputs a b ctx) link Node.rule ↔
    (a = true ∨ b = true) ∧ ctx = true := by
  constructor
  · intro h
    obtain ⟨x,hseed,_⟩ := derivation_has_seed h
    rcases hseed with ⟨_,ha,hc⟩ | ⟨_,hb,hc⟩
    · exact ⟨Or.inl ha,hc⟩
    · exact ⟨Or.inr hb,hc⟩
  · rintro ⟨ha|hb,hc⟩
    · exact entry_a a b ctx ha hc
    · exact entry_b a b ctx hb hc
theorem no_evidence_no_rule (ctx : Bool) :
    ¬ Derives (inputs false false ctx) link Node.rule := by
  rw [rule_iff_conditions]
  simp
theorem no_context_no_rule (a b : Bool) :
    ¬ Derives (inputs a b false) link Node.rule := by
  rw [rule_iff_conditions]
  simp
theorem cycle_with_evidence :
    Derives (inputs true false true) link Node.rule := entry_a _ _ _ rfl rfl
theorem cycle_without_evidence :
    ¬ Derives (inputs false false true) link Node.rule := no_evidence_no_rule true
theorem alternative_survives_withdrawal :
    Derives (inputs false true true) link Node.rule := entry_b _ _ _ rfl rfl
theorem withdrawal_can_change_support :
    Derives (inputs true false true) link Node.rule ∧
    ¬ Derives (inputs false false true) link Node.rule :=
  ⟨cycle_with_evidence,cycle_without_evidence⟩
theorem support_not_truth_without_soundness :
    Derives (inputs true false true) link Node.rule ∧ ¬ (fun _ : Node => False) Node.rule :=
  ⟨cycle_with_evidence,fun h => h⟩

-- The provenance of a prior derivation is kept as a historical fact,
-- not as an authorization or a sufficient current derivation.
theorem old_derivation_not_current :
    (Derives (inputs true false true) link Node.rule) ∧
    ¬ Derives (inputs true false false) link Node.rule :=
  ⟨cycle_with_evidence,no_context_no_rule true false⟩

-- Separate evidence from permission to apply a particular inference.
def gatedLink (ctx permit : Bool) (x y : Node) : Prop :=
  ctx = true ∧ permit = true ∧ link x y

theorem gated_rule_iff (a b ctx permit : Bool) :
    Derives (inputs a b true) (gatedLink ctx permit) Node.rule ↔
    (a = true ∨ b = true) ∧ ctx = true ∧ permit = true := by
  constructor
  · intro d
    have hgate : ctx = true ∧ permit = true := by
      cases d with
      | base h => simp [inputs] at h
      | step _ he => exact ⟨he.1,he.2.1⟩
    obtain ⟨x,hseed,_⟩ := derivation_has_seed d
    rcases hseed with ⟨_,ha,_⟩ | ⟨_,hb,_⟩
    · exact ⟨Or.inl ha,hgate⟩
    · exact ⟨Or.inr hb,hgate⟩
  · rintro ⟨ha|hb,hc,hp⟩
    · exact Derives.step (Derives.base (Or.inl ⟨rfl,ha,rfl⟩))
        ⟨hc,hp,Or.inl ⟨rfl,rfl⟩⟩
    · exact Derives.step (Derives.base (Or.inr ⟨rfl,hb,rfl⟩))
        ⟨hc,hp,Or.inr (Or.inl ⟨rfl,rfl⟩)⟩

theorem evidence_persists_when_inference_withdrawn :
    Derives (inputs true false true) (gatedLink true false) Node.observation ∧
    ¬ Derives (inputs true false true) (gatedLink true false) Node.rule := by
  refine ⟨Derives.base (Or.inl ⟨rfl,rfl,rfl⟩),?_⟩
  rw [gated_rule_iff]
  simp
theorem gate_open_not_seed :
    ¬ Derives (inputs false false true) (gatedLink true true) Node.rule := by
  rw [gated_rule_iff]
  simp
theorem gate_closed_alternate_not_enough :
    ¬ Derives (inputs false true true) (gatedLink false true) Node.rule := by
  rw [gated_rule_iff]
  simp

-- Grounded soundness remains an independent premise: it is not
-- conferred by membership in the support closure.
theorem unsupported_semantic_rule_example :
    Derives (inputs true false true) (gatedLink true true) Node.rule ∧
    (fun n : Node => n = Node.observation) Node.observation ∧
    ¬ (fun n : Node => n = Node.observation) Node.rule := by
  refine ⟨(gated_rule_iff true false true true).mpr ⟨Or.inl rfl,rfl,rfl⟩,rfl,?_⟩
  decide

-- Unknown external state is not negative evidence. An explicit
-- observed value may disagree with both current claim and attribution.
def checkedFailure (claim : Bool) (seen : Option Bool) : Option Bool :=
  seen.map (fun value => claim != value)
theorem missing_not_refutation (claim : Bool) :
    checkedFailure claim none = none := rfl
theorem reported_conflict_not_same_false :
    checkedFailure true (some false) = some true ∧ checkedFailure true none = none := by decide
theorem same_claim_different_criterion :
    checkedFailure true (some false) ≠ checkedFailure true (some true) := by decide
theorem same_attribution_different_actual :
    checkedFailure (nihilist true) (some true) = some true ∧
    checkedFailure (dependent true) (some true) = some false := by decide
theorem actual_fails_observed_value :
    checkedFailure (dependent true) (some false) = some true := rfl

-- A claimed self-supporting set may be closed without being derivable.
theorem empty_seed_closed_full_set :
    (∀ _ : Node, False → True) ∧
    (∀ x y : Node, True → link x y → True) ∧
    ¬ Derives (fun _ : Node => False) link Node.rule :=
  ⟨fun _ _ => trivial,fun _ _ _ _ => trivial,no_circular_seed link Node.rule⟩

theorem universal_failure_iff {W A : Type} (p q : W → A) (w : W) :
    (∀ expected : W → A, Fails p expected w ↔ Fails q expected w) ↔ p w = q w :=
  ⟨universal_failure_equivalence_implies_agree p q w,
    fun h expected => failure_transport p q expected w h⟩

theorem fixed_bool_failure_iff (p q expected : Bool) :
    (p ≠ expected ↔ q ≠ expected) ↔ p = q := by
  cases p <;> cases q <;> cases expected <;> decide

theorem fixed_multivalued_failure_not_equality :
    (Fails (fun _ : Unit => (1 : Nat)) (fun _ => 0) () ↔
     Fails (fun _ : Unit => (2 : Nat)) (fun _ => 0) ()) ∧ (1 : Nat) ≠ 2 := by
  simp [Fails]

-- One binary-premise inference is not reducible to either incoming edge.
inductive BothSupport (seed : Node → Prop) (enabled : Prop) : Node → Prop where
  | base {x : Node} : seed x → BothSupport seed enabled x
  | self {x : Node} : BothSupport seed enabled x → BothSupport seed enabled x
  | joint : BothSupport seed enabled .observation →
      BothSupport seed enabled .alternate → enabled → BothSupport seed enabled .rule

theorem bothSupport_sound {s : Node → Prop} {enabled : Prop}
    (T : Node → Prop) (hs : ∀ x, s x → T x)
    (hj : T .observation → T .alternate → enabled → T .rule)
    {x : Node} (d : BothSupport s enabled x) : T x := by
  induction d with
  | base h => exact hs _ h
  | self _ ih => exact ih
  | joint _ _ h i j => exact hj i j h

theorem joint_requires_both (a b : Bool) (enabled : Prop) :
    BothSupport (inputs a b true) enabled .rule ↔
    a = true ∧ b = true ∧ enabled := by
  constructor
  · intro d
    let T : Node → Prop := fun n => match n with
      | .observation => a = true
      | .alternate => b = true
      | .rule => a = true ∧ b = true ∧ enabled
    have hs : ∀ x, inputs a b true x → T x := by
      intro x h
      cases x <;> simp [inputs,T] at h ⊢ <;> assumption
    exact bothSupport_sound T hs (fun h₁ h₂ he => ⟨h₁,h₂,he⟩) d
  · rintro ⟨ha,hb,he⟩
    exact BothSupport.joint
      (BothSupport.base (Or.inl ⟨rfl,ha,rfl⟩))
      (BothSupport.base (Or.inr ⟨rfl,hb,rfl⟩)) he

theorem single_entrance_not_joint :
    ¬ BothSupport (inputs true false true) True Node.rule := by
  rw [joint_requires_both]
  simp
theorem both_entrances_joint :
    BothSupport (inputs true true true) True Node.rule :=
  (joint_requires_both true true True).mpr ⟨rfl,rfl,trivial⟩
theorem joint_depends_on_rule :
    ¬ BothSupport (inputs true true true) False Node.rule := by
  rw [joint_requires_both]
  simp

end Madhyamaka.Ch24V13
#eval Lean.versionString
#print axioms Madhyamaka.Ch24V13.failure_transport
#print axioms Madhyamaka.Ch24V13.failure_transport_family
#print axioms Madhyamaka.Ch24V13.distinguishing_criterion
#print axioms Madhyamaka.Ch24V13.universal_failure_equivalence_implies_agree
#print axioms Madhyamaka.Ch24V13.dependent_matches
#print axioms Madhyamaka.Ch24V13.nihilist_fails_present
#print axioms Madhyamaka.Ch24V13.nihilist_matches_absent
#print axioms Madhyamaka.Ch24V13.reified_fails_absent
#print axioms Madhyamaka.Ch24V13.reified_matches_present
#print axioms Madhyamaka.Ch24V13.attributed_counterexample_not_actual
#print axioms Madhyamaka.Ch24V13.one_context_agree_not_global
#print axioms Madhyamaka.Ch24V13.legitimate_actual_criticism
#print axioms Madhyamaka.Ch24V13.legitimate_criticism_transfers
#print axioms Madhyamaka.Ch24V13.no_claim_decoder_from_single_context
#print axioms Madhyamaka.Ch24V13.derivation_has_seed
#print axioms Madhyamaka.Ch24V13.propagate_seed
#print axioms Madhyamaka.Ch24V13.derivation_iff_seed_path
#print axioms Madhyamaka.Ch24V13.no_seed_no_derivation
#print axioms Madhyamaka.Ch24V13.no_circular_seed
#print axioms Madhyamaka.Ch24V13.monotone_seed
#print axioms Madhyamaka.Ch24V13.derivation_sound_if_model
#print axioms Madhyamaka.Ch24V13.self_edge_does_not_generate
#print axioms Madhyamaka.Ch24V13.self_edge_preserves_existing
#print axioms Madhyamaka.Ch24V13.entry_a
#print axioms Madhyamaka.Ch24V13.entry_b
#print axioms Madhyamaka.Ch24V13.rule_iff_conditions
#print axioms Madhyamaka.Ch24V13.no_evidence_no_rule
#print axioms Madhyamaka.Ch24V13.no_context_no_rule
#print axioms Madhyamaka.Ch24V13.cycle_with_evidence
#print axioms Madhyamaka.Ch24V13.cycle_without_evidence
#print axioms Madhyamaka.Ch24V13.alternative_survives_withdrawal
#print axioms Madhyamaka.Ch24V13.withdrawal_can_change_support
#print axioms Madhyamaka.Ch24V13.support_not_truth_without_soundness
#print axioms Madhyamaka.Ch24V13.old_derivation_not_current
#print axioms Madhyamaka.Ch24V13.gated_rule_iff
#print axioms Madhyamaka.Ch24V13.evidence_persists_when_inference_withdrawn
#print axioms Madhyamaka.Ch24V13.gate_open_not_seed
#print axioms Madhyamaka.Ch24V13.gate_closed_alternate_not_enough
#print axioms Madhyamaka.Ch24V13.unsupported_semantic_rule_example
#print axioms Madhyamaka.Ch24V13.missing_not_refutation
#print axioms Madhyamaka.Ch24V13.reported_conflict_not_same_false
#print axioms Madhyamaka.Ch24V13.same_claim_different_criterion
#print axioms Madhyamaka.Ch24V13.same_attribution_different_actual
#print axioms Madhyamaka.Ch24V13.actual_fails_observed_value
#print axioms Madhyamaka.Ch24V13.empty_seed_closed_full_set
#print axioms Madhyamaka.Ch24V13.universal_failure_iff
#print axioms Madhyamaka.Ch24V13.fixed_bool_failure_iff
#print axioms Madhyamaka.Ch24V13.fixed_multivalued_failure_not_equality
#print axioms Madhyamaka.Ch24V13.bothSupport_sound
#print axioms Madhyamaka.Ch24V13.joint_requires_both
#print axioms Madhyamaka.Ch24V13.single_entrance_not_joint
#print axioms Madhyamaka.Ch24V13.both_entrances_joint
#print axioms Madhyamaka.Ch24V13.joint_depends_on_rule
