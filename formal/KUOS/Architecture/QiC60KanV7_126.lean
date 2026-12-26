import KUOS.Architecture.QiC60KanV7_125
import Mathlib.Topology.Homotopy.HomotopyGroup

/-! Change of parity section, diagonal of history nerves, and comparison criteria.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7126
open KUOS.Architecture.QiC60KanV7125
open KUOS.Architecture.QiC60KanV7124
open KUOS.Architecture.QiC60KanV7123
open KUOS.Architecture.QiC60SharedEdgeV7122

open KUOS.Architecture.QiC60SharedEdgeV7120
open KUOS.Architecture.QiC60SharedEdgeV7119
open KUOS.Architecture.QiC60SharedEdgeV7107
open KUOS.Architecture.QiC60SharedEdgeV7118
open KUOS.Architecture.QiC60SharedEdgeV7117
open KUOS.Architecture.QiC60SharedEdgeV7116
open KUOS.Architecture.QiC60SharedEdgeV7115
open KUOS.Architecture.QiC60SharedEdgeV761
open KUOS.Architecture.QiC60SharedEdgeV7114
open KUOS.Architecture.QiC60SharedEdgeV7113
open KUOS.Architecture.QiC60SharedEdgeV7112
open KUOS.Architecture.QiC60SharedEdgeV7110
open KUOS.Architecture.QiC60SharedEdgeV7109
open KUOS.Architecture.QiC60SharedEdgeV764
open KUOS.Architecture.QiC60SharedEdgeV763
open KUOS.Architecture.QiC60SharedEdgeV754
open KUOS.Architecture.QiC60SharedEdgeV679
open KUOS.Architecture.QiC60SharedEdgeV677
open KUOS.Architecture.QiC60SharedEdgeV676
open CategoryTheory
open Kuu.F112.Physical
open KUOS.Architecture.QiC60SharedEdgeV621
open KUOS.Architecture.QiC60SharedEdgeV622
open KUOS.Architecture.QiC60SharedEdgeV623
open KUOS.Architecture.QiC60SharedEdgeV658
open KUOS.Architecture.QiC60SharedEdgeV664
open KUOS.Architecture.QiC60SharedEdgeV665
open KUOS.Architecture.QiC60SharedEdgeV666
open KUOS.Architecture.QiC60SharedEdgeV671
open KUOS.Architecture.QiC60SharedEdgeV672
open KUOS.Architecture.QiC60SharedEdgeV673
open KUOS.Architecture.QiC60SharedEdgeV674
open KUOS.Architecture.QiC60SharedEdgeV675

open KUOS.Architecture.QiC60SharedEdgeV7121
open Simplicial SSet Opposite CategoryTheory.Limits
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 16384
set_option maxHeartbeats 16000000
noncomputable section


local notation "N₅" => selectedV7120Nerve
local notation "V₅" => selectedV7120Vector
local notation "A₅" => selectedV7120Act
local notation "p₅" => selectedV7120Parity
local notation "s₅" => selectedV7120Sign
local notation "d₅" => selectedV7120D
local notation "r₅" => selectedV7120Section
local notation "t₅" => selectedV7120Carry
local notation "P₅" => (ℤ × ℤ)
local notation "sp₅" => selectedV7120Sphere


section Intrinsic
variable (s : Bool → ℤ) (t : Bool → Bool → P₅)

theorem selectedV7126Action (h : ∀ x, p₅ (s x) = x) (x : Bool) (a : P₅) :
    A₅ (s x) a = A₅ (r₅ x) a := by
  have e := (h x).trans (selectedV7120SectionLaw x x).1.symm
  simp only [selectedV7120Parity,decide_eq_decide] at e
  unfold selectedV7120Act
  split_ifs <;> try rfl
  all_goals omega

theorem selectedV7126Shift (h : ∀ x, p₅ (s x) = x) :
    ∃ c : Bool → P₅, ∀ x, s x = r₅ x + d₅ (c x) := by
  have u (x : Bool) : ∃ a, d₅ a = s x - r₅ x := by
    apply (selectedV7120Image _).mpr
    have e := (h x).trans (selectedV7120SectionLaw x x).1.symm
    simp only [selectedV7120Parity,decide_eq_decide] at e
    omega
  choose c hc using u
  exact ⟨c,fun x => by rw [hc]; omega⟩

