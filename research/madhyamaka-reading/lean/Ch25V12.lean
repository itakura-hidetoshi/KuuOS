import Lean
namespace Madhyamaka.Ch25V12
#eval Lean.versionString

structure Ref where
  available : Bool
  value : Bool
  deriving DecidableEq

def Pos (r : Ref) : Prop := r.available = true ∧ r.value = true
def Neg (r : Ref) : Prop := r.available = true ∧ r.value = false
def Described (r : Ref) : Prop := Pos r ∨ Neg r
def PairDescribed (r s : Ref) : Prop := Described r ∧ Described s
def JointSigned (r s : Ref) : Prop := Pos r ∧ Neg s

theorem positive_requires_ref {r : Ref} (h : Pos r) : r.available = true := h.1
theorem negative_requires_ref {r : Ref} (h : Neg r) : r.available = true := h.1
theorem pos_neg_exclusive (r : Ref) : ¬ (Pos r ∧ Neg r) := by
  rintro ⟨p,n⟩
  have e := p.2.symm.trans n.2
  cases e
theorem described_iff_ref (r : Ref) : Described r ↔ r.available = true := by
  constructor
  · exact fun h => h.elim And.left And.left
  · intro h
    cases hv : r.value with
    | false => exact Or.inr ⟨h,hv⟩
    | true => exact Or.inl ⟨h,hv⟩
theorem absent_not_positive {r : Ref} (h : r.available = false) : ¬ Pos r := by
  intro p
  cases h.symm.trans p.1
theorem absent_not_negative {r : Ref} (h : r.available = false) : ¬ Neg r := by
  intro p
  cases h.symm.trans p.1
theorem not_pos_not_neg_missing : ¬ Pos ⟨false,true⟩ ∧ ¬ Neg ⟨false,true⟩ :=
  ⟨absent_not_positive rfl,absent_not_negative rfl⟩
theorem neg_not_missing {r : Ref} (h : Neg r) : r.available ≠ false := by
  rw [h.1]
  decide
theorem pair_described_references (r s : Ref) :
    PairDescribed r s ↔ r.available = true ∧ s.available = true := by
  unfold PairDescribed
  rw [described_iff_ref,described_iff_ref]
theorem joint_signed_pair {r s : Ref} (h : JointSigned r s) : PairDescribed r s :=
  ⟨Or.inl h.1,Or.inr h.2⟩
theorem pair_not_joint : PairDescribed ⟨true,true⟩ ⟨true,true⟩ ∧
    ¬ JointSigned ⟨true,true⟩ ⟨true,true⟩ := by
  simp [PairDescribed,Described,Pos,Neg,JointSigned]
theorem joint_signed_distinct : JointSigned ⟨true,true⟩ ⟨true,false⟩ := ⟨⟨rfl,rfl⟩,⟨rfl,rfl⟩⟩
theorem joint_signed_same_impossible (r : Ref) : ¬ JointSigned r r := pos_neg_exclusive r
theorem pair_without_first_ref (r s : Ref) (h : r.available = false) : ¬ PairDescribed r s := by
  intro p
  cases h.symm.trans ((pair_described_references r s).1 p).1
theorem pair_without_second_ref (r s : Ref) (h : s.available = false) : ¬ PairDescribed r s := by
  intro p
  cases h.symm.trans ((pair_described_references r s).1 p).2
def withdraw (r : Ref) : Ref := ⟨false,r.value⟩
theorem withdraw_preserves_value (r : Ref) : (withdraw r).value = r.value := rfl
theorem withdraw_erases_description (r : Ref) : ¬ Described (withdraw r) := by
  intro h
  have e := (described_iff_ref _).1 h
  cases e
theorem withdraw_pair_left (r s : Ref) : ¬ PairDescribed (withdraw r) s :=
  pair_without_first_ref _ _ rfl
theorem withdraw_pair_right (r s : Ref) : ¬ PairDescribed r (withdraw s) :=
  pair_without_second_ref _ _ rfl
