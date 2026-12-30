import Lean
namespace Madhyamaka.Ch24V34
#eval Lean.versionString
universe u
variable {W : Type u}

def Law (W : Type u) := W → Bool → Bool → Bool
def IndependentC (f : Law W) := ∀ w b, f w false b = f w true b
def DependentC (f : Law W) := ∃ w b, f w false b ≠ f w true b
def IndependentB (f : Law W) := ∀ w c, f w c false = f w c true
def NecessaryC (f : Law W) := ∀ w b, f w false b = false
def SufficientC (f : Law W) := ∀ w b, f w true b = true
def WithoutC (f : Law W) := ∃ w b, f w false b = true
def Fruit (f : Law W) := ∃ w c b, f w c b = true
def PositiveC (f : Law W) (w : W) (b : Bool) :=
  f w false b = false ∧ f w true b = true
def NegativeC (f : Law W) (w : W) (b : Bool) :=
  f w false b = true ∧ f w true b = false
def MonotoneC (f : Law W) := ∀ w b, f w false b = true → f w true b = true

theorem independence_no_dependence {f : Law W} (h : IndependentC f) : ¬ DependentC f := by
  rintro ⟨w,b,n⟩; exact n (h w b)

theorem no_dependence_independence {f : Law W} (h : ¬ DependentC f) : IndependentC f := by
  intro w b
  by_cases e : f w false b = f w true b
  · exact e
  · exact False.elim (h ⟨w,b,e⟩)

theorem dependence_iff_not_independence {f : Law W} :
    DependentC f ↔ ¬ IndependentC f := by
  constructor
  · intro h n; exact independence_no_dependence n h
  · intro n
    apply Classical.byContradiction
    intro d; exact n (no_dependence_independence d)

theorem independent_fruit_without_C {f : Law W} (h : IndependentC f) (p : Fruit f) : WithoutC f := by
  obtain ⟨w,c,b,e⟩ := p
  cases c
  · exact ⟨w,b,e⟩
  · exact ⟨w,b,(h w b).trans e⟩

theorem necessary_no_without {f : Law W} (h : NecessaryC f) : ¬ WithoutC f := by
  rintro ⟨w,b,e⟩
  have bad : false = true := (h w b).symm.trans e
  cases bad

theorem no_without_necessary {f : Law W} (h : ¬ WithoutC f) : NecessaryC f := by
  intro w b
  cases e : f w false b
  · rfl
  · exact False.elim (h ⟨w,b,e⟩)

theorem necessary_iff_no_without {f : Law W} : NecessaryC f ↔ ¬ WithoutC f :=
  ⟨necessary_no_without,no_without_necessary⟩

theorem independent_necessary_no_fruit {f : Law W} (i : IndependentC f) (n : NecessaryC f) :
    ¬ Fruit f := fun h => necessary_no_without n (independent_fruit_without_C i h)

theorem fruit_necessary_depends {f : Law W} (p : Fruit f) (n : NecessaryC f) :
    DependentC f := by
  obtain ⟨w,c,b,e⟩ := p
  cases c
  · have bad : false = true := (n w b).symm.trans e; cases bad
  · refine ⟨w,b,?_⟩
    rw [n w b,e]; decide

theorem without_not_necessary {f : Law W} (h : WithoutC f) : ¬ NecessaryC f :=
  fun n => necessary_no_without n h

theorem positive_dependent {f : Law W} {w : W} {b : Bool} (h : PositiveC f w b) :
    DependentC f := by
  refine ⟨w,b,?_⟩; rw [h.1,h.2]; decide

theorem negative_dependent {f : Law W} {w : W} {b : Bool} (h : NegativeC f w b) :
    DependentC f := by
  refine ⟨w,b,?_⟩; rw [h.1,h.2]; decide

theorem dependent_has_contrast {f : Law W} (h : DependentC f) :
    ∃ w b, PositiveC f w b ∨ NegativeC f w b := by
  obtain ⟨w,b,n⟩ := h
  cases e₀ : f w false b <;> cases e₁ : f w true b
  · exact False.elim (n (e₀.trans e₁.symm))
  · exact ⟨w,b,Or.inl ⟨e₀,e₁⟩⟩
  · exact ⟨w,b,Or.inr ⟨e₀,e₁⟩⟩
  · exact False.elim (n (e₀.trans e₁.symm))