def selectedV7126Correction (c : Bool → P₅) (x y : Bool) : P₅ :=
  c x + A₅ (r₅ x) (c y) - c (xor x y)

theorem selectedV7126Boundary (c : Bool → P₅) (x y : Bool) :
    d₅ (selectedV7126Correction c x y) = d₅ (c x) + d₅ (c y) - d₅ (c (xor x y)) := by
  rw [selectedV7126Correction,map_sub,map_add,(selectedV7120Crossed _ _ 0).1]
  abel

theorem selectedV7126Square (c : Bool → P₅) (x y z : Bool) :
    selectedV7125Defect (selectedV7126Correction c) x y z = 0 := by
  cases x <;> cases y <;> cases z <;>
    apply _root_.Prod.ext <;>
    simp [selectedV7125Defect,selectedV7126Correction,selectedV7120Act,selectedV7120Section] <;>
    abel

def selectedV7126Defect (x y z : Bool) : P₅ :=
  A₅ (s x) (t y z) - t (xor x y) z + t x (xor y z) - t x y

theorem selectedV7126Normalize (h : ∀ x, p₅ (s x) = x)
    (k : ∀ x y, s x + s y = s (xor x y) + d₅ (t x y)) :
    ∃ u : Bool → Bool → P₅,
      (∀ x y, r₅ x + r₅ y = r₅ (xor x y) + d₅ (u x y)) ∧
      selectedV7126Defect s t = selectedV7125Defect u := by
  obtain ⟨c,hc⟩ := selectedV7126Shift s h
  let v := selectedV7126Correction c
  refine ⟨fun x y => t x y - v x y,?_,?_⟩
  · intro x y
    have e := k x y
    rw [hc x,hc y,hc (xor x y)] at e
    dsimp only [v]
    rw [map_sub,selectedV7126Boundary]
    omega
  · funext x y z
    have a (g : ℤ) (b d : P₅) : A₅ g (b-d) = A₅ g b - A₅ g d := by
      unfold selectedV7120Act
      split <;> rfl
    have e : selectedV7125Defect v x y z = 0 := selectedV7126Square c x y z
    unfold selectedV7126Defect selectedV7125Defect
    rw [selectedV7126Action s h,a]
    calc
      _ = A₅ (r₅ x) (t y z) - t (xor x y) z + t x (xor y z) - t x y -
          selectedV7125Defect v x y z := by rw [e,sub_zero]
      _ = _ := by
        unfold selectedV7125Defect
        apply _root_.Prod.ext
        · simp only [Prod.fst_sub,Prod.fst_add]; omega
        · simp only [Prod.snd_sub,Prod.snd_add]; omega

theorem selectedV7126Intrinsic (h : ∀ x, p₅ (s x) = x)
    (k : ∀ x y, s x + s y = s (xor x y) + d₅ (t x y)) :
    (∃ b, ∀ x y z, selectedV7126Defect s t x y z =
      V₅ (selectedV7120Class 1 x y z + selectedV7120Diff b x y z)) ∧
    ¬ ∃ b, ∀ x y z, selectedV7126Defect s t x y z = V₅ (selectedV7120Diff b x y z) := by
  obtain ⟨u,a,e⟩ := selectedV7126Normalize s t h k
  obtain ⟨b,f⟩ := selectedV7125Lift u a
  rw [e]
  exact ⟨⟨b,selectedV7125Change u b f⟩,selectedV7125Obstruction u a⟩

