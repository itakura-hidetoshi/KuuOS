import KUOS.Architecture.QiC60KanV7_124
import Mathlib.CategoryTheory.Elements

/-! Signed transport, transgression and simplicial categories of elements.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7125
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

theorem selectedV7125KernelAction (g n : ℤ) : A₅ g (V₅ n) = V₅ (s₅ (p₅ g) n) := by
  by_cases h : g % 2 = 0
  · simp [selectedV7120Act,selectedV7120Parity,h,selectedV7120Sign]
  · simp [selectedV7120Act,selectedV7120Parity,h,selectedV7120Sign,selectedV7120Vector]

theorem selectedV7125Tetra (g x y : ℤ) :
    SelectedV7120Tetra g (V₅ y) 0 (V₅ x) 0 ↔ y = s₅ (p₅ g) x := by
  rw [SelectedV7120Tetra,add_zero,add_zero,selectedV7125KernelAction]
  exact ⟨fun e => congrArg Prod.snd e,congrArg selectedV7120Vector⟩

theorem selectedV7125Detect (f g : SSet.PtSimplex N₅ 1 (show N₅ _⦋0⦌ from selectedV7124Base 0)) :
    Nonempty (SSet.PtSimplex.RelStruct f g 1) ↔
      s₅ (p₅ (selectedV7124Edge f)) 1 = s₅ (p₅ (selectedV7124Edge g)) 1 := by
  rw [selectedV7124PiOne]
  cases p₅ (selectedV7124Edge f) <;> cases p₅ (selectedV7124Edge g) <;> decide

theorem selectedV7125Lift (t : Bool → Bool → P₅)
    (h : ∀ x y, r₅ x + r₅ y = r₅ (xor x y) + d₅ (t x y)) :
    ∃ b : Bool → Bool → ℤ, ∀ x y, t x y = t₅ x y + V₅ (b x y) := by
  refine ⟨fun x y => (t x y - t₅ x y).2,?_⟩
  intro x y
  have e : d₅ (t x y - t₅ x y) = 0 := by
    rw [map_sub,sub_eq_zero]
    exact add_left_cancel ((h x y).symm.trans (selectedV7120SectionLaw x y).2)
  rw [← (selectedV7120Kernel _).mp e]
  abel

def selectedV7125Defect (t : Bool → Bool → P₅) (x y z : Bool) :=
  A₅ (r₅ x) (t y z) - t (xor x y) z + t x (xor y z) - t x y

theorem selectedV7125Change (t : Bool → Bool → P₅) (b : Bool → Bool → ℤ)
    (h : ∀ x y, t x y = t₅ x y + V₅ (b x y)) (x y z : Bool) :
    selectedV7125Defect t x y z =
      V₅ (selectedV7120Class 1 x y z + selectedV7120Diff b x y z) := by
  unfold selectedV7125Defect
  rw [h,h,h,h,(selectedV7120Action _ 0 _ _).2.2,selectedV7120SignLaw]
  have e := selectedV7120Transgression x y z
  apply _root_.Prod.ext
  · have a := congrArg Prod.fst e
    simp only [Prod.fst_add,Prod.fst_sub,selectedV7120Vector,selectedV7120Diff] at a ⊢
    omega
  · have a := congrArg Prod.snd e
    simp only [Prod.snd_add,Prod.snd_sub,selectedV7120Vector,selectedV7120Diff] at a ⊢
    omega

theorem selectedV7125Obstruction (t : Bool → Bool → P₅)
    (h : ∀ x y, r₅ x + r₅ y = r₅ (xor x y) + d₅ (t x y)) :
    ¬ ∃ c, ∀ x y z, selectedV7125Defect t x y z = V₅ (selectedV7120Diff c x y z) := by
  obtain ⟨b,k⟩ := selectedV7125Lift t h
  rintro ⟨c,u⟩
  apply selectedV7120Odd.2.1
  refine ⟨fun x y => c x y - b x y,?_⟩
  funext x y z
  have e := congrArg Prod.snd ((selectedV7125Change t b k x y z).symm.trans (u x y z))
  cases x <;> simp only [selectedV7120Vector,selectedV7120Diff,selectedV7120Sign,
    Bool.false_eq_true,if_false,if_true] at e ⊢ <;> omega

