import KUOS.Architecture.QiC60KanV7_127
import Mathlib.AlgebraicTopology.SimplicialSet.TopAdj
import Mathlib.AlgebraicTopology.FundamentalGroupoid.SimplyConnected
import Mathlib.Analysis.Convex.Contractible

/-! Based singular comparison in dimensions one and two.
The triangle is contracted in its domain. In dimension two we first
cone from vertex zero to the opposite face, obtaining a triangle of loops.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7128
open KUOS.Architecture.QiC60KanV7126
open KUOS.Architecture.QiC60KanV7125
open KUOS.Architecture.QiC60KanV7124
open KUOS.Architecture.QiC60SharedEdgeV7120
open CategoryTheory Simplicial SSet Opposite
open scoped unitInterval
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 16384
set_option maxHeartbeats 4000000
noncomputable section

local notation "V₈" => _root_.stdSimplex.vertex
local notation "M₈" => _root_.stdSimplex.map
local notation "J₈" => stdSimplexHomeomorphUnitInterval
local notation "δ₈" => SimplexCategory.δ

def selectedV7128Face {n : ℕ} (i : Fin (n+2)) :
    C(_root_.stdSimplex ℝ (Fin (n+1)), _root_.stdSimplex ℝ (Fin (n+2))) :=
  ⟨M₈ (δ₈ i),_root_.stdSimplex.continuous_map _⟩

local notation "D₈" => selectedV7128Face

theorem selectedV7128Vertex {n : ℕ} (i : Fin (n+2)) (j : Fin (n+1)) :
    D₈ i (V₈ j) = V₈ ((δ₈ i) j) :=
  _root_.stdSimplex.map_vertex _ _

def selectedV7128Side (i : Fin 3) :
    Path (V₈ ((δ₈ i) 0) : _root_.stdSimplex ℝ (Fin 3)) (V₈ ((δ₈ i) 1)) where
  toFun t := D₈ i ((J₈).symm t)
  continuous_toFun := (D₈ i).continuous.comp (J₈).symm.continuous
  source' := by
    rw [← stdSimplexHomeomorphUnitInterval_zero,Homeomorph.symm_apply_apply]
    exact selectedV7128Vertex _ _
  target' := by
    rw [← stdSimplexHomeomorphUnitInterval_one,Homeomorph.symm_apply_apply]
    exact selectedV7128Vertex _ _

local notation "S₈" => selectedV7128Side

def selectedV7128Class {Z : Type} [TopologicalSpace Z] {z : Z} (p : Path z z) :
    FundamentalGroup Z z :=
  (FundamentalGroup.fromPath (Path.Homotopic.Quotient.mk p))⁻¹

local notation "Q₈" => selectedV7128Class

theorem selectedV7128Triangle {Z : Type} [TopologicalSpace Z] {z : Z}
    (a : C(_root_.stdSimplex ℝ (Fin 3),Z)) (p q r : Path z z)
    (hp : ∀ t, a (S₈ 2 t) = p t) (hq : ∀ t, a (S₈ 0 t) = q t)
    (hr : ∀ t, a (S₈ 1 t) = r t) : Q₈ r = Q₈ p * Q₈ q := by
  letI : ContractibleSpace (_root_.stdSimplex ℝ (Fin 3)) :=
    (convex_stdSimplex ℝ (Fin 3)).contractibleSpace ⟨_,(_root_.stdSimplex.vertex (S := ℝ) (0 : Fin 3)).property⟩
  have e₀ : z = a (V₈ 0) := by
    have h := (hp 0).trans p.source
    rw [Path.source] at h
    exact h.symm
  have e₁ : z = a (V₈ 1) := by
    have h := (hp 1).trans p.target
    rw [Path.target] at h
    exact h.symm
  have e₂ : z = a (V₈ 2) := by
    have h := (hq 1).trans q.target
    rw [Path.target] at h
    exact h.symm
  have e := ((SimplyConnectedSpace.paths_homotopic (S₈ 1)
    ((S₈ 2).trans (S₈ 0))).map a).pathCast e₀ e₂
  have ep : ((S₈ 2).map a.continuous).cast e₀ e₁ = p := Path.ext (funext hp)
  have eq : ((S₈ 0).map a.continuous).cast e₁ e₂ = q := Path.ext (funext hq)
  have er : ((S₈ 1).map a.continuous).cast e₀ e₂ = r := Path.ext (funext hr)
  have et : (((S₈ 2).trans (S₈ 0)).map a.continuous).cast e₀ e₂ = p.trans q := by
    refine Eq.trans (congrArg (fun d : Path (a (V₈ 0)) (a (V₈ 2)) => d.cast e₀ e₂)
      (Path.map_trans (S₈ 2) (S₈ 0) a.continuous)) ?_
    exact congrArg₂ (fun f g : Path z z => f.trans g) ep eq
  have ht : r.Homotopic (p.trans q) := by
    rw [← er,← et]
    exact e
  unfold selectedV7128Class
  rw [← mul_inv_rev]
  apply congrArg Inv.inv
  change Path.Homotopic.Quotient.mk r = Path.Homotopic.Quotient.mk (p.trans q)
  exact Quotient.sound ht