theorem selectedV7126Existence (h : ∀ x, p₅ (s x) = x) :
    ∃ u : Bool → Bool → P₅, (∀ x y, s x + s y = s (xor x y) + d₅ (u x y)) ∧
      (∀ x y z, selectedV7126Defect s u x y z = V₅ (selectedV7120Class 1 x y z)) := by
  obtain ⟨c,hc⟩ := selectedV7126Shift s h
  let v := selectedV7126Correction c
  refine ⟨fun x y => t₅ x y + v x y,?_,?_⟩
  · intro x y
    dsimp only [v]
    rw [hc x,hc y,hc (xor x y),map_add,selectedV7126Boundary]
    have e := (selectedV7120SectionLaw x y).2
    omega
  · intro x y z
    have e : selectedV7125Defect v x y z = 0 := selectedV7126Square c x y z
    unfold selectedV7126Defect
    rw [selectedV7126Action s h,(selectedV7120Action _ 0 _ _).2.2]
    calc
      _ = selectedV7125Defect t₅ x y z + selectedV7125Defect v x y z := by
        unfold selectedV7125Defect
        apply _root_.Prod.ext
        · simp only [Prod.fst_sub,Prod.fst_add]; omega
        · simp only [Prod.snd_sub,Prod.snd_add]; omega
      _ = _ := by rw [e,add_zero]; exact selectedV7120Transgression x y z
end Intrinsic


section Histories
variable {C : Type} [Category.{0} C] (F : C ⥤ SingleObj (Multiplicative ℤ))

def selectedV7126Bi : SimplexCategoryᵒᵖ ⥤ SSet.{0} :=
  selectedV7125Total F ⋙ CategoryTheory.nerveFunctor

theorem selectedV7126Inner (i : SimplexCategoryᵒᵖ) :
    SSet.Quasicategory ((selectedV7126Bi F).obj i) := by
  change SSet.Quasicategory (CategoryTheory.nerve ((selectedV7125Fibres F).obj i).Elements)
  infer_instance

def selectedV7126Diagonal (W : SimplexCategoryᵒᵖ ⥤ SSet.{0}) : SSet.{0} where
  obj i := (W.obj i).obj i
  map {i j} f := (W.map f).app i ≫ (W.obj j).map f
  map_id i := by rw [W.map_id,(W.obj i).map_id,Category.comp_id]; rfl
  map_comp {i j k} f g := by
    rw [W.map_comp,(W.obj k).map_comp,NatTrans.comp_app,Category.assoc,
      ← Category.assoc ((W.map g).app i),← (W.map g).naturality f]
    simp only [Category.assoc]

local notation "H₆" => selectedV7126Bi
local notation "D₆" => selectedV7126Diagonal

def selectedV7126Embed : CategoryTheory.nerve C ⟶ D₆ (H₆ F) where
  app i := (CategoryTheory.nerveMap (selectedV7125Section F i)).app i
  naturality := by intros; rfl

def selectedV7126Project : D₆ (H₆ F) ⟶ CategoryTheory.nerve C where
  app i := (CategoryTheory.nerveMap (CategoryOfElements.π ((selectedV7125Fibres F).obj i))).app i
  naturality := by intros; rfl

local notation "e₆" => selectedV7126Embed
local notation "p₆" => selectedV7126Project

theorem selectedV7126Recover : e₆ F ≫ p₆ F = 𝟙 (CategoryTheory.nerve C) := by
  rfl

theorem selectedV7126Obstacle {A B : SSet.{0}} (i : A ⟶ B)
    (a : A ⟶ CategoryTheory.nerve C) :
    (∃ g : B ⟶ D₆ (H₆ F), i ≫ g = a ≫ e₆ F) ↔
      ∃ g : B ⟶ CategoryTheory.nerve C, i ≫ g = a := by
  constructor
  · rintro ⟨g,h⟩
    refine ⟨g ≫ p₆ F,?_⟩
    rw [← Category.assoc,h,Category.assoc,selectedV7126Recover,Category.comp_id]
  · rintro ⟨g,rfl⟩
    exact ⟨g ≫ e₆ F,(Category.assoc _ _ _).symm⟩

/-- Factorization through the history projection, after arbitrary functorial transport. -/
theorem selectedV7126Universal {B : Type*} [Category B] (L : SSet.{0} ⥤ B)
    {Z : B} (u : L.obj (D₆ (H₆ F)) ⟶ Z) :
    (∃! v : L.obj (CategoryTheory.nerve C) ⟶ Z, L.map (p₆ F) ≫ v = u) ↔
      L.map (p₆ F ≫ e₆ F) ≫ u = u := by
  constructor
  · rintro ⟨v,rfl,_⟩
    rw [← Category.assoc,← L.map_comp,Category.assoc,selectedV7126Recover,Category.comp_id]
  · intro h
    refine ⟨L.map (e₆ F) ≫ u,?_,?_⟩
    · change L.map (p₆ F) ≫ L.map (e₆ F) ≫ u = u
      rw [← Category.assoc,← L.map_comp,h]
    · intro v hv
      rw [← hv,← Category.assoc,← L.map_comp,selectedV7126Recover,L.map_id,Category.id_comp]