theorem monotone_no_negative {f : Law W} (h : MonotoneC f) {w : W} {b : Bool} :
    ¬ NegativeC f w b := by
  intro n
  have bad : false = true := n.2.symm.trans (h w b n.1); cases bad

theorem monotone_dependence_positive {f : Law W} (m : MonotoneC f) (h : DependentC f) :
    ∃ w b, PositiveC f w b := by
  obtain ⟨w,b,p|n⟩ := dependent_has_contrast h
  · exact ⟨w,b,p⟩
  · exact False.elim (monotone_no_negative m n)

theorem necessity_monotone {f : Law W} (n : NecessaryC f) : MonotoneC f := by
  intro w b p
  have bad : false = true := (n w b).symm.trans p
  cases bad

theorem sufficiency_monotone {f : Law W} (n : SufficientC f) : MonotoneC f :=
  fun w b _ => n w b

theorem both_independent_constant {f : Law W} (c : IndependentC f) (b : IndependentB f) :
    ∀ w x y, f w x y = f w false false := by
  intro w x y
  cases x <;> cases y
  · rfl
  · exact (b w false).symm
  · exact (c w false).symm
  · exact (c w true).symm.trans (b w false).symm

theorem restriction_inherits_independence {V : Type} {f : Law W} (g : V → W)
    (h : IndependentC f) : IndependentC (fun v c b => f (g v) c b) :=
  fun v b => h (g v) b

def IndependentOn (f : Law W) (allowed : W → Bool → Prop) :=
  ∀ w b, allowed w b → f w false b = f w true b
def DependentOn (f : Law W) (allowed : W → Bool → Prop) :=
  ∃ w b, allowed w b ∧ f w false b ≠ f w true b

theorem scoped_no_contrast {f : Law W} {allowed : W → Bool → Prop} (h : IndependentOn f allowed) :
    ¬ DependentOn f allowed := by
  rintro ⟨w,b,a,n⟩; exact n (h w b a)

theorem scope_shrink {f : Law W} {p q : W → Bool → Prop}
    (s : ∀ w b, p w b → q w b) (h : IndependentOn f q) : IndependentOn f p :=
  fun w b a => h w b (s w b a)

theorem scoped_depends_global {f : Law W} {p : W → Bool → Prop} (h : DependentOn f p) :
    DependentC f := by
  obtain ⟨w,b,_,n⟩ := h
  exact ⟨w,b,n⟩

def orLaw : Law Unit := fun _ c b => c || b
def andLaw : Law Unit := fun _ c b => c && b
def xorLaw : Law Unit := fun _ c b => c != b
def altLaw : Law Unit := fun _ _ b => b
def cLaw : Law Unit := fun _ c _ => c
def fixedLaw : Law Unit := fun _ _ _ => true

theorem or_without_C : WithoutC orLaw := ⟨(),true,rfl⟩
theorem or_dependent_C : DependentC orLaw := ⟨(),false,by decide⟩
theorem without_not_independent : WithoutC orLaw ∧ ¬ IndependentC orLaw :=
  ⟨or_without_C,fun h => independence_no_dependence h or_dependent_C⟩
theorem or_sufficient_C : SufficientC orLaw := by intro w b; cases b <;> rfl
theorem or_not_necessary_C : ¬ NecessaryC orLaw := without_not_necessary or_without_C
theorem and_necessary_C : NecessaryC andLaw := by intro w b; cases b <;> rfl
theorem and_not_sufficient_C : ¬ SufficientC andLaw := by
  intro h; have bad : false = true := h () false; cases bad
theorem and_dependent_C : DependentC andLaw := ⟨(),true,by decide⟩
theorem and_positive_only_context :
    PositiveC andLaw () true ∧ ¬ PositiveC andLaw () false := by
  refine ⟨⟨rfl,rfl⟩,?_⟩; intro h; cases h.2
theorem xor_both_directions :
    PositiveC xorLaw () false ∧ NegativeC xorLaw () true := ⟨⟨rfl,rfl⟩,⟨rfl,rfl⟩⟩
