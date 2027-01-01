import KUOS.Architecture.QiC60KanV7_259

/-! Cover changes, deck ambiguity and continuous descent.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7260
open KUOS.Architecture.QiC60KanV7259
open KUOS.Architecture.QiC60KanV7258
open KUOS.Architecture.QiC60KanV7257
open KUOS.Architecture.QiC60KanV7256
open KUOS.Architecture.QiC60KanV7255
open KUOS.Architecture.QiC60KanV7254
open KUOS.Architecture.QiC60KanV7253
open KUOS.Architecture.QiC60KanV7252
open KUOS.Architecture.QiC60KanV7251
open KUOS.Architecture.QiC60KanV7250
open KUOS.Architecture.QiC60KanV7249
open KUOS.Architecture.QiC60KanV7248
open KUOS.Architecture.QiC60KanV7247
open KUOS.Architecture.QiC60KanV7246
open KUOS.Architecture.QiC60KanV7245
open KUOS.Architecture.QiC60KanV7244
open KUOS.Architecture.QiC60KanV7242
open KUOS.Architecture.QiC60KanV7236
open KUOS.Architecture.QiC60KanV7231
open KUOS.Architecture.QiC60KanV7227
open CategoryTheory
set_option autoImplicit false
set_option maxHeartbeats 3200000
noncomputable section

open KUOS.Architecture.QiC60KanV7243 KUOS.Architecture.QiC60KanV7233
open KUOS.Architecture.QiC60KanV7238 KUOS.Architecture.QiC60KanV7230
local notation "U" => target231
local notation "D" => (fun n : ℕ => _root_.stdSimplex ℝ (Fin (n+1)))
variable {n : ℕ}


local notation "B" => basis231 (X := U)
local notation "d" => boundary236 U
variable {m p q : ℕ} {k : ℤ}

section Covers
open KUOS.Architecture.QiC60SharedEdgeV7120
local notation "X₀" => SSet.toTop.obj selectedV7120Nerve
structure Cover260 where
  J : Type
  sets : J → Set X₀
  op : ∀ j, IsOpen (sets j)
  covers : ∀ x, ∃ j, x ∈ sets j

def small260 (V : Cover260) (k : ℤ) := tower258 (cover259 V.sets) k
def target260 (k : ℤ) := image250 (double250 k)
def global260 (V : Cover260) (k : ℤ) (r : ℕ) (i : ℤ) :
    Page245 (small260 V k) r i ≃+ Page245 (target260 k) r i :=
  (selectedV7259Global V.sets V.op V.covers k r).choose i

theorem selectedV7260Global (V : Cover260) (k : ℤ) (r : ℕ) (i : ℤ)
    (x : Page245 (small260 V k) r i) :
    pageD245 (target260 k) r i (global260 V k r i x) =
      global260 V k r (i+r+1) (pageD245 (small260 V k) r i x) :=
  (selectedV7259Global V.sets V.op V.covers k r).choose_spec i x

variable (V W T : Cover260) (r : ℕ) (i : ℤ)
def change260 (k : ℤ) : Page245 (small260 V k) r i ≃+ Page245 (small260 W k) r i :=
  (global260 V k r i).trans (global260 W k r i).symm

theorem selectedV7260Unique (x : Page245 (small260 V k) r i)
    (y : Page245 (small260 W k) r i) :
    change260 V W r i k x = y ↔ global260 V k r i x = global260 W k r i y := by
  rw [← (global260 W k r i).injective.eq_iff]
  simp only [change260,AddEquiv.trans_apply,AddEquiv.apply_symm_apply]

theorem selectedV7260Cocycle (x : Page245 (small260 V k) r i) :
    change260 W T r i k (change260 V W r i k x) = change260 V T r i k x := by
  simp only [change260,AddEquiv.trans_apply,AddEquiv.apply_symm_apply]