theorem latent_value_not_determined_by_missing :
    ¬ Described ⟨false,true⟩ ∧ ¬ Described ⟨false,false⟩ :=
  ⟨fun h => withdraw_erases_description ⟨true,true⟩ h,
    fun h => withdraw_erases_description ⟨true,false⟩ h⟩

structure Graph where
  ra : Bool
  rb : Bool
  ab : Bool
  ba : Bool
  deriving DecidableEq

structure Support where
  a : Bool
  b : Bool
  deriving DecidableEq

def update (g : Graph) (p : Support) : Support :=
  ⟨g.ra || (g.ba && p.b), g.rb || (g.ab && p.a)⟩

def ground (g : Graph) : Support :=
  ⟨g.ra || (g.ba && g.rb), g.rb || (g.ab && g.ra)⟩

def Fixed (g : Graph) (p : Support) : Prop := update g p = p
def Includes (q p : Support) : Prop := (p.a = true → q.a = true) ∧ (p.b = true → q.b = true)

def Closed (g : Graph) (p : Support) : Prop := Includes p (update g p)
def Zero : Support := ⟨false,false⟩
def Full : Support := ⟨true,true⟩

theorem includes_refl (p : Support) : Includes p p := ⟨id,id⟩
theorem includes_trans {p q r : Support} (h : Includes p q) (k : Includes q r) : Includes p r :=
  ⟨fun x => h.1 (k.1 x),fun x => h.2 (k.2 x)⟩
theorem zero_included (p : Support) : Includes p Zero := by
  constructor <;> intro h <;> cases h
theorem full_includes (p : Support) : Includes Full p := ⟨fun _ => rfl,fun _ => rfl⟩
theorem fixed_closed {g : Graph} {p : Support} (h : Fixed g p) : Closed g p := by
  unfold Closed
  rw [show update g p = p from h]
  exact includes_refl p
theorem ground_two_iterations (g : Graph) : update g (update g Zero) = ground g := by
  cases g with
  | mk a b c d => cases a <;> cases b <;> cases c <;> cases d <;> rfl
theorem ground_fixed (g : Graph) : Fixed g (ground g) := by
  cases g with
  | mk a b c d => cases a <;> cases b <;> cases c <;> cases d <;> rfl
theorem ground_closed (g : Graph) : Closed g (ground g) := fixed_closed (ground_fixed g)
theorem ground_least_closed (g : Graph) (p : Support) (h : Closed g p) : Includes p (ground g) := by
  cases g with
  | mk a b c d =>
    cases p with
    | mk x y =>
      cases a <;> cases b <;> cases c <;> cases d <;> cases x <;> cases y <;>
        simp_all [Closed,Includes,update,ground]
theorem ground_least_fixed (g : Graph) (p : Support) (h : Fixed g p) : Includes p (ground g) :=
  ground_least_closed g p (fixed_closed h)
theorem ground_a_iff (g : Graph) : (ground g).a = true ↔
    g.ra = true ∨ (g.ba = true ∧ g.rb = true) := by simp [ground]
theorem ground_b_iff (g : Graph) : (ground g).b = true ↔
    g.rb = true ∨ (g.ab = true ∧ g.ra = true) := by simp [ground]
theorem root_a_grounded (g : Graph) (h : g.ra = true) : (ground g).a = true :=
  (ground_a_iff g).2 (Or.inl h)
theorem root_b_grounded (g : Graph) (h : g.rb = true) : (ground g).b = true :=
  (ground_b_iff g).2 (Or.inl h)
theorem b_to_a_grounded (g : Graph) (h : g.rb = true) (e : g.ba = true) : (ground g).a = true :=
  (ground_a_iff g).2 (Or.inr ⟨e,h⟩)
theorem a_to_b_grounded (g : Graph) (h : g.ra = true) (e : g.ab = true) : (ground g).b = true :=
  (ground_b_iff g).2 (Or.inr ⟨e,h⟩)