theorem xor_not_monotone : ¬ MonotoneC xorLaw :=
  fun m => monotone_no_negative m xor_both_directions.2
theorem independent_C_not_independent_B :
    IndependentC altLaw ∧ ¬ IndependentB altLaw := by
  refine ⟨fun _ _ => rfl,?_⟩
  intro h; have bad : false = true := h () false; cases bad
theorem empty_scope_vacuity :
    IndependentOn orLaw (fun _ _ => False) ∧ DependentC orLaw :=
  ⟨fun _ _ h => False.elim h,or_dependent_C⟩
theorem one_context_not_global_independence :
    IndependentOn orLaw (fun _ b => b = true) ∧ DependentC orLaw := by
  refine ⟨?_,or_dependent_C⟩; intro w b h; subst b; rfl

def RedundantAt (f : Law W) (w : W) :=
  f w true true = true ∧ f w false true = true ∧
    f w true false = true ∧ f w false false = false
def JointChange (f : Law W) (w : W) :=
  f w true true ≠ f w false false

theorem redundant_joint_change {f : Law W} {w : W} (h : RedundantAt f w) : JointChange f w := by
  unfold JointChange; rw [h.1,h.2.2.2]; decide

theorem redundant_no_single_removal {f : Law W} {w : W} (h : RedundantAt f w) :
    f w true true = f w false true ∧ f w true true = f w true false :=
  ⟨h.1.trans h.2.1.symm,h.1.trans h.2.2.1.symm⟩

theorem redundant_depends_both {f : Law W} {w : W} (h : RedundantAt f w) :
    DependentC f ∧ ¬ IndependentB f := by
  constructor
  · exact positive_dependent (w := w) (b := false) ⟨h.2.2.2,h.2.2.1⟩
  · intro i
    have bad : false = true := h.2.2.2.symm.trans ((i w false).trans h.2.1)
    cases bad

theorem or_redundant : RedundantAt orLaw () := ⟨rfl,rfl,rfl,rfl⟩
theorem single_removal_not_global_independence :
    orLaw () true true = orLaw () false true ∧
    orLaw () true true = orLaw () true false ∧ JointChange orLaw () :=
  ⟨rfl,rfl,redundant_joint_change or_redundant⟩

theorem same_no_single_removal_diff_joint :
    orLaw () true true = fixedLaw () true true ∧
    orLaw () false true = fixedLaw () false true ∧
    orLaw () true false = fixedLaw () true false ∧
    orLaw () false false ≠ fixedLaw () false false := ⟨rfl,rfl,rfl,by decide⟩

def ObserveDiagonal (f : Law Unit) (b : Bool) := f () b b
theorem same_diagonal_C_B (b : Bool) : ObserveDiagonal cLaw b = ObserveDiagonal altLaw b := rfl
theorem different_dependence_C_B : DependentC cLaw ∧ IndependentC altLaw :=
  ⟨⟨(),false,by decide⟩,fun _ _ => rfl⟩

theorem diagonal_no_dependence_decoder :
    ¬ ∃ decode : (Bool → Bool) → Bool,
      (∀ f : Law Unit, DependentC f → decode (ObserveDiagonal f) = true) ∧
      (∀ f : Law Unit, IndependentC f → decode (ObserveDiagonal f) = false) := by
  rintro ⟨d,dep,ind⟩
  have eq : ObserveDiagonal cLaw = ObserveDiagonal altLaw := funext same_diagonal_C_B
  have e : true = false := (dep cLaw different_dependence_C_B.1).symm.trans
    ((congrArg d eq).trans (ind altLaw different_dependence_C_B.2))
  cases e

theorem off_diagonal_separates : cLaw () true false ≠ altLaw () true false := by decide

def RemovalProbe (f : Law Unit) : Bool × Bool × Bool :=
  (f () true true, f () false true, f () true false)

theorem single_probes_equal : RemovalProbe orLaw = RemovalProbe fixedLaw := rfl
theorem no_joint_decoder :
    ¬ ∃ d : Bool × Bool × Bool → Bool, ∀ f : Law Unit, d (RemovalProbe f) = f () false false := by
  rintro ⟨d,h⟩
  have e : orLaw () false false = fixedLaw () false false :=
    (h orLaw).symm.trans (h fixedLaw)
  cases e