section Singular
variable {X : TopCat.{0}} {x : (TopCat.toSSet.obj X) _⦋0⦌}

def selectedV7128Eval {n : ℕ} (a : Δ[n] ⟶ TopCat.toSSet.obj X) :
    C(_root_.stdSimplex ℝ (Fin (n+1)), X) :=
  TopCat.toSSetObjEquiv X _ (SSet.yonedaEquiv a)

local notation "E₈" => selectedV7128Eval
local notation "b₈" => TopCat.toSSetObj₀Equiv

theorem selectedV7128Restrict {n : ℕ} (a : Δ[n+1] ⟶ TopCat.toSSet.obj X)
    (i : Fin (n+2)) (t : _root_.stdSimplex ℝ (Fin (n+1))) :
    E₈ a (D₈ i t) = E₈ (SSet.stdSimplex.δ i ≫ a) t := by
  obtain ⟨y,rfl⟩ := (SSet.yonedaEquiv (X := TopCat.toSSet.obj X) (n := ⦋n+1⦌)).symm.surjective a
  unfold selectedV7128Eval
  rw [Equiv.apply_symm_apply]
  rfl

theorem selectedV7128Const {n : ℕ} (t : _root_.stdSimplex ℝ (Fin (n+1))) :
    E₈ (SSet.const (X := Δ[n]) x) t = b₈ x := by
  obtain ⟨y,rfl⟩ := (TopCat.toSSetObj₀Equiv (X := X)).symm.surjective x
  rfl

theorem selectedV7128Boundary {n : ℕ} (f : SSet.PtSimplex (TopCat.toSSet.obj X) (n+1) x)
    (i : Fin (n+2)) (t : _root_.stdSimplex ℝ (Fin (n+1))) : E₈ f.map (D₈ i t) = b₈ x := by
  rw [selectedV7128Restrict,SSet.PtSimplex.δ_map]
  exact selectedV7128Const _

def selectedV7128Path (f : SSet.PtSimplex (TopCat.toSSet.obj X) 1 x) :
    Path (b₈ x) (b₈ x) where
  toFun t := E₈ f.map ((J₈).symm t)
  continuous_toFun := (E₈ f.map).continuous.comp (J₈).symm.continuous
  source' := by
    rw [← stdSimplexHomeomorphUnitInterval_zero,Homeomorph.symm_apply_apply]
    have h := selectedV7128Boundary f 1 (V₈ 0)
    rw [selectedV7128Vertex] at h
    exact h
  target' := by
    rw [← stdSimplexHomeomorphUnitInterval_one,Homeomorph.symm_apply_apply]
    have h := selectedV7128Boundary f 0 (V₈ 0)
    rw [selectedV7128Vertex] at h
    exact h