theorem selectedV7126Natural {B : Type*} [Category B] {L M : SSet.{0} ⥤ B}
    (a : L ⟶ M) :
    L.map (e₆ F) ≫ a.app (D₆ (H₆ F)) ≫ M.map (p₆ F) = a.app (CategoryTheory.nerve C) := by
  rw [← Category.assoc,a.naturality,Category.assoc,← M.map_comp,
    selectedV7126Recover,M.map_id,Category.comp_id]

end Histories


section Frame
local notation "R₆" => selectedV7125Row

theorem selectedV7126Yoneda {i j : SimplexCategoryᵒᵖ} (f : i ⟶ j)
    (u : SSet.stdSimplex.{0}.obj i.unop ⟶ N₅) :
    SSet.yonedaEquiv (SSet.stdSimplex.{0}.map f.unop ≫ u) =
      selectedV7120Nerve.map f (SSet.yonedaEquiv u) := by
  obtain ⟨x,rfl⟩ := (SSet.yonedaEquiv (X := N₅) (n := i.unop)).symm.surjective u
  rw [Equiv.apply_symm_apply]
  rfl

def selectedV7126Const (A : SSet.{0}) : N₅ ⟶ R₆ A where
  app i := TypeCat.ofHom (fun x => (prod.fst : SSet.stdSimplex.{0}.obj i.unop ⨯ A ⟶ _) ≫
    (SSet.yonedaEquiv (X := N₅) (n := i.unop)).symm x)
  naturality i j f := by
    apply ConcreteCategory.hom_ext
    intro x
    have h : (SSet.yonedaEquiv (X := N₅) (n := j.unop)).symm (selectedV7120Nerve.map f x) =
        SSet.stdSimplex.{0}.map f.unop ≫ SSet.yonedaEquiv.symm x := by
      apply SSet.yonedaEquiv.injective
      rw [selectedV7126Yoneda,Equiv.apply_symm_apply,Equiv.apply_symm_apply]
    change prod.fst ≫ (SSet.yonedaEquiv (X := N₅) (n := j.unop)).symm
      (selectedV7120Nerve.map f x) =
      prod.map (SSet.stdSimplex.{0}.map f.unop) (𝟙 A) ≫ prod.fst ≫ SSet.yonedaEquiv.symm x
    rw [h,← Category.assoc,← Category.assoc,prod.map_fst]

def selectedV7126Eval {A : SSet.{0}} (v : A _⦋0⦌) : R₆ A ⟶ N₅ where
  app i := TypeCat.ofHom (fun u : SSet.stdSimplex.{0}.obj i.unop ⨯ A ⟶ N₅ =>
    SSet.yonedaEquiv (prod.lift (𝟙 _) (SSet.const v) ≫ u))
  naturality i j f := by
    apply ConcreteCategory.hom_ext
    intro u
    let a := SSet.stdSimplex.{0}.map f.unop
    change SSet.yonedaEquiv (prod.lift (𝟙 _) (SSet.const v) ≫ prod.map a (𝟙 A) ≫ u) =
      selectedV7120Nerve.map f (SSet.yonedaEquiv (prod.lift (𝟙 _) (SSet.const v) ≫ u))
    rw [← selectedV7126Yoneda f,← Category.assoc,← Category.assoc]
    congr 2
    apply prod.hom_ext <;> simp [a]

theorem selectedV7126Retract {A : SSet.{0}} (v : A _⦋0⦌) :
    selectedV7126Const A ≫ selectedV7126Eval v = 𝟙 N₅ := by
  apply NatTrans.ext
  funext i
  apply ConcreteCategory.hom_ext
  intro x
  change SSet.yonedaEquiv (prod.lift (𝟙 _) (SSet.const v) ≫
    (prod.fst : SSet.stdSimplex.{0}.obj i.unop ⨯ A ⟶ _) ≫ SSet.yonedaEquiv.symm x) = x
  rw [selectedV7125Constant,Equiv.apply_symm_apply]