def Grounded (c b : Bool) : Prop := c = true ∨ b = true
theorem grounded_iff_or (c b : Bool) : Grounded c b ↔ orLaw () c b = true := by
  unfold Grounded orLaw
  cases c <;> cases b <;> decide
theorem independent_roots_both : Grounded true true := Or.inl rfl
theorem remove_first_root : Grounded false true := Or.inr rfl
theorem remove_second_root : Grounded true false := Or.inl rfl
theorem remove_both_roots : ¬ Grounded false false := by unfold Grounded; decide

def GroundedAnd (c b : Bool) : Prop := c = true ∧ b = true
theorem joint_support_iff_and (c b : Bool) : GroundedAnd c b ↔ andLaw () c b = true := by
  unfold GroundedAnd andLaw
  cases c <;> cases b <;> decide
theorem joint_support_first_not_enough : ¬ GroundedAnd true false := by unfold GroundedAnd; decide
theorem joint_support_second_not_enough : ¬ GroundedAnd false true := by unfold GroundedAnd; decide

def MaybeRead (o : Option Bool) (b : Bool) := o = none ∨ o = some b
theorem missing_compatible_both : MaybeRead none true ∧ MaybeRead none false :=
  ⟨Or.inl rfl,Or.inl rfl⟩
theorem missing_not_negative : (none : Option Bool) ≠ some false := by decide
theorem negative_read_not_missing : (some false : Option Bool) ≠ none := by decide

def zeroLaw : Law Unit := fun _ _ _ => false
def pointLaw (x y : Bool) : Law Unit := fun _ c b => (c == x) && (b == y)
def AgreeAt (O : Bool → Bool → Prop) (f g : Law Unit) :=
  ∀ c b, O c b → f () c b = g () c b
def IdentifiesC (O : Bool → Bool → Prop) :=
  ∀ f g : Law Unit, AgreeAt O f g → (IndependentC f ↔ IndependentC g)

theorem zero_independent : IndependentC zeroLaw := fun _ _ => rfl
theorem point_dependent (x y : Bool) : DependentC (pointLaw x y) := by
  refine ⟨(),y,?_⟩
  cases x <;> cases y <;> decide

theorem point_agrees_away {O : Bool → Bool → Prop} {x y : Bool} (h : ¬ O x y) :
    AgreeAt O zeroLaw (pointLaw x y) := by
  intro c b hb
  cases c <;> cases b <;> cases x <;> cases y <;> first | rfl | exact False.elim (h hb)

theorem missing_corner_no_identification {O : Bool → Bool → Prop} {x y : Bool} (h : ¬ O x y) :
    ¬ IdentifiesC O := by
  intro i
  have e := (i zeroLaw (pointLaw x y) (point_agrees_away h)).mp zero_independent
  exact independence_no_dependence e (point_dependent x y)

theorem all_corners_identify {O : Bool → Bool → Prop} (h : ∀ c b, O c b) :
    IdentifiesC O := by
  intro f g e
  constructor
  · intro i w b; cases w
    exact (e false b (h false b)).symm.trans ((i () b).trans (e true b (h true b)))
  · intro i w b; cases w
    exact (e false b (h false b)).trans ((i () b).trans (e true b (h true b)).symm)

theorem identifies_iff_all_corners {O : Bool → Bool → Prop} :
    IdentifiesC O ↔ ∀ c b, O c b := by
  constructor
  · intro i c b
    apply Classical.byContradiction
    intro h
    exact missing_corner_no_identification h i
  · exact all_corners_identify

def AllowedAssignments (c b : Bool) : Prop := c = true ∨ b = true
theorem single_withdrawals_allowed_joint_not :
    AllowedAssignments true true ∧ AllowedAssignments false true ∧
    AllowedAssignments true false ∧ ¬ AllowedAssignments false false := by
  unfold AllowedAssignments; decide

theorem allowed_probes_not_identify :
    ¬ IdentifiesC AllowedAssignments :=
  missing_corner_no_identification single_withdrawals_allowed_joint_not.2.2.2