theorem selectedV7260Identity (x : Page245 (small260 V k) r i) :
    change260 V V r i k x = x := by
  simp only [change260,AddEquiv.trans_apply,AddEquiv.symm_apply_apply]

theorem selectedV7260Differential (x : Page245 (small260 V k) r i) :
    pageD245 (small260 W k) r i (change260 V W r i k x) =
      change260 V W r (i+r+1) k (pageD245 (small260 V k) r i x) := by
  apply (global260 W k r (i+r+1)).injective
  rw [← selectedV7260Global]
  simp only [change260,AddEquiv.trans_apply,AddEquiv.apply_symm_apply,selectedV7260Global]

theorem selectedV7260Glue (x : ∀ V : Cover260, Page245 (small260 V k) r i)
    (e : ∀ W, change260 V W r i k (x V) = x W) :
    ∃! z : Page245 (target260 k) r i, ∀ W, global260 W k r i (x W) = z := by
  refine ⟨global260 V k r i (x V),fun W => ?_,fun z h => (h V).symm⟩
  exact ((selectedV7260Unique V W r i _ _).mp (e W)).symm
end Covers

section Deck
def flip260 : Map259 :=
  ⟨ContinuousMap.id _,deck233.hom,fun _ => rfl,fun _ => rfl⟩

theorem selectedV7260Twist (A : signed247 n) : signPull259 flip260 A = -A := by
  apply Subtype.ext
  exact (selectedV7247Minus A.val).mp A.property.2

theorem selectedV7260Base (F : coc244 n) : base259 flip260 F = F := by
  apply Subtype.ext
  apply selectedV7231Ext
  intro s
  rw [base259,AddMonoidHom.comp_apply,push236,selectedV7231Basis]
  rfl

theorem selectedV7260Sign (A : signed247 n) :
    mixed259 flip260 (read258 (.twist A)) = -read258 (.twist A) := by
  rw [selectedV7259Mixed,atom259,selectedV7260Twist]
  have e := geometric257.scale (-1) (.twist A)
  change read257 (.twist ((-1:ℤ) • A)) = (-1:ℤ) • read257 (.twist A) at e
  rw [neg_one_zsmul,neg_one_zsmul] at e
  rw [read258,read258,e,map_neg]

theorem selectedV7260Ordinary (F : coc244 n) :
    mixed259 flip260 (read258 (.base F)) = read258 (.base F) := by
  rw [selectedV7259Mixed,atom259,selectedV7260Base]

theorem selectedV7260Pair (f : Map259) (A : signed247 p) (G : signed247 q) :
    mixed259 (compose259 flip260 f) (read258 (.twist A) * read258 (.twist G)) =
      mixed259 f (read258 (.twist A)) * mixed259 f (read258 (.twist G)) := by
  rw [selectedV7259Functor,map_mul,selectedV7260Sign,selectedV7260Sign,neg_mul_neg,map_mul]

theorem selectedV7260Ambiguity (A : signed247 n)
    (e : read258 (.twist A) ≠ -read258 (.twist A)) :
    flip260.bot = id259.bot ∧ mixed259 flip260 ≠ mixed259 id259 := by
  refine ⟨rfl,fun h => e ?_⟩
  rw [← selectedV7260Sign,h,selectedV7259MixedId]

theorem selectedV7260Counterexample :
    flip260.bot = id259.bot ∧ mixed259 flip260 ≠ mixed259 id259 := by
  apply selectedV7260Ambiguity c247
  intro h
  change read258 c251 = -read258 c251 at h
  have e := congrArg ring258 h
  rw [map_neg,read258,RingEquiv.apply_symm_apply] at e
  have z := congrArg norm257 e
  rw [map_neg,selectedV7257Read,selectedV7251C] at z
  have w := congrArg (fun t : Form248 => t.even.coeff 0) z
  change (1 : Polynomial ℤ).coeff 0 = (-(1 : Polynomial ℤ)).coeff 0 at w
  norm_num at w
end Deck