theorem selectedV7126Point (X : SSet.{0}) (f g : X ⟶ Δ[0]) : f = g := by
  apply NatTrans.ext
  funext i
  apply ConcreteCategory.hom_ext
  intro x
  obtain ⟨⟨n⟩⟩ := i
  apply DFunLike.ext
  intro j
  exact (show ∀ a b : Fin (0+1), a = b from by decide) _ _

theorem selectedV7126Inverse (v : (Δ[0] : SSet.{0}) _⦋0⦌) :
    selectedV7126Eval v ≫ selectedV7126Const Δ[0] = 𝟙 (R₆ Δ[0]) := by
  apply NatTrans.ext
  funext i
  apply ConcreteCategory.hom_ext
  intro u
  change (prod.fst : SSet.stdSimplex.{0}.obj i.unop ⨯ Δ[0] ⟶ _) ≫
    SSet.yonedaEquiv.symm (SSet.yonedaEquiv (prod.lift (𝟙 _) (SSet.const v) ≫ u)) = u
  rw [Equiv.symm_apply_apply,← Category.assoc]
  have e : (prod.fst : SSet.stdSimplex.{0}.obj i.unop ⨯ Δ[0] ⟶ _) ≫
      prod.lift (𝟙 _) (SSet.const v) = 𝟙 _ := by
    apply prod.hom_ext
    · rw [Category.assoc,prod.lift_fst,Category.comp_id,Category.id_comp]
    · exact selectedV7126Point _ _ _
  rw [e,Category.id_comp]

open scoped SSet.modelCategoryQuillen

theorem selectedV7126ZeroKan : SSet.KanComplex (selectedV7125Frame.obj (op ⦋0⦌)) := by
  let v := SSet.yonedaEquiv (𝟙 (Δ[0] : SSet.{0}))
  change HomotopicalAlgebra.Fibration (terminal.from (R₆ Δ[0]))
  rw [SSet.modelCategoryQuillen.fibration_iff]
  intro X Y i hi
  simp only [SSet.modelCategoryQuillen.J,MorphismProperty.iSup_iff] at hi
  obtain ⟨d,⟨p⟩⟩ := hi
  constructor
  intro f g sq
  obtain ⟨τ,h⟩ := selectedV7123Fill (f ≫ selectedV7126Eval v)
  refine CommSq.HasLift.mk' { l := τ ≫ selectedV7126Const Δ[0], fac_left := ?_, fac_right := Subsingleton.elim _ _ }
  rw [← Category.assoc,h,Category.assoc,selectedV7126Inverse,Category.comp_id]
end Frame


section Comparison
local notation "Y₆" => (TopCat.toSSet.obj (SSet.toTop.obj N₅))
local notation "U₆" => selectedV7124Unit
local notation "L₆" => selectedV7124Edge
local notation "B₆" => selectedV7124Base

def selectedV7126Loop (b : Bool) : SSet.PtSimplex N₅ 1 (show N₅ _⦋0⦌ from B₆ 0) :=
  Function.surjInv selectedV7124Surj b

theorem selectedV7126Parity (b : Bool) :
    p₅ (L₆ (selectedV7126Loop b)) = b :=
  Function.rightInverse_surjInv selectedV7124Surj b

variable (x : SSet.toTop.obj N₅)