theorem no_roots_ground_zero (g : Graph) (a : g.ra = false) (b : g.rb = false) : ground g = Zero := by
  simp [ground,Zero,a,b]
theorem cyclic_without_roots : Fixed ⟨false,false,true,true⟩ Full ∧
    Fixed ⟨false,false,true,true⟩ Zero ∧ ground ⟨false,false,true,true⟩ = Zero :=
  ⟨rfl,rfl,rfl⟩
theorem cycle_fixed_not_grounded : ∃ g p, Fixed g p ∧ p ≠ ground g := by
  refine ⟨⟨false,false,true,true⟩,Full,rfl,?_⟩
  decide
theorem extra_fixed_characterization (g : Graph) (p : Support) (h : Fixed g p)
    (extra : p ≠ ground g) :
    g.ra = false ∧ g.rb = false ∧ g.ab = true ∧ g.ba = true ∧ p = Full := by
  cases g with
  | mk a b c d =>
    cases p with
    | mk x y =>
      cases a <;> cases b <;> cases c <;> cases d <;> cases x <;> cases y <;>
        simp_all [Fixed,update,ground,Full]
theorem extra_fixed_is_cycle (g : Graph) (p : Support) (h : Fixed g p) :
    p = ground g ∨ (g.ra = false ∧ g.rb = false ∧ g.ab = true ∧ g.ba = true ∧ p = Full) := by
  by_cases e : p = ground g
  · exact Or.inl e
  · exact Or.inr (extra_fixed_characterization g p h e)
theorem root_a_unique (g : Graph) (p : Support) (h : Fixed g p) (r : g.ra = true) : p = ground g := by
  rcases extra_fixed_is_cycle g p h with a | b
  · exact a
  · cases r.symm.trans b.1
theorem root_b_unique (g : Graph) (p : Support) (h : Fixed g p) (r : g.rb = true) : p = ground g := by
  rcases extra_fixed_is_cycle g p h with a | b
  · exact a
  · cases r.symm.trans b.2.1
theorem not_cycle_unique (g : Graph) (p : Support) (h : Fixed g p)
    (e : g.ab = false ∨ g.ba = false) : p = ground g := by
  rcases extra_fixed_is_cycle g p h with a | b
  · exact a
  · rcases e with e | e
    · cases e.symm.trans b.2.2.1
    · cases e.symm.trans b.2.2.2.1

def dropA (g : Graph) : Graph := {g with ra := false}
theorem drop_a_value (g : Graph) : (dropA g).ra = false := rfl
theorem drop_a_other_root (g : Graph) : (dropA g).rb = g.rb := rfl
theorem drop_a_edges (g : Graph) : (dropA g).ab = g.ab ∧ (dropA g).ba = g.ba := ⟨rfl,rfl⟩
theorem drop_ground_a_iff (g : Graph) : (ground (dropA g)).a = true ↔ g.ba = true ∧ g.rb = true := by
  simp [ground,dropA]
theorem drop_ground_b_iff (g : Graph) : (ground (dropA g)).b = true ↔ g.rb = true := by
  simp [ground,dropA]
theorem drop_root_preserves_alternate (g : Graph) (r : g.rb = true) (e : g.ba = true) :
    ground (dropA g) = Full := by simp [ground,dropA,Full,r,e]
theorem drop_root_ungrounds (g : Graph) (r : g.rb = false) : ground (dropA g) = Zero :=
  no_roots_ground_zero _ rfl r
theorem drop_monotone (g : Graph) : Includes (ground g) (ground (dropA g)) := by
  exact ⟨fun h => (ground_a_iff g).2 (Or.inr ((drop_ground_a_iff g).1 h)),
    fun h => root_b_grounded g ((drop_ground_b_iff g).1 h)⟩
