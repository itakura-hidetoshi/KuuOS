import KUOS.Architecture.QiC60FrameDescentV7_111
import Mathlib.AlgebraicTopology.SimplicialSet.NerveAdjunction
import Mathlib.CategoryTheory.SingleObj

/-! Groupoid path replacement, classifying diagrams and nontrivial loop coefficients.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV7112
open KUOS.Architecture.QiC60SharedEdgeV7111
open KUOS.Architecture.QiC60SharedEdgeV7110
open KUOS.Architecture.QiC60SharedEdgeV7109
open KUOS.Architecture.QiC60SharedEdgeV7108
open KUOS.Architecture.QiC60SharedEdgeV7107
open KUOS.Architecture.QiC60SharedEdgeV679
open KUOS.Architecture.QiC60SharedEdgeV665
open KUOS.Architecture.QiC60SharedEdgeV671
open KUOS.Architecture.QiC60SharedEdgeV7106
open KUOS.Architecture.QiC60SharedEdgeV7105

open KUOS.Architecture.QiC60SharedEdgeV794
open KUOS.Architecture.QiC60SharedEdgeV690
open KUOS.Architecture.QiC60SharedEdgeV723
open KUOS.Architecture.QiC60SharedEdgeV722
open KUOS.Architecture.QiC60SharedEdgeV7104
open KUOS.Architecture.QiC60SharedEdgeV7103
open KUOS.Architecture.QiC60SharedEdgeV701
open KUOS.Architecture.QiC60SharedEdgeV7102
open KUOS.Architecture.QiC60SharedEdgeV7101
open CategoryTheory
open Kuu.F112.Physical
open KUOS.Architecture.QiC60SharedEdgeV623
open KUOS.Architecture.QiC60SharedEdgeV658
open KUOS.Architecture.QiC60SharedEdgeV685
open KUOS.Architecture.QiC60SharedEdgeV688
open KUOS.Architecture.QiC60SharedEdgeV691
open KUOS.Architecture.QiC60SharedEdgeV695
open KUOS.Architecture.QiC60SharedEdgeV700
open KUOS.Architecture.QiC60SharedEdgeV706
open KUOS.Architecture.QiC60SharedEdgeV707
open KUOS.Architecture.QiC60SharedEdgeV708
open KUOS.Architecture.QiC60SharedEdgeV795
open KUOS.Architecture.QiC60SharedEdgeV796
open KUOS.Architecture.QiC60SharedEdgeV7100
set_option backward.isDefEq.respectTransparency false
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 32768
set_option maxHeartbeats 5000000
noncomputable section




local notation "D₉" => selectedV7103Omega
local notation "Z₉" => SelectedV7103Cell
variable {a b : Fin 9}


local notation "W₁" => SelectedV7109Total
local notation "B₁" => selectedV7109Ops
local notation "J₁" => SelectedV7103Pair × List SelectedV7102Root



section Factor
variable {A B : Type} [Groupoid.{0} A] [Groupoid.{0} B] (F : A ⥤ B)

structure SelectedV7112Path where
  base : B
  point : A
  link : base ⟶ F.obj point

local notation "P₂" => SelectedV7112Path F

@[reducible]
def selectedV7112Group : Groupoid.{0} (P₂) where
  Hom u v := u.point ⟶ v.point
  id u := 𝟙 u.point
  comp f g := f ≫ g
  inv f := Groupoid.inv f
  id_comp f := Category.id_comp f
  comp_id f := Category.comp_id f
  assoc f g k := Category.assoc f g k
  inv_comp f := Groupoid.inv_comp f
  comp_inv f := Groupoid.comp_inv f

attribute [local instance] selectedV7112Group

def selectedV7112In : A ⥤ P₂ where
  obj x := ⟨F.obj x,x,𝟙 _⟩
  map f := f
  map_id _ := rfl
  map_comp _ _ := rfl

def selectedV7112Out : P₂ ⥤ A where
  obj u := u.point
  map f := f
  map_id _ := rfl
  map_comp _ _ := rfl