theorem selectedV7126PiOne
    (a : SSet.PtSimplex Y₆ 1 ((sSetTopAdj.unit.app N₅).app _ (show N₅ _⦋0⦌ from B₆ 0)) → HomotopyGroup.Pi 1 (SSet.toTop.obj N₅) x)
    (rel : ∀ f g, Nonempty (SSet.PtSimplex.RelStruct f g 1) → a f = a g)
    (mul : ∀ f g k, Nonempty (SSet.PtSimplex.MulStruct f g k 0) → a k = a f * a g)
    (reflects : ∀ f g : SSet.PtSimplex N₅ 1 (show N₅ _⦋0⦌ from B₆ 0), a (U₆ f) = a (U₆ g) →
      Nonempty (SSet.PtSimplex.RelStruct f g 1))
    (covers : Function.Surjective (fun f : SSet.PtSimplex N₅ 1 (show N₅ _⦋0⦌ from B₆ 0) => a (U₆ f))) :
    ∃ e : Bool ≃ HomotopyGroup.Pi 1 (SSet.toTop.obj N₅) x,
      (∀ b c, e (xor b c) = e b * e c) ∧
      ∀ f : SSet.PtSimplex N₅ 1 (show N₅ _⦋0⦌ from B₆ 0), e (p₅ (L₆ f)) = a (U₆ f) := by
  let u := fun b => a (U₆ (selectedV7126Loop b))
  have r (f : SSet.PtSimplex N₅ 1 (show N₅ _⦋0⦌ from B₆ 0)) : u (p₅ (L₆ f)) = a (U₆ f) := by
    obtain ⟨w⟩ := (selectedV7124PiOne (selectedV7126Loop (p₅ (L₆ f))) f).mpr (selectedV7126Parity _)
    exact rel _ _ (selectedV7124UnitRel w)
  have i : Function.Injective u := by
    intro b c h
    have k := (selectedV7124PiOne _ _).mp (reflects (selectedV7126Loop b) (selectedV7126Loop c) h)
    rwa [selectedV7126Parity,selectedV7126Parity] at k
  have s : Function.Surjective u := by
    intro y
    obtain ⟨f,h⟩ := covers y
    exact ⟨_,(r f).trans h⟩
  refine ⟨Equiv.ofBijective u ⟨i,s⟩,?_,r⟩
  intro b c
  obtain ⟨w⟩ := (selectedV7124MulOne (selectedV7126Loop b) (selectedV7126Loop c)
    (selectedV7126Loop (xor b c))).mpr (by simp only [selectedV7126Parity])
  exact mul _ _ _ (selectedV7124UnitMul w)

def selectedV7126PiTwo
    (a : SSet.PtSimplex Y₆ 2 ((sSetTopAdj.unit.app N₅).app _ (show N₅ _⦋0⦌ from B₆ 0)) → Additive (HomotopyGroup.Pi 2 (SSet.toTop.obj N₅) x))
    (mul : ∀ f g k, Nonempty (SSet.PtSimplex.MulStruct f g k 1) → a k = a f + a g)
    (reflects : ∀ f g : SSet.PtSimplex N₅ 2 (show N₅ _⦋0⦌ from B₆ 0), a (U₆ f) = a (U₆ g) →
      Nonempty (SSet.PtSimplex.RelStruct f g 2))
    (covers : Function.Surjective (fun f : SSet.PtSimplex N₅ 2 (show N₅ _⦋0⦌ from B₆ 0) => a (U₆ f))) :
    ℤ ≃+ Additive (HomotopyGroup.Pi 2 (SSet.toTop.obj N₅) x) :=
  AddEquiv.ofBijective (selectedV7125Compare a mul)
    ((selectedV7125Criterion a mul).mpr ⟨reflects,covers⟩)
end Comparison

#print axioms selectedV7126Action
#print axioms selectedV7126Shift
#print axioms selectedV7126Correction
#print axioms selectedV7126Boundary
#print axioms selectedV7126Square
#print axioms selectedV7126Defect
#print axioms selectedV7126Normalize
#print axioms selectedV7126Intrinsic
#print axioms selectedV7126Existence
#print axioms selectedV7126Bi
#print axioms selectedV7126Inner
#print axioms selectedV7126Diagonal
#print axioms selectedV7126Embed
#print axioms selectedV7126Project
#print axioms selectedV7126Recover
#print axioms selectedV7126Obstacle
#print axioms selectedV7126Universal
#print axioms selectedV7126Natural
#print axioms selectedV7126Yoneda
#print axioms selectedV7126Const
#print axioms selectedV7126Eval
#print axioms selectedV7126Retract
#print axioms selectedV7126Point
#print axioms selectedV7126Inverse
#print axioms selectedV7126ZeroKan
#print axioms selectedV7126Loop
#print axioms selectedV7126Parity
#print axioms selectedV7126PiOne
#print axioms selectedV7126PiTwo
end
end KUOS.Architecture.QiC60KanV7126