local notation "P₈" => selectedV7128Path

def selectedV7128One (f : SSet.PtSimplex (TopCat.toSSet.obj X) 1 x) :
    HomotopyGroup.Pi 1 X (b₈ x) :=
  HomotopyGroup.pi1MulEquivFundamentalGroup.symm (Q₈ (P₈ f))

theorem selectedV7128MulOne (f g k : SSet.PtSimplex (TopCat.toSSet.obj X) 1 x)
    (h : Nonempty (SSet.PtSimplex.MulStruct f g k 0)) :
    selectedV7128One k = selectedV7128One f * selectedV7128One g := by
  obtain ⟨w⟩ := h
  have e := selectedV7128Triangle (E₈ w.map) (P₈ f) (P₈ g) (P₈ k)
  unfold selectedV7128One
  rw [← map_mul]
  refine congrArg HomotopyGroup.pi1MulEquivFundamentalGroup.symm ?_
  apply e
  · intro t
    rw [show S₈ 2 t = D₈ 2 ((J₈).symm t) from rfl,selectedV7128Restrict,
      show SSet.stdSimplex.δ 2 ≫ w.map = f.map from w.δ_succ_succ_map]
    rfl
  · intro t
    rw [show S₈ 0 t = D₈ 0 ((J₈).symm t) from rfl,selectedV7128Restrict,
      show SSet.stdSimplex.δ 0 ≫ w.map = g.map from w.δ_castSucc_castSucc_map]
    rfl
  · intro t
    rw [show S₈ 1 t = D₈ 1 ((J₈).symm t) from rfl,selectedV7128Restrict,
      show SSet.stdSimplex.δ 1 ≫ w.map = k.map from w.δ_succ_castSucc_map]
    rfl

theorem selectedV7128Rel (f g : SSet.PtSimplex (TopCat.toSSet.obj X) 1 x)
    (h : Nonempty (SSet.PtSimplex.RelStruct f g 1)) :
    selectedV7128One f = selectedV7128One g := by
  obtain ⟨w⟩ := h
  have e : Q₈ (P₈ f) = Q₈ (P₈ g) * Q₈ (Path.refl (b₈ x)) := by
    apply selectedV7128Triangle (E₈ w.map)
    · intro t
      rw [show S₈ 2 t = D₈ 2 ((J₈).symm t) from rfl,selectedV7128Restrict,
        show SSet.stdSimplex.δ 2 ≫ w.map = g.map from w.δ_succ_map]
      rfl
    · intro t
      rw [show S₈ 0 t = D₈ 0 ((J₈).symm t) from rfl,selectedV7128Restrict,
        w.δ_map_of_lt 0 (by decide)]
      exact selectedV7128Const _
    · intro t
      rw [show S₈ 1 t = D₈ 1 ((J₈).symm t) from rfl,selectedV7128Restrict,
        show SSet.stdSimplex.δ 1 ≫ w.map = f.map from w.δ_castSucc_map]
      rfl
  have r : Q₈ (Path.refl (b₈ x)) = 1 := by
    change (1 : FundamentalGroup X (b₈ x))⁻¹ = 1
    exact inv_one
  rw [r,mul_one] at e
  exact congrArg HomotopyGroup.pi1MulEquivFundamentalGroup.symm e

def selectedV7128Cone {n : ℕ} (y : _root_.stdSimplex ℝ (Fin (n+1))) (t : I) : _root_.stdSimplex ℝ (Fin (n+2)) :=
  ⟨(1-(t : ℝ)) • (_root_.stdSimplex.vertex (S := ℝ) (0 : Fin (n+2))).val + (t : ℝ) • (D₈ 0 y).val,
    convex_stdSimplex ℝ _ (_root_.stdSimplex.vertex (S := ℝ) (0 : Fin (n+2))).property (D₈ 0 y).property
      (sub_nonneg.mpr t.property.2) t.property.1 (sub_add_cancel _ _)⟩

local notation "R₈" => selectedV7128Cone