def selectedV7125Turn {I : Type} [LinearOrder I] (g : ℤ)
    (q : SelectedV7120Data I) : SelectedV7120Data I := by
  refine ⟨(q.val.1,fun i j k => A₅ g (q.val.2 i j k)),q.property.1,?_,?_,?_⟩
  · intro i j k h
    change A₅ g (q.val.2 i j k) = 0
    rw [q.property.2.1 i j k h,selectedV7120Act]
    split <;> rfl
  · intro i j k a b
    change q.val.1 i j + q.val.1 j k = q.val.1 i k + d₅ (A₅ g (q.val.2 i j k))
    rw [(selectedV7120Crossed g _ 0).1,add_sub_cancel_left]
    exact q.property.2.2.1 i j k a b
  · intro i j k l a b c
    have e := congrArg (A₅ g) (q.property.2.2.2 i j k l a b c)
    rw [(selectedV7120Action g 0 _ _).2.2,(selectedV7120Action g 0 _ _).2.2,
      ← (selectedV7120Action g (q.val.1 i j) _ 0).2.1,add_comm g,
      (selectedV7120Action _ _ _ 0).2.1] at e
    exact e

def selectedV7125Transport (g : ℤ) : N₅ ⟶ N₅ where
  app _ := TypeCat.ofHom (selectedV7125Turn g)
  naturality := by intros; rfl

local notation "T₅" => selectedV7125Transport

theorem selectedV7125Zero : T₅ 0 = 𝟙 N₅ := by
  rfl

theorem selectedV7125Comp (g h : ℤ) : T₅ (g+h) = T₅ g ≫ T₅ h := by
  apply NatTrans.ext
  funext i
  apply ConcreteCategory.hom_ext
  intro q
  apply Subtype.ext
  apply _root_.Prod.ext
  · rfl
  · funext a b c
    rw [add_comm g h]
    exact (selectedV7120Action h g (q.val.2 a b c) 0).2.1

theorem selectedV7125Monodromy (g n : ℤ) :
    (T₅ g).app (op ⦋2⦌) (sp₅ n) = sp₅ (s₅ (p₅ g) n) := by
  apply Subtype.ext
  apply _root_.Prod.ext
  · rfl
  · funext i j k
    change A₅ g (if i < j ∧ j < k then V₅ n else 0) =
      if i < j ∧ j < k then V₅ (s₅ (p₅ g) n) else 0
    split
    · exact selectedV7125KernelAction _ _
    · unfold selectedV7120Act
      split <;> rfl


section History
variable {C : Type} [Category.{0} C] (F : C ⥤ SingleObj (Multiplicative ℤ))

def selectedV7125Weight {X Y : C} (f : X ⟶ Y) : ℤ :=
  (Multiplicative.toAdd : Multiplicative ℤ → ℤ) (F.map f)

def selectedV7125System : C ⥤ SSet.{0} where
  obj _ := N₅
  map f := T₅ (selectedV7125Weight F f)
  map_id X := by
    unfold selectedV7125Weight
    rw [F.map_id]
    exact selectedV7125Zero
  map_comp f g := by
    have e : selectedV7125Weight F (f ≫ g) =
        selectedV7125Weight F f + selectedV7125Weight F g := by
      unfold selectedV7125Weight
      rw [F.map_comp,SingleObj.comp_as_mul]
      exact add_comm (selectedV7125Weight F g) (selectedV7125Weight F f)
    rw [e,selectedV7125Comp]

def selectedV7125Fibres : SimplexCategoryᵒᵖ ⥤ C ⥤ Type :=
  (selectedV7125System F).flip

def selectedV7125Total : SimplexCategoryᵒᵖ ⥤ Cat.{0,0} :=
  selectedV7125Fibres F ⋙ Functor.elementsFunctor

def selectedV7125Section (i : SimplexCategoryᵒᵖ) :
    C ⥤ ((selectedV7125Fibres F).obj i).Elements where
  obj X := ⟨X,selectedV7124Base i.unop.len⟩
  map f := ⟨f,by
    apply Subtype.ext
    apply _root_.Prod.ext
    · rfl
    · funext a b c
      change A₅ (selectedV7125Weight F f) 0 = 0
      unfold selectedV7120Act
      split <;> rfl⟩
  map_id _ := Subtype.ext rfl
  map_comp _ _ := Subtype.ext rfl

theorem selectedV7125Recovery (i : SimplexCategoryᵒᵖ) :
    selectedV7125Section F i ⋙ CategoryOfElements.π ((selectedV7125Fibres F).obj i) =
      𝟭 C := rfl