def selectedV7112Project : P₂ ⥤ B where
  obj u := u.base
  map {u v} f := u.link ≫ F.map (show u.point ⟶ v.point from f) ≫ inv v.link
  map_id u := by
    change u.link ≫ F.map (𝟙 u.point) ≫ inv u.link = _
    simp
  map_comp {u v w} f g := by
    let r : u.point ⟶ v.point := f
    let s : v.point ⟶ w.point := g
    change u.link ≫ F.map (r ≫ s) ≫ inv w.link =
      (u.link ≫ F.map r ≫ inv v.link) ≫ v.link ≫ F.map s ≫ inv w.link
    simp [Category.assoc]

def selectedV7112Retract : selectedV7112Out F ⋙ selectedV7112In F ≅ 𝟭 (P₂) :=
  NatIso.ofComponents (fun x =>
    { hom := 𝟙 x.point
      inv := 𝟙 x.point
      hom_inv_id := Category.id_comp (𝟙 x.point)
      inv_hom_id := Category.id_comp (𝟙 x.point) })
    (by
      intro x y f
      change (show x.point ⟶ y.point from f) ≫ 𝟙 y.point = 𝟙 x.point ≫ (show x.point ⟶ y.point from f)
      simp)

def selectedV7112Equivalence : A ≌ P₂ where
  functor := selectedV7112In F
  inverse := selectedV7112Out F
  unitIso := Iso.refl _
  counitIso := selectedV7112Retract F
  functor_unitIso_comp x := Category.id_comp (𝟙 x)

theorem selectedV7112Factor : selectedV7112In F ⋙ selectedV7112Project F = F := by
  refine CategoryTheory.Functor.ext (fun _ => rfl) ?_
  intro x y f
  change 𝟙 (F.obj x) ≫ F.map f ≫ inv (𝟙 (F.obj y)) = eqToHom rfl ≫ F.map f ≫ eqToHom rfl
  simp

theorem selectedV7112IsoLift (u : P₂) (b : B) (f : b ⟶ u.base) :
    ∃ v : P₂, ∃ p : v.base = b, ∃ g : v ⟶ u, (selectedV7112Project F).map g = eqToHom p ≫ f := by
  let v : P₂ := ⟨b,u.point,f ≫ u.link⟩
  refine ⟨v,rfl,𝟙 u.point,?_⟩
  change (f ≫ u.link) ≫ F.map (𝟙 u.point) ≫ inv u.link = 𝟙 b ≫ f
  simp

structure SelectedV7112Fibre (b : B) where
  point : A
  link : b ⟶ F.obj point

variable (b : B)
local notation "H₂" => SelectedV7112Fibre F b