theorem selectedV7128Ends {n : ℕ} (y : _root_.stdSimplex ℝ (Fin (n+1))) :
    R₈ y 0 = V₈ 0 ∧ R₈ y 1 = D₈ 0 y := by
  constructor <;> apply Subtype.ext <;>
    simp only [selectedV7128Cone,show ((0 : I) : ℝ) = 0 from rfl,show ((1 : I) : ℝ) = 1 from rfl,sub_zero,
      one_smul,zero_smul,add_zero,sub_self,zero_add]

theorem selectedV7128Natural {n : ℕ} (i : Fin (n+2)) (y : _root_.stdSimplex ℝ (Fin (n+1))) (t : I) :
    R₈ (D₈ i y) t = D₈ i.succ (R₈ y t) := by
  have a : D₈ i.succ (V₈ 0) = V₈ 0 := by
    rw [selectedV7128Vertex]
    exact congrArg (fun j : Fin (n+3) => (V₈ j : _root_.stdSimplex ℝ (Fin (n+3)))) (Fin.succ_succAbove_zero i)
  have b : D₈ i.succ (D₈ 0 y) = D₈ 0 (D₈ i y) := by
    change M₈ (δ₈ i.succ) (M₈ (δ₈ (0 : Fin (n+2))) y) =
      M₈ (δ₈ (0 : Fin (n+3))) (M₈ (δ₈ i) y)
    rw [_root_.stdSimplex.map_comp_apply,_root_.stdSimplex.map_comp_apply]
    apply congrArg (fun g : Fin (n+1) → Fin (n+3) => M₈ g y)
    funext j
    change i.succ.succAbove ((0 : Fin (n+2)).succAbove j) =
      (0 : Fin (n+3)).succAbove (i.succAbove j)
    simp only [Fin.zero_succAbove,Fin.succ_succAbove_succ]
  apply Subtype.ext
  change (R₈ (D₈ i y) t).val =
    FunOnFinite.linearMap ℝ ℝ (δ₈ i.succ) (R₈ y t).val
  simp only [selectedV7128Cone,map_add,map_smul]
  exact congrArg₂ (fun v w : _root_.stdSimplex ℝ (Fin (n+3)) =>
    (1-(t : ℝ)) • v.val + (t : ℝ) • w.val) a.symm b.symm

