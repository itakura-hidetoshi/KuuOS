import KUOS.Architecture.QiC60KanV7_228

/-! Relative cube contraction, all prism extensions and local coefficient classification.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7229
open KUOS.Architecture.QiC60KanV7228
open KUOS.Architecture.QiC60KanV7227
open KUOS.Architecture.QiC60KanV7226
open KUOS.Architecture.QiC60KanV7225
open KUOS.Architecture.QiC60KanV7224
open KUOS.Architecture.QiC60KanV7223
open KUOS.Architecture.QiC60KanV7222
open KUOS.Architecture.QiC60KanV7221
open KUOS.Architecture.QiC60KanV7220
open KUOS.Architecture.QiC60KanV7139
open KUOS.Architecture.QiC60KanV7219
open KUOS.Architecture.QiC60KanV7218
open KUOS.Architecture.QiC60KanV7217Skeletal
open KUOS.Architecture.QiC60KanV7216
open KUOS.Architecture.QiC60KanV7215
open KUOS.Architecture.QiC60KanV7214
open KUOS.Architecture.QiC60KanV7213
open KUOS.Architecture.QiC60KanV7212
open KUOS.Architecture.QiC60KanV7211
open KUOS.Architecture.QiC60KanV7210
open KUOS.Architecture.QiC60KanV7209
open KUOS.Architecture.QiC60KanV7208
open KUOS.Architecture.QiC60KanV7207
open KUOS.Architecture.QiC60KanV7206
open KUOS.Architecture.QiC60KanV7205
open KUOS.Architecture.QiC60KanV7143
open KUOS.Architecture.QiC60KanV7138
open KUOS.Architecture.QiC60KanV7137
open KUOS.Architecture.QiC60KanV7136
open KUOS.Architecture.QiC60KanV7135
open KUOS.Architecture.QiC60KanV7123
open KUOS.Architecture.QiC60KanV7134
open KUOS.Architecture.QiC60KanV7133
open KUOS.Architecture.QiC60KanV7132
open KUOS.Architecture.QiC60KanV7131
open KUOS.Architecture.QiC60KanV7130
open KUOS.Architecture.QiC60KanV7129
open KUOS.Architecture.QiC60KanV7128
open KUOS.Architecture.QiC60KanV7126
open KUOS.Architecture.QiC60KanV7124
open KUOS.Architecture.QiC60SharedEdgeV7120
open CategoryTheory Simplicial SSet Opposite Topology unitInterval
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 16384
set_option maxHeartbeats 2400000
noncomputable section


open CategoryTheory.MonoidalCategory CategoryTheory.Limits
local notation "N₆" => selectedV7120Nerve
local notation "X₀" => SSet.toTop.obj N₆
local notation "Y₇" => sing211 N₆
local notation "o₀" => selectedV7128Base

/- The cubical contraction of v7.206 predates the comparison surjectivity
   which uses it. No realization comparison is needed as a premise. -/
theorem selectedV7229Higher : basedVanish228 :=
  fun m => selectedV7206Higher (n := m+3) (by omega)

variable {n : ℕ}

theorem selectedV7229Kill (P : Layer217 scheme217 (n+3)) (y : Y₇ _⦋n+3⦌) :
    origin228 (test228 P y) = obstruction228 (test228 P y) := by
  have h : Subsingleton (HomotopyGroup.Pi (n+3) X₀ (test228 P y pin228)) := by
    rw [selectedV7228Pole]
    exact selectedV7229Higher n
  exact h.elim _ _

theorem selectedV7229Accept (P : Layer217 scheme217 (n+3)) (y : Y₇ _⦋n+3⦌) :
    accepts228 P y :=
  selectedV7228Local P y (selectedV7229Kill P y)

theorem selectedV7229Null (P : Layer217 scheme217 (n+3)) (y : Y₇ _⦋n+3⦌) :
    nullRadial227 (n+3) (shell228 P y) :=
  (selectedV7228Accept P y).mp (selectedV7229Accept P y)

theorem selectedV7229Fill (P : Layer217 scheme217 (n+3)) (y : Y₇ _⦋n+3⦌) :
    ∃ F : C(PrismRadial227 (n+3),X₀), ∀ p : ShellRadial227 (n+3), F p.val = shell228 P y p :=
  (selectedV7227RadialCone _ _).mp (selectedV7229Null P y)

theorem selectedV7229Clear (m : ℕ) : clear228 m :=
  fun P y => selectedV7229Null P y.val

theorem selectedV7229Next (P : Layer217 scheme217 (n+3)) :
    ∃ M : Layer217 scheme217 (n+4), ∀ {m} (u : Y₇ _⦋m⦌) (a : rank217 u < n+3),
      M.val u (Nat.lt_succ_of_lt a) = P.val u a :=
  selectedV7228Next (selectedV7229Clear n) P