theorem old_fixed_after_drop :
    ground ⟨true,false,true,true⟩ = Full ∧
    Fixed (dropA ⟨true,false,true,true⟩) Full ∧
    ground (dropA ⟨true,false,true,true⟩) = Zero := ⟨rfl,rfl,rfl⟩

def judge (p : Support) (r : Ref) : Option Bool := if p.a && r.available then some r.value else none
theorem no_support_unknown (p : Support) (r : Ref) (h : p.a = false) : judge p r = none := by simp [judge,h]
theorem supported_missing_unknown (p : Support) (r : Ref) (h : r.available = false) : judge p r = none := by simp [judge,h]
theorem supported_present_decides (p : Support) (r : Ref) (h : p.a = true) (k : r.available = true) :
    judge p r = some r.value := by simp [judge,h,k]
theorem ungrounded_truth_not_false : judge (ground ⟨false,false,true,true⟩) ⟨true,true⟩ = none := rfl
theorem ungrounded_false_not_known : judge (ground ⟨false,false,true,true⟩) ⟨true,false⟩ = none := rfl
theorem fixed_not_grounded_can_decide :
    judge Full ⟨true,true⟩ = some true ∧ judge (ground ⟨false,false,true,true⟩) ⟨true,true⟩ = none :=
  ⟨rfl,rfl⟩

structure World where
  response : Bool → Bool

def atRef (w : World) (a : Bool) : Ref := ⟨a,w.response a⟩
def Effect (w : World) : Prop := w.response false ≠ w.response true
def StableWorld : World := ⟨fun _ => true⟩
def SensitiveWorld : World := ⟨id⟩
theorem both_depend_on_reference (w : World) : ¬ Described (atRef w false) := by
  intro h
  have e := (described_iff_ref _).1 h
  cases e
theorem both_baseline_equal : atRef StableWorld true = atRef SensitiveWorld true := rfl
theorem stable_no_effect : ¬ Effect StableWorld := by simp [Effect,StableWorld]
theorem sensitive_effect : Effect SensitiveWorld := by simp [Effect,SensitiveWorld]
theorem reference_dependence_not_effect : ¬ Described (atRef StableWorld false) ∧
    Described (atRef StableWorld true) ∧ ¬ Effect StableWorld :=
  ⟨both_depend_on_reference _,(described_iff_ref _).2 rfl,stable_no_effect⟩
theorem baseline_cannot_classify_effect : ¬ ∃ f : Ref → Bool,
    ∀ w : World, f (atRef w true) = true ↔ Effect w := by
  rintro ⟨f,h⟩
  have p := (h SensitiveWorld).2 sensitive_effect
  rw [← both_baseline_equal] at p
  exact stable_no_effect ((h StableWorld).1 p)
theorem same_ground_different_retraction :
    ground ⟨true,false,true,true⟩ = ground ⟨true,true,true,true⟩ ∧
    ground (dropA ⟨true,false,true,true⟩) ≠ ground (dropA ⟨true,true,true,true⟩) := by
  constructor
  · rfl
  · decide