local notation "ι₈" => Classical.arbitrary (Fin 2)
local notation "L₈" => { j : Fin 2 // j ≠ ι₈ }

def selectedV7128Index : L₈ :=
  ⟨if ι₈ = 0 then 1 else 0,by split <;> omega⟩

def selectedV7128Radial {n : ℕ} (a : Δ[n+1] ⟶ TopCat.toSSet.obj X)
    (h : E₈ a (V₈ 0) = b₈ x) (k : SSet.stdSimplex.δ 0 ≫ a = SSet.const x) :
    C(_root_.stdSimplex ℝ (Fin (n+1)),GenLoop L₈ X (b₈ x)) := by
  let B : C((_root_.stdSimplex ℝ (Fin (n+1))) × (L₈ → I), X) :=
    ⟨fun p => E₈ a (R₈ p.1 (p.2 selectedV7128Index)),by
      refine (E₈ a).continuous.comp (show Continuous (fun p : (_root_.stdSimplex ℝ (Fin (n+1))) × (L₈ → I) => R₈ p.1 (p.2 selectedV7128Index)) from ?_)
      unfold selectedV7128Cone
      apply Continuous.subtype_mk
      exact (continuous_const.sub (continuous_subtype_val.comp
        ((continuous_apply selectedV7128Index).comp continuous_snd)) |>.smul continuous_const).add
        ((continuous_subtype_val.comp ((continuous_apply selectedV7128Index).comp continuous_snd)).smul
          (continuous_subtype_val.comp ((D₈ 0).continuous.comp continuous_fst)))⟩
  have prop (y : _root_.stdSimplex ℝ (Fin (n+1))) : B.curry y ∈ GenLoop L₈ X (b₈ x) := by
    rintro t ⟨j,hj⟩
    have u : selectedV7128Index = j := by
      apply Subtype.ext
      have a₁ := selectedV7128Index.property
      have a₂ := j.property
      omega
    change E₈ a (R₈ y (t selectedV7128Index)) = b₈ x
    rw [u]
    rcases hj with e | e
    · rw [e,(selectedV7128Ends y).1,h]
    · rw [e,(selectedV7128Ends y).2,selectedV7128Restrict,k]
      exact selectedV7128Const _
  exact ⟨fun y => ⟨B.curry y,prop y⟩,Continuous.subtype_mk B.curry.continuous prop⟩

def selectedV7128Sweep (f : SSet.PtSimplex (TopCat.toSSet.obj X) 2 x) :
    C(_root_.stdSimplex ℝ (Fin 2),GenLoop L₈ X (b₈ x)) :=
  selectedV7128Radial f.map (by
    have e := selectedV7128Boundary f 1 (V₈ 0)
    rw [selectedV7128Vertex] at e
    exact e) (SSet.PtSimplex.δ_map f 0)

theorem selectedV7128Tip (f : SSet.PtSimplex (TopCat.toSSet.obj X) 2 x) (i : Fin 2) :
    selectedV7128Sweep f (D₈ i (V₈ 0)) = GenLoop.const := by
  apply GenLoop.ext
  intro t
  change E₈ f.map (R₈ (D₈ i (V₈ 0)) (t selectedV7128Index)) = b₈ x
  rw [selectedV7128Natural]
  exact selectedV7128Boundary f _ _

def selectedV7128Double (f : SSet.PtSimplex (TopCat.toSSet.obj X) 2 x) :
    Path (GenLoop.const : GenLoop L₈ X (b₈ x)) GenLoop.const where
  toFun t := selectedV7128Sweep f ((J₈).symm t)
  continuous_toFun := (selectedV7128Sweep f).continuous.comp (J₈).symm.continuous
  source' := by
    rw [← stdSimplexHomeomorphUnitInterval_zero,Homeomorph.symm_apply_apply]
    have h := selectedV7128Tip f 1
    rw [selectedV7128Vertex] at h
    exact h
  target' := by
    rw [← stdSimplexHomeomorphUnitInterval_one,Homeomorph.symm_apply_apply]
    have h := selectedV7128Tip f 0
    rw [selectedV7128Vertex] at h
    exact h

local notation "W₈" => selectedV7128Double

def selectedV7128Shift (z : X) :
    HomotopyGroup.Pi 2 X z ≃* FundamentalGroup (GenLoop L₈ X z) GenLoop.const :=
  (homotopyGroupEquivFundamentalGroup (X := X) (x := z) ι₈).mulEquiv

def selectedV7128Two (f : SSet.PtSimplex (TopCat.toSSet.obj X) 2 x) :
    Additive (HomotopyGroup.Pi 2 X (b₈ x)) :=
  Additive.ofMul ((selectedV7128Shift (X := X) (b₈ x)).symm (Q₈ (W₈ f)))

theorem selectedV7128MulTwo (f g k : SSet.PtSimplex (TopCat.toSSet.obj X) 2 x)
    (h : Nonempty (SSet.PtSimplex.MulStruct f g k 1)) :
    selectedV7128Two k = selectedV7128Two f + selectedV7128Two g := by
  obtain ⟨w⟩ := h
  have a : E₈ w.map (V₈ 0) = b₈ x := by
    have e : E₈ w.map (D₈ 1 (V₈ 0)) = b₈ x := by
      rw [selectedV7128Restrict,show SSet.stdSimplex.δ 1 ≫ w.map = g.map from w.δ_castSucc_castSucc_map]
      have v := selectedV7128Boundary g 1 (V₈ 0)
      rw [selectedV7128Vertex] at v
      exact v
    rw [selectedV7128Vertex] at e
    exact e
  let A := selectedV7128Radial w.map a (w.δ_map_of_lt 0 (by decide))
  have side (i : Fin 3) (v : SSet.PtSimplex (TopCat.toSSet.obj X) 2 x)
      (e : SSet.stdSimplex.δ i.succ ≫ w.map = v.map) (t : I) :
      A (S₈ i t) = W₈ v t := by
    apply GenLoop.ext
    intro y
    change E₈ w.map (R₈ (D₈ i ((J₈).symm t)) (y selectedV7128Index)) =
      E₈ v.map (R₈ ((J₈).symm t) (y selectedV7128Index))
    rw [selectedV7128Natural,selectedV7128Restrict,e]
  have e := selectedV7128Triangle A (W₈ f) (W₈ g) (W₈ k) (side 2 f w.δ_succ_succ_map)
    (side 0 g w.δ_castSucc_castSucc_map) (side 1 k w.δ_succ_castSucc_map)
  unfold selectedV7128Two
  rw [e,map_mul]
  rfl

end Singular

local notation "N₈" => selectedV7120Nerve
local notation "X₈" => SSet.toTop.obj N₈
local notation "U₈" => selectedV7124Unit

def selectedV7128Base : X₈ :=
  TopCat.toSSetObj₀Equiv ((sSetTopAdj.unit.app N₈).app _ (show N₈ _⦋0⦌ from selectedV7124Base 0))

local notation "o₈" => selectedV7128Base

def selectedV7128Parity (b : Bool) : HomotopyGroup.Pi 1 X₈ o₈ :=
  selectedV7128One (U₈ (selectedV7126Loop b))

theorem selectedV7128Reduce (f : SSet.PtSimplex N₈ 1 (show N₈ _⦋0⦌ from selectedV7124Base 0)) :
    selectedV7128Parity (selectedV7120Parity (selectedV7124Edge f)) =
      selectedV7128One (U₈ f) := by
  obtain ⟨r⟩ := (selectedV7124PiOne (selectedV7126Loop (selectedV7120Parity (selectedV7124Edge f))) f).mpr (selectedV7126Parity _)
  exact selectedV7128Rel _ _ (selectedV7124UnitRel r)

theorem selectedV7128Xor (b c : Bool) :
    selectedV7128Parity (xor b c) = selectedV7128Parity b * selectedV7128Parity c := by
  obtain ⟨r⟩ := (selectedV7124MulOne (selectedV7126Loop b) (selectedV7126Loop c)
    (selectedV7126Loop (xor b c))).mpr (by simp only [selectedV7126Parity])
  exact selectedV7128MulOne _ _ _ (selectedV7124UnitMul r)

theorem selectedV7128PiOne
    (sep : selectedV7128Parity false ≠ selectedV7128Parity true)
    (span : ∀ y, y = selectedV7128Parity false ∨ y = selectedV7128Parity true) :
    ∃ e : Bool ≃ HomotopyGroup.Pi 1 X₈ o₈, (∀ b c, e (xor b c) = e b * e c) ∧
      ∀ f : SSet.PtSimplex N₈ 1 (show N₈ _⦋0⦌ from selectedV7124Base 0), e (selectedV7120Parity (selectedV7124Edge f)) =
        (selectedV7128One (X := X₈) (x := (sSetTopAdj.unit.app N₈).app _ (show N₈ _⦋0⦌ from selectedV7124Base 0))) (U₈ f) := by
  refine selectedV7126PiOne o₈ (selectedV7128One (X := X₈) (x := (sSetTopAdj.unit.app N₈).app _ (show N₈ _⦋0⦌ from selectedV7124Base 0))) (selectedV7128Rel (X := X₈) (x := (sSetTopAdj.unit.app N₈).app _ (show N₈ _⦋0⦌ from selectedV7124Base 0))) (selectedV7128MulOne (X := X₈) (x := (sSetTopAdj.unit.app N₈).app _ (show N₈ _⦋0⦌ from selectedV7124Base 0))) ?_ ?_
  · intro f g h
    apply (selectedV7124PiOne f g).mpr
    rw [← selectedV7128Reduce,← selectedV7128Reduce] at h
    have inj : Function.Injective selectedV7128Parity := by
      intro a b e
      cases a <;> cases b
      · rfl
      · exact (sep e).elim
      · exact (sep e.symm).elim
      · rfl
    exact inj h
  · intro y
    rcases span y with h | h
    · exact ⟨selectedV7126Loop false,h.symm⟩
    · exact ⟨selectedV7126Loop true,h.symm⟩

def selectedV7128Integer : ℤ →+ Additive (HomotopyGroup.Pi 2 X₈ o₈) :=
  selectedV7125Compare (selectedV7128Two (X := X₈) (x := (sSetTopAdj.unit.app N₈).app _ (show N₈ _⦋0⦌ from selectedV7124Base 0))) (selectedV7128MulTwo (X := X₈) (x := (sSetTopAdj.unit.app N₈).app _ (show N₈ _⦋0⦌ from selectedV7124Base 0)))

theorem selectedV7128IntegerValue (n : ℤ) :
    selectedV7128Integer n = (selectedV7128Two (X := X₈) (x := (sSetTopAdj.unit.app N₈).app _ (show N₈ _⦋0⦌ from selectedV7124Base 0))) (U₈ (selectedV7124Sphere n)) := rfl

def selectedV7128PiTwo (kernel : ∀ n, selectedV7128Integer n = 0 → n = 0)
    (span : Function.Surjective selectedV7128Integer) :
    ℤ ≃+ Additive (HomotopyGroup.Pi 2 X₈ o₈) := by
  have inj : Function.Injective selectedV7128Integer := by
    intro a b h
    apply sub_eq_zero.mp
    apply kernel
    rw [map_sub,h,sub_self]
  have e := (selectedV7125Criterion (selectedV7128Two (X := X₈) (x := (sSetTopAdj.unit.app N₈).app _ (show N₈ _⦋0⦌ from selectedV7124Base 0))) (selectedV7128MulTwo (X := X₈) (x := (sSetTopAdj.unit.app N₈).app _ (show N₈ _⦋0⦌ from selectedV7124Base 0)))).mp ⟨inj,span⟩
  exact selectedV7126PiTwo o₈ (selectedV7128Two (X := X₈) (x := (sSetTopAdj.unit.app N₈).app _ (show N₈ _⦋0⦌ from selectedV7124Base 0))) (selectedV7128MulTwo (X := X₈) (x := (sSetTopAdj.unit.app N₈).app _ (show N₈ _⦋0⦌ from selectedV7124Base 0))) e.1 e.2

#print axioms selectedV7128Face
#print axioms selectedV7128Vertex
#print axioms selectedV7128Side
#print axioms selectedV7128Class
#print axioms selectedV7128Triangle
#print axioms selectedV7128Eval
#print axioms selectedV7128Restrict
#print axioms selectedV7128Const
#print axioms selectedV7128Boundary
#print axioms selectedV7128Path
#print axioms selectedV7128One
#print axioms selectedV7128MulOne
#print axioms selectedV7128Rel
#print axioms selectedV7128Cone
#print axioms selectedV7128Ends
#print axioms selectedV7128Natural
#print axioms selectedV7128Index
#print axioms selectedV7128Radial
#print axioms selectedV7128Sweep
#print axioms selectedV7128Tip
#print axioms selectedV7128Double
#print axioms selectedV7128Shift
#print axioms selectedV7128Two
#print axioms selectedV7128MulTwo
#print axioms selectedV7128Base
#print axioms selectedV7128Parity
#print axioms selectedV7128Reduce
#print axioms selectedV7128Xor
#print axioms selectedV7128PiOne
#print axioms selectedV7128Integer
#print axioms selectedV7128IntegerValue
#print axioms selectedV7128PiTwo
end
end KUOS.Architecture.QiC60KanV7128