theorem selectedV7229Extension : extension217 :=
  selectedV7228Extension.mpr selectedV7229Clear

theorem selectedV7229Faces (m : ℕ) : faces217 scheme217 m :=
  selectedV7229Extension m

theorem selectedV7229Right : right214 decoder215 :=
  (selectedV7228Full selectedV7229Clear).1

theorem selectedV7229Kernel : Subsingleton zeroFibre215 :=
  selectedV7215Kernel.mp selectedV7229Right

variable {A : SSet.{0}} {f : A ⟶ bar207}

theorem selectedV7229RD (x : topClass214 f) :
    compare214 f (read214 decoder215 f x) = x :=
  (selectedV7214Right decoder215).mp selectedV7229Right A f x

theorem selectedV7229DR (x : Quot (rel210 (f := f))) :
    read214 decoder215 f (compare214 f x) = x :=
  (selectedV7214Left decoder215).mp selectedV7215Left A f x

theorem selectedV7229Compare (p : A ⟶ bar207) : Function.Bijective (compare214 p) :=
  selectedV7215Right.mp selectedV7229Right A p

theorem selectedV7229Restore (u : TopLift214 f) :
    hom214 (realize214 (restore214 decoder215 u)) u :=
  (selectedV7214Actual _ _).mp (selectedV7229RD (Quot.mk path214 u))

theorem selectedV7229Exist (p : A ⟶ bar207) :
    Nonempty (TopLift214 p) ↔ Nonempty (Lift210 p) :=
  ⟨fun ⟨u⟩ => ⟨restore214 decoder215 u⟩,fun ⟨s⟩ => ⟨realize214 s⟩⟩

theorem selectedV7229Classify (s : Lift210 f) :
    Function.Bijective (invariant214 decoder215 s) :=
  selectedV7214Classification _ selectedV7215Left selectedV7229Right s

theorem selectedV7229Reconstruct (s : Lift210 f) (x : topClass214 f) :
    embed215 s (invariant214 decoder215 s x) = x :=
  (selectedV7215ProjectClass s x).trans (selectedV7229RD x)

theorem selectedV7229Detect (s : Lift210 f) (u v : TopLift214 f) :
    hom214 u v ↔ invariant214 decoder215 s (Quot.mk path214 u) =
      invariant214 decoder215 s (Quot.mk path214 v) :=
  (selectedV7214Actual u v).symm.trans (selectedV7229Classify s).1.eq_iff.symm

/- A change of the reference lift translates coordinates. The difference
   of two classes and the translation action need no preferred lift. -/
def diff229 (x y : topClass214 f) : H210 f :=
  invariant214 decoder215 (restore214 decoder215 (Quot.out x)) y -
    invariant214 decoder215 (restore214 decoder215 (Quot.out x)) x

theorem selectedV7229Diff (s : Lift210 f) (x y : topClass214 f) :
    diff229 x y = invariant214 decoder215 s y - invariant214 decoder215 s x := by
  unfold diff229
  rw [selectedV7215Origin _ s y,selectedV7215Origin _ s x,add_sub_add_left_eq_sub]

theorem selectedV7229Cocycle (x y z : topClass214 f) :
    diff229 x y + diff229 y z = diff229 x z := by
  let s := restore214 decoder215 (Quot.out x)
  rw [selectedV7229Diff s,selectedV7229Diff s y,selectedV7229Diff s x z]
  abel

theorem selectedV7229Zero (x y : topClass214 f) : diff229 x y = 0 ↔ x = y := by
  let s := restore214 decoder215 (Quot.out x)
  rw [selectedV7229Diff s,sub_eq_zero,(selectedV7229Classify s).1.eq_iff,eq_comm]

theorem selectedV7229Hom (u v : TopLift214 f) :
    diff229 (Quot.mk path214 u) (Quot.mk path214 v) = 0 ↔ hom214 u v :=
  (selectedV7229Zero _ _).trans (selectedV7214Actual u v)

theorem selectedV7229Unique (x : topClass214 f) (z : H210 f) :
    ∃! y, diff229 x y = z := by
  let s := restore214 decoder215 (Quot.out x)
  refine ⟨embed215 s (z + invariant214 decoder215 s x),?_,?_⟩
  · change diff229 x (embed215 s (z + invariant214 decoder215 s x)) = z
    rw [selectedV7229Diff s,selectedV7215Split s,add_sub_cancel_right]
  intro y h
  rw [selectedV7229Diff s,sub_eq_iff_eq_add] at h
  apply (selectedV7229Classify s).1
  rw [selectedV7215Split s,h]

def shift229 (x : topClass214 f) (z : H210 f) : topClass214 f :=
  (selectedV7229Unique x z).exists.choose

theorem selectedV7229Shift (x : topClass214 f) (z : H210 f) :
    diff229 x (shift229 x z) = z :=
  (selectedV7229Unique x z).exists.choose_spec