theorem demonstrated_support_not_necessarily_effect :
    Grounded true true ∧ IndependentC altLaw := ⟨independent_roots_both,fun _ _ => rfl⟩

theorem no_fruit_does_not_imply_dependency :
    NecessaryC zeroLaw ∧ IndependentC zeroLaw ∧ ¬ Fruit zeroLaw := by
  refine ⟨fun _ _ => rfl,zero_independent,?_⟩
  rintro ⟨w,c,b,h⟩; cases h

def emptyLaw : Law Empty := fun w => nomatch w
theorem empty_context_vacuous :
    IndependentC emptyLaw ∧ NecessaryC emptyLaw ∧ SufficientC emptyLaw ∧ ¬ Fruit emptyLaw := by
  refine ⟨?_,?_,?_,?_⟩
  · intro w; cases w
  · intro w; cases w
  · intro w; cases w
  · rintro ⟨w,_,_,_⟩; cases w

def byContext : Law Bool := fun w _ _ => w
theorem context_dependence_remains :
    IndependentC byContext ∧ IndependentB byContext ∧
    byContext false true true ≠ byContext true true true :=
  ⟨fun _ _ => rfl,fun _ _ => rfl,by decide⟩

def PairAllowed (A : W → Bool → Bool → Prop) (w : W) (b : Bool) :=
  A w false b ∧ A w true b
theorem every_allowed_pair_agrees_for_or :
    IndependentOn orLaw (PairAllowed (fun _ c b => AllowedAssignments c b)) := by
  intro w b p
  cases b
  · exact False.elim (by have h := p.1; unfold AllowedAssignments at h; rcases h with h|h <;> cases h)
  · rfl

inductive FruitKind where
  | pleasant | unpleasant
  deriving DecidableEq
def existence (v : Option FruitKind) : Bool := v.isSome
theorem negative_fruit_exists : existence (some FruitKind.unpleasant) = true := rfl
theorem no_fruit_not_negative : (none : Option FruitKind) ≠ some FruitKind.unpleasant := by decide
theorem same_existence_not_same_fruit :
    existence (some FruitKind.pleasant) = existence (some FruitKind.unpleasant) ∧
    some FruitKind.pleasant ≠ some FruitKind.unpleasant := ⟨rfl,by decide⟩
def evaluation (c : Bool) (_ : FruitKind) : Option Bool := if c then some true else none
theorem identical_fruit_different_evaluation :
    evaluation true FruitKind.pleasant ≠ evaluation false FruitKind.pleasant := by decide

end Madhyamaka.Ch24V34