section Regions
def region260 (S : Set Real252) : Region259 := fun m b => chart252 m b ⁻¹' S
theorem selectedV7260Compatible (S : Set Real252) : compatible259 (region260 S) := by
  intro m b t n e u h a
  change chart252 n e u ∈ S
  rw [← h]
  exact a

theorem selectedV7260Neighborhood (S : Set Real252) (p : ℕ) :
    IsOpen S ∧ layer252 p ⊆ S ↔
      (∀ m b, IsOpen (region260 S m b)) ∧
      ∀ m b, ∃ ε : ℝ, 0 < ε ∧ tube258 p m b ε ⊆ region260 S m b := by
  have e := selectedV7259Unique (region260 S) S (fun _ _ => rfl)
  constructor
  · rintro ⟨o,h⟩
    refine ⟨o,(selectedV7259Neighborhood _ (selectedV7260Compatible S) o p).mp ?_⟩
    rwa [← e]
  rintro ⟨o,h⟩
  exact ⟨o,by rw [e]; exact (selectedV7259Neighborhood _ (selectedV7260Compatible S) o p).mpr h⟩

theorem selectedV7260Factor {Y : Type} [TopologicalSpace Y] (g : Cell256 → Y) :
    (∃! F : C(Real252,Y), ∀ x, F (read256 x) = g x) ↔
      (∀ x y, path257 (word256 x) (word256 y) → g x = g y) ∧
      ∀ m (e : Fin m → Bool), Continuous (fun t : D m => g ⟨m,e,t⟩) := by
  constructor
  · rintro ⟨F,h,_⟩
    constructor
    · intro x y e
      rw [← h,← h,(selectedV7257Nerve x y).mp e]
    intro m e
    have t : (fun x : D m => g ⟨m,e,x⟩) = F ∘ chart256 e :=
      funext fun x => (h ⟨m,e,x⟩).symm
    rw [t]
    exact F.continuous.comp (selectedV7252Continuous _ _)
  exact fun h => selectedV7258Descent g h.1 h.2
end Regions

section Trees
variable {Z : Type} [TopologicalSpace Z]
theorem selectedV7260Terminal (x : Tree254 Z n) :
    ∃! y, Relation.ReflTransGen Step255 x y ∧ ¬ ∃ z, Step255 y z := by
  have no (u : Tree254 Z n) : ¬ ∃ z, Step255 (flat255 u) z := by
    rintro ⟨z,h⟩
    have e := selectedV7255Decrease h
    exact Nat.not_lt_zero _ e
  refine ⟨flat255 x,⟨selectedV7255Normal x,no x⟩,?_⟩
  rintro y ⟨h,t⟩
  have e : flat255 x = flat255 y := by
    unfold flat255
    congr 1
    exact ContinuousMap.ext (congrFun (selectedV7255Path h))
  rw [e]
  have stop {u v : Tree254 Z n} (a : Relation.ReflTransGen Step255 u v)
      (b : ¬ ∃ w, Step255 u w) : u = v := by
    induction a with
    | refl => rfl
    | tail _ j ih =>
      have q := ih b
      subst_vars
      exact False.elim (b ⟨_,j⟩)
  exact stop (selectedV7255Normal y) t
end Trees

#print axioms selectedV7260Global
#print axioms selectedV7260Unique
#print axioms selectedV7260Cocycle
#print axioms selectedV7260Identity
#print axioms selectedV7260Differential
#print axioms selectedV7260Glue
#print axioms selectedV7260Twist
#print axioms selectedV7260Base
#print axioms selectedV7260Sign
#print axioms selectedV7260Ordinary
#print axioms selectedV7260Pair
#print axioms selectedV7260Ambiguity
#print axioms selectedV7260Counterexample
#print axioms selectedV7260Compatible
#print axioms selectedV7260Neighborhood
#print axioms selectedV7260Factor
#print axioms selectedV7260Terminal
end
end KUOS.Architecture.QiC60KanV7260