theorem selectedV7229Free (x : topClass214 f) (a b : H210 f) :
    shift229 x a = shift229 x b ↔ a = b := by
  constructor
  · intro e
    exact (selectedV7229Shift x a).symm.trans
      ((congrArg (diff229 x) e).trans (selectedV7229Shift x b))
  exact congrArg (shift229 x)

theorem selectedV7229Transitive (x y : topClass214 f) :
    shift229 x (diff229 x y) = y :=
  (selectedV7229Unique x _).unique (selectedV7229Shift _ _) rfl

theorem selectedV7229Identity (x : topClass214 f) : shift229 x 0 = x :=
  (selectedV7229Zero _ _).mp (selectedV7229Shift x 0) |>.symm

theorem selectedV7229Action (x : topClass214 f) (a b : H210 f) :
    shift229 (shift229 x a) b = shift229 x (a+b) := by
  apply (selectedV7229Unique x (a+b)).unique _ (selectedV7229Shift _ _)
  rw [← selectedV7229Cocycle x (shift229 x a),selectedV7229Shift,selectedV7229Shift]


/- Existence is a separate obstruction problem. The classification set
   may be empty, even though its difference group always contains zero. -/
theorem selectedV7229Test (p : A ⟶ bar207) :
    Nonempty (TopLift214 p) ↔ ∃ b, realTest210 p b := by
  rw [selectedV7229Exist,selectedV7210BocksteinLift]
  exact ⟨fun ⟨s⟩ => ⟨s.val,s.property⟩,fun ⟨s,e⟩ => ⟨⟨s,e⟩⟩⟩

theorem selectedV7229Empty (p : A ⟶ bar207) :
    IsEmpty (topClass214 p) ↔ ¬ ∃ b, realTest210 p b := by
  rw [← selectedV7229Test]
  constructor
  · exact fun h ⟨u⟩ => h.false (Quot.mk path214 u)
  intro h
  exact ⟨fun x => h ⟨Quot.out x⟩⟩

theorem selectedV7229NoSection :
    IsEmpty (topClass214 (𝟙 bar207)) :=
  (selectedV7229Empty _).mpr selectedV7210Obstruction

def coordinates229 (x : topClass214 f) : topClass214 f ≃ H210 f where
  toFun := diff229 x
  invFun := shift229 x
  left_inv := selectedV7229Transitive x
  right_inv := selectedV7229Shift x

theorem selectedV7229Dichotomy (p : A ⟶ bar207) :
    (¬ ∃ b, realTest210 p b) ∧ IsEmpty (topClass214 p) ∨
    (∃ b, realTest210 p b) ∧ Nonempty (topClass214 p ≃ H210 p) := by
  by_cases h : ∃ b, realTest210 p b
  · obtain ⟨u⟩ := (selectedV7229Test p).mpr h
    exact Or.inr ⟨h,⟨coordinates229 (Quot.mk path214 u)⟩⟩
  exact Or.inl ⟨h,(selectedV7229Empty p).mpr h⟩

theorem selectedV7229Solvable (p : A ⟶ bar207) :
    Nonempty (topClass214 p ≃ H210 p) ↔ ∃ b, realTest210 p b := by
  refine ⟨fun ⟨e⟩ => (selectedV7229Test p).mp ⟨Quot.out (e.symm 0)⟩,?_⟩
  intro h
  obtain ⟨u⟩ := (selectedV7229Test p).mpr h
  exact ⟨coordinates229 (Quot.mk path214 u)⟩

#print axioms selectedV7229Higher
#print axioms selectedV7229Kill
#print axioms selectedV7229Accept
#print axioms selectedV7229Null
#print axioms selectedV7229Fill
#print axioms selectedV7229Clear
#print axioms selectedV7229Next
#print axioms selectedV7229Extension
#print axioms selectedV7229Faces
#print axioms selectedV7229Right
#print axioms selectedV7229Kernel
#print axioms selectedV7229RD
#print axioms selectedV7229DR
#print axioms selectedV7229Compare
#print axioms selectedV7229Restore
#print axioms selectedV7229Exist
#print axioms selectedV7229Classify
#print axioms selectedV7229Reconstruct
#print axioms selectedV7229Detect
#print axioms selectedV7229Diff
#print axioms selectedV7229Cocycle
#print axioms selectedV7229Zero
#print axioms selectedV7229Hom
#print axioms selectedV7229Unique
#print axioms selectedV7229Shift
#print axioms selectedV7229Free
#print axioms selectedV7229Transitive
#print axioms selectedV7229Identity
#print axioms selectedV7229Action
#print axioms selectedV7229Test
#print axioms selectedV7229Empty
#print axioms selectedV7229NoSection
#print axioms selectedV7229Dichotomy
#print axioms selectedV7229Solvable
end
end KUOS.Architecture.QiC60KanV7229