#print axioms Madhyamaka.Ch24V34.independence_no_dependence
#print axioms Madhyamaka.Ch24V34.no_dependence_independence
#print axioms Madhyamaka.Ch24V34.dependence_iff_not_independence
#print axioms Madhyamaka.Ch24V34.independent_fruit_without_C
#print axioms Madhyamaka.Ch24V34.necessary_no_without
#print axioms Madhyamaka.Ch24V34.no_without_necessary
#print axioms Madhyamaka.Ch24V34.necessary_iff_no_without
#print axioms Madhyamaka.Ch24V34.independent_necessary_no_fruit
#print axioms Madhyamaka.Ch24V34.fruit_necessary_depends
#print axioms Madhyamaka.Ch24V34.without_not_necessary
#print axioms Madhyamaka.Ch24V34.positive_dependent
#print axioms Madhyamaka.Ch24V34.negative_dependent
#print axioms Madhyamaka.Ch24V34.dependent_has_contrast
#print axioms Madhyamaka.Ch24V34.monotone_no_negative
#print axioms Madhyamaka.Ch24V34.monotone_dependence_positive
#print axioms Madhyamaka.Ch24V34.necessity_monotone
#print axioms Madhyamaka.Ch24V34.sufficiency_monotone
#print axioms Madhyamaka.Ch24V34.both_independent_constant
#print axioms Madhyamaka.Ch24V34.restriction_inherits_independence
#print axioms Madhyamaka.Ch24V34.scoped_no_contrast
#print axioms Madhyamaka.Ch24V34.scope_shrink
#print axioms Madhyamaka.Ch24V34.scoped_depends_global
#print axioms Madhyamaka.Ch24V34.or_without_C
#print axioms Madhyamaka.Ch24V34.or_dependent_C
#print axioms Madhyamaka.Ch24V34.without_not_independent
#print axioms Madhyamaka.Ch24V34.or_sufficient_C
#print axioms Madhyamaka.Ch24V34.or_not_necessary_C
#print axioms Madhyamaka.Ch24V34.and_necessary_C
#print axioms Madhyamaka.Ch24V34.and_not_sufficient_C
#print axioms Madhyamaka.Ch24V34.and_dependent_C
#print axioms Madhyamaka.Ch24V34.and_positive_only_context
#print axioms Madhyamaka.Ch24V34.xor_both_directions
#print axioms Madhyamaka.Ch24V34.xor_not_monotone
#print axioms Madhyamaka.Ch24V34.independent_C_not_independent_B
#print axioms Madhyamaka.Ch24V34.empty_scope_vacuity
#print axioms Madhyamaka.Ch24V34.one_context_not_global_independence
#print axioms Madhyamaka.Ch24V34.redundant_joint_change
#print axioms Madhyamaka.Ch24V34.redundant_no_single_removal
#print axioms Madhyamaka.Ch24V34.redundant_depends_both
#print axioms Madhyamaka.Ch24V34.or_redundant
#print axioms Madhyamaka.Ch24V34.single_removal_not_global_independence
#print axioms Madhyamaka.Ch24V34.same_no_single_removal_diff_joint
#print axioms Madhyamaka.Ch24V34.same_diagonal_C_B
#print axioms Madhyamaka.Ch24V34.different_dependence_C_B
#print axioms Madhyamaka.Ch24V34.diagonal_no_dependence_decoder
#print axioms Madhyamaka.Ch24V34.off_diagonal_separates
#print axioms Madhyamaka.Ch24V34.single_probes_equal
#print axioms Madhyamaka.Ch24V34.no_joint_decoder
#print axioms Madhyamaka.Ch24V34.grounded_iff_or
#print axioms Madhyamaka.Ch24V34.independent_roots_both
#print axioms Madhyamaka.Ch24V34.remove_first_root
#print axioms Madhyamaka.Ch24V34.remove_second_root
#print axioms Madhyamaka.Ch24V34.remove_both_roots
#print axioms Madhyamaka.Ch24V34.joint_support_iff_and
#print axioms Madhyamaka.Ch24V34.joint_support_first_not_enough
#print axioms Madhyamaka.Ch24V34.joint_support_second_not_enough
#print axioms Madhyamaka.Ch24V34.missing_compatible_both
#print axioms Madhyamaka.Ch24V34.missing_not_negative
#print axioms Madhyamaka.Ch24V34.negative_read_not_missing
#print axioms Madhyamaka.Ch24V34.zero_independent
#print axioms Madhyamaka.Ch24V34.point_dependent
#print axioms Madhyamaka.Ch24V34.point_agrees_away
#print axioms Madhyamaka.Ch24V34.missing_corner_no_identification
#print axioms Madhyamaka.Ch24V34.all_corners_identify
#print axioms Madhyamaka.Ch24V34.identifies_iff_all_corners
#print axioms Madhyamaka.Ch24V34.single_withdrawals_allowed_joint_not
#print axioms Madhyamaka.Ch24V34.allowed_probes_not_identify
#print axioms Madhyamaka.Ch24V34.demonstrated_support_not_necessarily_effect
#print axioms Madhyamaka.Ch24V34.no_fruit_does_not_imply_dependency
#print axioms Madhyamaka.Ch24V34.empty_context_vacuous
#print axioms Madhyamaka.Ch24V34.context_dependence_remains
#print axioms Madhyamaka.Ch24V34.every_allowed_pair_agrees_for_or
#print axioms Madhyamaka.Ch24V34.negative_fruit_exists
#print axioms Madhyamaka.Ch24V34.no_fruit_not_negative
#print axioms Madhyamaka.Ch24V34.same_existence_not_same_fruit
#print axioms Madhyamaka.Ch24V34.identical_fruit_different_evaluation