theorem selectedV7125NoInverse (i : SimplexCategoryᵒᵖ) {X Y : C}
    (f : X ⟶ Y) (h : ¬ IsIso f) : ¬ IsIso ((selectedV7125Section F i).map f) := by
  intro e
  exact h (Functor.map_isIso (CategoryOfElements.π ((selectedV7125Fibres F).obj i))
    ((selectedV7125Section F i).map f))

def selectedV7125Label (X : C) (n : ℤ) :
    ((selectedV7125Fibres F).obj (op ⦋2⦌)).Elements := ⟨X,sp₅ n⟩

theorem selectedV7125LiftIff {X Y : C} (f : X ⟶ Y) (n m : ℤ) :
    (∃ u : selectedV7125Label F X n ⟶ selectedV7125Label F Y m, u.val = f) ↔
    m = s₅ (p₅ (selectedV7125Weight F f)) n := by
  constructor
  · rintro ⟨u,rfl⟩
    exact selectedV7120SphereInj (u.property.symm.trans (selectedV7125Monodromy _ _))
  · rintro rfl
    exact ⟨⟨f,selectedV7125Monodromy _ _⟩,rfl⟩

theorem selectedV7125Unique {X Y : C} {n m : ℤ}
    (u v : selectedV7125Label F X n ⟶ selectedV7125Label F Y m)
    (h : u.val = v.val) : u = v := Subtype.ext h

theorem selectedV7125Singular {X Y : C} (f : X ⟶ Y) :
    (selectedV7125System F).map f ≫ sSetTopAdj.unit.app N₅ =
      sSetTopAdj.unit.app N₅ ≫ TopCat.toSSet.map (SSet.toTop.map ((selectedV7125System F).map f)) :=
  sSetTopAdj.unit.naturality ((selectedV7125System F).map f)

end History

section Native


variable {D : Type} [Category.{0} D]
variable {E : Type} [Category.{0} E]
variable {a b : D} {x y : E} {p : Polygon} {n n' m m' : Nat}
variable {ma mb : KuuNativeBlocks a b} {pa pb : KuuNativeBlocks x y}
variable {first : KuuNativeF45Tree p n m ma pa mb pb}
variable {last : KuuNativeF45Tree p n' m' ma pa mb pb}
local notation "Rte" => KuuNativeF45Tree.DepthRotationRoute p first last
local notation "Tri" => NativeF55StructuralComparison p (first := first) (last := last)
local notation "Four" => NativeV621Four (p := p) (first := first) (last := last)
local notation "Five" => NativeV621Five (p := p) (first := first) (last := last)
local notation "S" => SelectedV675Space
local notation "step" => selectedV675Step

local notation "π₅" => selectedV675Project




theorem selectedV7125Five {r s : Rte} (f : Tri r s) :
    ∃ (X : S f f) (u v : X ⟶ X) (F : S f f ⥤ SingleObj (Multiplicative ℤ)),
      selectedV763Genuine f f u ∧ selectedV763Genuine f f v ∧
      (¬ ∃ (T : S f f) (w : X ⟶ T), selectedV763Upper f f u v w) ∧
      u ≫ v ≠ v ≫ u ∧
      ∀ n m : ℤ, (∃ w : selectedV7125Label (CategoryTheory.FreeGroupoid.lift F)
          (CategoryTheory.FreeGroupoid.mk X) n ⟶
          selectedV7125Label (CategoryTheory.FreeGroupoid.lift F) (CategoryTheory.FreeGroupoid.mk X) m,
          w.val = selectedV7118Cycle u v) ↔ m = -n := by
  obtain ⟨X,u,v,a,b,c,h,_,k,_⟩ := selectedV7118Conflict f
  obtain ⟨F,e⟩ := h (Multiplicative ℤ) (Multiplicative.ofAdd 1)
  refine ⟨X,u,v,F,a,b,c,k,?_⟩
  intro n m
  rw [selectedV7125LiftIff]
  have t : selectedV7125Weight (CategoryTheory.FreeGroupoid.lift F) (selectedV7118Cycle u v) = 1 :=
    congrArg (Multiplicative.toAdd : Multiplicative ℤ → ℤ) e
  rw [t]
  rfl
end Native