end Madhyamaka.Ch25V12
#print axioms Madhyamaka.Ch25V12.positive_requires_ref
#print axioms Madhyamaka.Ch25V12.negative_requires_ref
#print axioms Madhyamaka.Ch25V12.pos_neg_exclusive
#print axioms Madhyamaka.Ch25V12.described_iff_ref
#print axioms Madhyamaka.Ch25V12.absent_not_positive
#print axioms Madhyamaka.Ch25V12.absent_not_negative
#print axioms Madhyamaka.Ch25V12.not_pos_not_neg_missing
#print axioms Madhyamaka.Ch25V12.neg_not_missing
#print axioms Madhyamaka.Ch25V12.pair_described_references
#print axioms Madhyamaka.Ch25V12.joint_signed_pair
#print axioms Madhyamaka.Ch25V12.pair_not_joint
#print axioms Madhyamaka.Ch25V12.joint_signed_distinct
#print axioms Madhyamaka.Ch25V12.joint_signed_same_impossible
#print axioms Madhyamaka.Ch25V12.pair_without_first_ref
#print axioms Madhyamaka.Ch25V12.pair_without_second_ref
#print axioms Madhyamaka.Ch25V12.withdraw_preserves_value
#print axioms Madhyamaka.Ch25V12.withdraw_erases_description
#print axioms Madhyamaka.Ch25V12.withdraw_pair_left
#print axioms Madhyamaka.Ch25V12.withdraw_pair_right
#print axioms Madhyamaka.Ch25V12.latent_value_not_determined_by_missing
#print axioms Madhyamaka.Ch25V12.includes_refl
#print axioms Madhyamaka.Ch25V12.includes_trans
#print axioms Madhyamaka.Ch25V12.zero_included
#print axioms Madhyamaka.Ch25V12.full_includes
#print axioms Madhyamaka.Ch25V12.fixed_closed
#print axioms Madhyamaka.Ch25V12.ground_two_iterations
#print axioms Madhyamaka.Ch25V12.ground_fixed
#print axioms Madhyamaka.Ch25V12.ground_closed
#print axioms Madhyamaka.Ch25V12.ground_least_closed
#print axioms Madhyamaka.Ch25V12.ground_least_fixed
#print axioms Madhyamaka.Ch25V12.ground_a_iff
#print axioms Madhyamaka.Ch25V12.ground_b_iff
#print axioms Madhyamaka.Ch25V12.root_a_grounded
#print axioms Madhyamaka.Ch25V12.root_b_grounded
#print axioms Madhyamaka.Ch25V12.b_to_a_grounded
#print axioms Madhyamaka.Ch25V12.a_to_b_grounded
#print axioms Madhyamaka.Ch25V12.no_roots_ground_zero
#print axioms Madhyamaka.Ch25V12.cyclic_without_roots
#print axioms Madhyamaka.Ch25V12.cycle_fixed_not_grounded
#print axioms Madhyamaka.Ch25V12.extra_fixed_characterization
#print axioms Madhyamaka.Ch25V12.extra_fixed_is_cycle
#print axioms Madhyamaka.Ch25V12.root_a_unique
#print axioms Madhyamaka.Ch25V12.root_b_unique
#print axioms Madhyamaka.Ch25V12.not_cycle_unique
#print axioms Madhyamaka.Ch25V12.drop_a_value
#print axioms Madhyamaka.Ch25V12.drop_a_other_root
#print axioms Madhyamaka.Ch25V12.drop_a_edges
#print axioms Madhyamaka.Ch25V12.drop_ground_a_iff
#print axioms Madhyamaka.Ch25V12.drop_ground_b_iff
#print axioms Madhyamaka.Ch25V12.drop_root_preserves_alternate
#print axioms Madhyamaka.Ch25V12.drop_root_ungrounds
#print axioms Madhyamaka.Ch25V12.drop_monotone
#print axioms Madhyamaka.Ch25V12.old_fixed_after_drop
#print axioms Madhyamaka.Ch25V12.no_support_unknown
#print axioms Madhyamaka.Ch25V12.supported_missing_unknown
#print axioms Madhyamaka.Ch25V12.supported_present_decides
#print axioms Madhyamaka.Ch25V12.ungrounded_truth_not_false
#print axioms Madhyamaka.Ch25V12.ungrounded_false_not_known
#print axioms Madhyamaka.Ch25V12.fixed_not_grounded_can_decide
#print axioms Madhyamaka.Ch25V12.both_depend_on_reference
#print axioms Madhyamaka.Ch25V12.both_baseline_equal
#print axioms Madhyamaka.Ch25V12.stable_no_effect
#print axioms Madhyamaka.Ch25V12.sensitive_effect
#print axioms Madhyamaka.Ch25V12.reference_dependence_not_effect
#print axioms Madhyamaka.Ch25V12.baseline_cannot_classify_effect
#print axioms Madhyamaka.Ch25V12.same_ground_different_retraction