def SelectedV7112Hom (u v : H₂) := {f : u.point ⟶ v.point // u.link ≫ F.map f = v.link}

@[reducible]
def selectedV7112FibreGroup : Groupoid.{0} (H₂) where
  Hom := SelectedV7112Hom F b
  id u := ⟨𝟙 _,by simp⟩
  comp {u v w} f g := ⟨f.val ≫ g.val,by rw [F.map_comp,← Category.assoc,f.property,g.property]⟩
  inv {u v} f := ⟨inv f.val,by
    rw [← f.property,Category.assoc,← F.map_comp,IsIso.hom_inv_id,F.map_id,Category.comp_id]⟩
  id_comp f := Subtype.ext (Category.id_comp f.val)
  comp_id f := Subtype.ext (Category.comp_id f.val)
  assoc f g k := Subtype.ext (Category.assoc f.val g.val k.val)
  inv_comp f := Subtype.ext (IsIso.inv_hom_id f.val)
  comp_inv f := Subtype.ext (IsIso.hom_inv_id f.val)

attribute [local instance] selectedV7112FibreGroup

def selectedV7112Include : H₂ ⥤ P₂ where
  obj x := ⟨b,x.point,x.link⟩
  map f := f.val
  map_id _ := rfl
  map_comp _ _ := rfl

theorem selectedV7112Vertical (u v : H₂) (f : u.point ⟶ v.point) :
    (selectedV7112Project F).map (show (selectedV7112Include F b).obj u ⟶
      (selectedV7112Include F b).obj v from f) = 𝟙 b ↔ u.link ≫ F.map f = v.link := by
  change u.link ≫ F.map f ≫ inv v.link = 𝟙 b ↔ _
  rw [← cancel_mono v.link]
  simp [Category.assoc]

def selectedV7112Strict (u : P₂) (p : u.base = b) : H₂ :=
  ⟨u.point,eqToHom p.symm ≫ u.link⟩

theorem selectedV7112StrictObj (u : P₂) (p : u.base = b) :
    (selectedV7112Include F b).obj (selectedV7112Strict F b u p) = u := by
  obtain ⟨a,x,l⟩ := u
  change a = b at p
  subst a
  change SelectedV7112Path.mk F b x (𝟙 b ≫ l) = _
  rw [Category.id_comp]

theorem selectedV7112StrictInj :
    Function.Injective (selectedV7112Include F b).obj := by
  rintro ⟨x,l⟩ ⟨y,k⟩ e
  obtain ⟨_,p,q⟩ := SelectedV7112Path.mk.inj e
  subst y
  rw [eq_of_heq q]

def selectedV7112Derived := CategoryTheory.nerve (H₂)

variable (J : Type) [Category.{0} J]

structure SelectedV7112Cone where
  object : J ⥤ A
  link : (CategoryTheory.Functor.const J).obj b ⟶ object ⋙ F

def selectedV7112Forget : H₂ ⥤ A where
  obj u := u.point
  map f := f.val
  map_id _ := rfl
  map_comp _ _ := rfl

def selectedV7112Cone (T : J ⥤ H₂) : SelectedV7112Cone F b J where
  object := T ⋙ selectedV7112Forget F b
  link := { app := fun i => (T.obj i).link
            naturality := by
              intro i j f
              exact (Category.id_comp _).trans (T.map f).property.symm }

def selectedV7112Lift (z : SelectedV7112Cone F b J) : J ⥤ H₂ where
  obj i := ⟨z.object.obj i,z.link.app i⟩
  map {i j} f := ⟨z.object.map f,(z.link.naturality f).symm.trans (Category.id_comp _)⟩
  map_id i := Subtype.ext (z.object.map_id i)
  map_comp f g := Subtype.ext (z.object.map_comp f g)

def selectedV7112Represent : (J ⥤ H₂) ≃ SelectedV7112Cone F b J where
  toFun := selectedV7112Cone F b J
  invFun := selectedV7112Lift F b J
  left_inv _ := rfl
  right_inv _ := rfl

theorem selectedV7112Universal (z : SelectedV7112Cone F b J) :
    ∃! T : J ⥤ H₂, selectedV7112Cone F b J T = z :=
  ⟨selectedV7112Lift F b J z,rfl,fun _ t => (selectedV7112Represent F b J).injective t⟩
end Factor

#print axioms SelectedV7112Path
#print axioms selectedV7112Group
#print axioms selectedV7112In
#print axioms selectedV7112Out
#print axioms selectedV7112Project
#print axioms selectedV7112Retract
#print axioms selectedV7112Equivalence
#print axioms selectedV7112Factor
#print axioms selectedV7112IsoLift
#print axioms SelectedV7112Fibre
#print axioms SelectedV7112Hom
#print axioms selectedV7112FibreGroup
#print axioms selectedV7112Include
#print axioms selectedV7112Vertical
#print axioms selectedV7112Strict
#print axioms selectedV7112StrictObj
#print axioms selectedV7112StrictInj
#print axioms selectedV7112Derived
#print axioms SelectedV7112Cone
#print axioms selectedV7112Forget
#print axioms selectedV7112Cone
#print axioms selectedV7112Lift
#print axioms selectedV7112Represent
#print axioms selectedV7112Universal
end
end KUOS.Architecture.QiC60SharedEdgeV7112