/-- Cotensor rows of the simplicial frame. -/
def selectedV7125Row (A : SSet.{0}) : SSet.{0} where
  obj i := (SSet.stdSimplex.{0}.obj i.unop ⨯ A ⟶ N₅)
  map f := TypeCat.ofHom (fun u => prod.map (SSet.stdSimplex.{0}.map f.unop) (𝟙 A) ≫ u)
  map_id i := by
    apply ConcreteCategory.hom_ext
    intro u
    change prod.map (SSet.stdSimplex.{0}.map (𝟙 i.unop)) (𝟙 A) ≫ u = u
    rw [CategoryTheory.Functor.map_id,prod.map_id_id,Category.id_comp]
  map_comp f g := by
    apply ConcreteCategory.hom_ext
    intro u
    change prod.map (SSet.stdSimplex.{0}.map (g.unop ≫ f.unop)) (𝟙 A) ≫ u =
      prod.map (SSet.stdSimplex.{0}.map g.unop) (𝟙 A) ≫ prod.map (SSet.stdSimplex.{0}.map f.unop) (𝟙 A) ≫ u
    rw [Functor.map_comp,← Category.assoc,prod.map_map,Category.id_comp]

def selectedV7125Restrict {A B : SSet.{0}} (f : A ⟶ B) :
    selectedV7125Row B ⟶ selectedV7125Row A where
  app i := TypeCat.ofHom (fun u : SSet.stdSimplex.{0}.obj i.unop ⨯ B ⟶ N₅ => prod.map (𝟙 _) f ≫ u)
  naturality i j g := by
    apply ConcreteCategory.hom_ext
    intro u
    change prod.map (𝟙 _) f ≫ prod.map (SSet.stdSimplex.{0}.map g.unop) (𝟙 B) ≫ u =
      prod.map (SSet.stdSimplex.{0}.map g.unop) (𝟙 A) ≫ prod.map (𝟙 _) f ≫ u
    simp only [← Category.assoc,prod.map_map,Category.id_comp,Category.comp_id]

def selectedV7125Frame : SimplexCategoryᵒᵖ ⥤ SSet.{0} where
  obj i := selectedV7125Row (SSet.stdSimplex.{0}.obj i.unop)
  map f := selectedV7125Restrict (SSet.stdSimplex.{0}.map f.unop)
  map_id i := by
    apply NatTrans.ext
    funext j
    apply ConcreteCategory.hom_ext
    intro u
    change prod.map (𝟙 (SSet.stdSimplex.{0}.obj j.unop)) (SSet.stdSimplex.{0}.map (𝟙 i.unop)) ≫ u = u
    rw [CategoryTheory.Functor.map_id,prod.map_id_id,Category.id_comp]
  map_comp f g := by
    apply NatTrans.ext
    funext j
    apply ConcreteCategory.hom_ext
    intro u
    change prod.map (𝟙 (SSet.stdSimplex.{0}.obj j.unop)) (SSet.stdSimplex.{0}.map (g.unop ≫ f.unop)) ≫ u =
      prod.map (𝟙 _) (SSet.stdSimplex.{0}.map g.unop) ≫ prod.map (𝟙 _) (SSet.stdSimplex.{0}.map f.unop) ≫ u
    rw [Functor.map_comp,← Category.assoc,prod.map_map,Category.id_comp]

theorem selectedV7125Constant {A B : SSet.{0}} (u : A ⟶ N₅) (v : A ⟶ B) :
    prod.lift (𝟙 A) v ≫ (prod.fst : A ⨯ B ⟶ A) ≫ u = u := by
  rw [← Category.assoc,prod.lift_fst,Category.id_comp]

theorem selectedV7125FrameInjective (i j : SimplexCategoryᵒᵖ)
    (v : SSet.stdSimplex.{0}.obj j.unop ⟶ SSet.stdSimplex.{0}.obj i.unop) :
    Function.Injective (fun u : SSet.stdSimplex.{0}.obj j.unop ⟶ N₅ =>
      (show (selectedV7125Frame.obj i).obj j from (prod.fst : SSet.stdSimplex.{0}.obj j.unop ⨯ SSet.stdSimplex.{0}.obj i.unop ⟶ _) ≫ u)) := by
  intro u w e
  exact (selectedV7125Constant u v).symm.trans
    ((congrArg (fun t : SSet.stdSimplex.{0}.obj j.unop ⨯ SSet.stdSimplex.{0}.obj i.unop ⟶ N₅ => prod.lift (𝟙 _) v ≫ t) e).trans (selectedV7125Constant w v))

section Comparison
local notation "Y₅" => (TopCat.toSSet.obj (SSet.toTop.obj N₅))
local notation "U₅" => selectedV7124Unit
local notation "Z₅" => selectedV7124Sphere
variable {G : Type} [AddGroup G]

/-- A multiplicative singular invariant induces a comparison homomorphism. -/
def selectedV7125Compare (a : SSet.PtSimplex Y₅ 2 ((sSetTopAdj.unit.app N₅).app _ (show N₅ _⦋0⦌ from selectedV7124Base 0)) → G)
    (h : ∀ f g k, Nonempty (SSet.PtSimplex.MulStruct f g k 1) → a (k) = a f + a g) :
    ℤ →+ G := by
  have e (x y : ℤ) : a (U₅ (Z₅ (x+y))) = a (U₅ (Z₅ x)) + a (U₅ (Z₅ y)) := by
    obtain ⟨r⟩ := (selectedV7124MulTwo x y (x+y)).mpr rfl
    exact h _ _ _ (selectedV7124UnitMul r)
  exact { toFun := fun x => a (U₅ (Z₅ x))
          map_add' := e
          map_zero' := by
            have t := e 0 0
            rw [zero_add] at t
            exact (add_left_cancel (t.symm.trans (add_zero _).symm)) }

theorem selectedV7125Criterion (a : SSet.PtSimplex Y₅ 2 ((sSetTopAdj.unit.app N₅).app _ (show N₅ _⦋0⦌ from selectedV7124Base 0)) → G)
    (h : ∀ f g k, Nonempty (SSet.PtSimplex.MulStruct f g k 1) → a k = a f + a g) :
    Function.Bijective (selectedV7125Compare a h) ↔
      (∀ x y : SSet.PtSimplex N₅ 2 (show N₅ _⦋0⦌ from selectedV7124Base 0), a (U₅ x) = a (U₅ y) →
        Nonempty (SSet.PtSimplex.RelStruct x y 2)) ∧
      Function.Surjective (fun x : SSet.PtSimplex N₅ 2 (show N₅ _⦋0⦌ from selectedV7124Base 0) => a (U₅ x)) := by
  constructor
  · rintro ⟨i,s⟩
    constructor
    · intro x y
      obtain ⟨n,rfl⟩ := selectedV7124Bijection.2 x
      obtain ⟨m,rfl⟩ := selectedV7124Bijection.2 y
      exact fun e => (selectedV7124Rel n m).mpr (@i n m e)
    · intro g
      obtain ⟨n,e⟩ := s g
      exact ⟨Z₅ n,e⟩
  · rintro ⟨i,s⟩
    constructor
    · intro n m e
      exact (selectedV7124Rel n m).mp (i (Z₅ n) (Z₅ m) e)
    · intro g
      obtain ⟨x,e⟩ := s g
      obtain ⟨n,rfl⟩ := selectedV7124Bijection.2 x
      exact ⟨n,e⟩
end Comparison

#print axioms selectedV7125KernelAction
#print axioms selectedV7125Tetra
#print axioms selectedV7125Detect
#print axioms selectedV7125Lift
#print axioms selectedV7125Defect
#print axioms selectedV7125Change
#print axioms selectedV7125Obstruction
#print axioms selectedV7125Turn
#print axioms selectedV7125Transport
#print axioms selectedV7125Zero
#print axioms selectedV7125Comp
#print axioms selectedV7125Monodromy
#print axioms selectedV7125Weight
#print axioms selectedV7125System
#print axioms selectedV7125Fibres
#print axioms selectedV7125Total
#print axioms selectedV7125Section
#print axioms selectedV7125Recovery
#print axioms selectedV7125NoInverse
#print axioms selectedV7125Label
#print axioms selectedV7125LiftIff
#print axioms selectedV7125Unique
#print axioms selectedV7125Singular
#print axioms selectedV7125Five
#print axioms selectedV7125Row
#print axioms selectedV7125Restrict
#print axioms selectedV7125Frame
#print axioms selectedV7125Constant
#print axioms selectedV7125FrameInjective
#print axioms selectedV7125Compare
#print axioms selectedV7125Criterion
end
end KUOS.Architecture.QiC60KanV7125
