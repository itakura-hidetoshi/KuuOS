import KUOS.Architecture.QiC60RootPullbackV7_110

/-! Frame descent, groupoid fibres and higher natural families.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV7111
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


section Frames
variable (A B : SelectedV688Vertex a b) (d : Nat)
local notation "G₁" => selectedV7101Global A B
local notation "R₁" => SelectedV7106Frame
variable (u v : G₁)
local notation "S₁" => fun ρ => SelectedV7110Slice A B d ρ u v
local notation "H₁" => SelectedV7103Hom (selectedV7109Point A B d u) (selectedV7109Point A B d v)

def selectedV7111Change (ρ σ : R₁) : (S₁) ρ ≃ (S₁) σ :=
  (selectedV7110Decode A B d ρ u v).trans (selectedV7110Decode A B d σ u v).symm

theorem selectedV7111Decode (ρ σ : R₁) (x : (S₁) ρ) :
    selectedV7110Decode A B d σ u v (selectedV7111Change A B d u v ρ σ x) =
      selectedV7110Decode A B d ρ u v x :=
  (selectedV7110Decode A B d σ u v).apply_symm_apply _

theorem selectedV7111Preserve (ρ σ : R₁) (x : (S₁) ρ) :
    (selectedV7111Change A B d u v ρ σ x).val.five = x.val.five := by
  have h := congrArg Subtype.val (selectedV7111Decode A B d u v ρ σ x)
  exact h

theorem selectedV7111Unique (ρ σ : R₁) (x : (S₁) ρ) (y : (S₁) σ) :
    x.val.five = y.val.five ↔ selectedV7111Change A B d u v ρ σ x = y := by
  constructor
  · intro h
    exact Subtype.ext (selectedV7110Joint
      ((selectedV7111Change A B d u v ρ σ x).property.1.trans y.property.1.symm)
      ((selectedV7111Preserve A B d u v ρ σ x).trans h))
  · rintro rfl
    exact (selectedV7111Preserve A B d u v ρ σ x).symm

theorem selectedV7111Identity (ρ : R₁) (x : (S₁) ρ) :
    selectedV7111Change A B d u v ρ ρ x = x :=
  (selectedV7111Unique A B d u v ρ ρ x x).mp rfl

theorem selectedV7111Cocycle (ρ σ τ : R₁) (x : (S₁) ρ) :
    selectedV7111Change A B d u v σ τ (selectedV7111Change A B d u v ρ σ x) =
      selectedV7111Change A B d u v ρ τ x :=
  (selectedV7111Unique A B d u v σ τ _ _).mp
    ((selectedV7111Preserve A B d u v ρ σ x).trans (selectedV7111Preserve A B d u v ρ τ x).symm)

theorem selectedV7111Descent {I : Type} [Nonempty I] (r : I → R₁) (z : ∀ i, (S₁) (r i)) :
    (∀ i j, selectedV7111Change A B d u v (r i) (r j) (z i) = z j) ↔
    ∃! f : u ⟶ v, ∀ i, selectedV7110Decode A B d (r i) u v (z i) =
      selectedV7109Encode A B d u v f := by
  obtain ⟨k⟩ := ‹Nonempty I›
  constructor
  · intro p
    obtain ⟨f,e⟩ := (selectedV7109Full A B d u v).2 (selectedV7110Decode A B d (r k) u v (z k))
    refine ⟨f,?_,fun g q => (selectedV7109Full A B d u v).1 ((q k).symm.trans e.symm)⟩
    intro i
    exact (congrArg (selectedV7110Decode A B d (r i) u v) (p k i).symm).trans
      ((selectedV7111Decode A B d u v _ _ _).trans e.symm)
  · rintro ⟨f,p,_⟩ i j
    apply (selectedV7110Decode A B d (r j) u v).injective
    exact (selectedV7111Decode A B d u v _ _ _).trans ((p i).trans (p j).symm)

theorem selectedV7111Factor {Y : Type} (F : ∀ ρ, (S₁) ρ → Y) :
    (∀ ρ σ x, F σ (selectedV7111Change A B d u v ρ σ x) = F ρ x) ↔
    ∃! g : (H₁) → Y, ∀ ρ x, g (selectedV7110Decode A B d ρ u v x) = F ρ x := by
  obtain ⟨r⟩ := selectedV7106Available
  constructor
  · intro p
    let e := selectedV7110Decode A B d r u v
    refine ⟨fun y => F r (e.symm y),fun ρ x => p ρ r x,?_⟩
    intro g q
    funext y
    exact (congrArg g (e.apply_symm_apply y).symm).trans (q r _)
  · rintro ⟨g,p,_⟩ ρ σ x
    rw [← p,← p ρ x,selectedV7111Decode]

def SelectedV7111Family :=
  {x : ∀ ρ, (S₁) ρ // ∀ ρ σ, selectedV7111Change A B d u v ρ σ (x ρ) = x σ}

def selectedV7111All : (u ⟶ v) ≃ SelectedV7111Family A B d u v := by
  let k (f : u ⟶ v) (ρ : R₁) :=
    (selectedV7110Decode A B d ρ u v).symm (selectedV7109Encode A B d u v f)
  have e (f : u ⟶ v) (ρ : R₁) : selectedV7110Decode A B d ρ u v (k f ρ) =
      selectedV7109Encode A B d u v f :=
    (selectedV7110Decode A B d ρ u v).apply_symm_apply _
  have p (f : u ⟶ v) (ρ σ : R₁) : selectedV7111Change A B d u v ρ σ (k f ρ) = k f σ := by
    apply (selectedV7110Decode A B d σ u v).injective
    rw [selectedV7111Decode,e,e]
  refine Equiv.ofBijective (fun f => ⟨k f,p f⟩) ⟨?_,?_⟩
  · intro f g h
    obtain ⟨r⟩ := selectedV7106Available
    have t : k f r = k g r := congrFun (congrArg Subtype.val h) r
    exact (selectedV7109Full A B d u v).1
      ((e f r).symm.trans ((congrArg (selectedV7110Decode A B d r u v) t).trans (e g r)))
  · intro z
    obtain ⟨f,q,_⟩ := (selectedV7111Descent A B d u v id z.val).mp z.property
    refine ⟨f,Subtype.ext ?_⟩
    funext ρ
    exact (selectedV7110Decode A B d ρ u v).injective ((e f ρ).trans (q ρ).symm)

theorem selectedV7111Five (U V : SelectedV685Global A.steps B.steps) :
    Nonempty ((U ⟶ V) ≃ SelectedV7111Family A B d
      ((selectedV688GlobalSingle A B).obj U) ((selectedV688GlobalSingle A B).obj V)) := by
  obtain ⟨e⟩ := selectedV691GlobalRecovery (A := A) (B := B) U V
  exact ⟨e.trans (selectedV7111All A B d _ _)⟩
end Frames

section IsoComma
open Simplicial ComposableArrows
attribute [local instance] selectedV7109Group
variable {C : Type} [Category.{0} C] {x y : C}
local notation "M₁" => SelectedV7109Fibre
local notation "A₁" => Core (ComposableArrows C 1)

def selectedV7111Forget (x y : C) : M₁ x y ⥤ A₁ where
  obj u := ⟨u.arrow⟩
  map f := ⟨f.val⟩
  map_id u := by
    apply Core.hom_ext
    apply hom_ext₁
    · exact (show SelectedV7109Lift u u from 𝟙 u).property.1.trans u.source.inv_hom_id
    · exact (show SelectedV7109Lift u u from 𝟙 u).property.2.trans u.target.inv_hom_id
  map_comp {u v w} f g := by
    apply Core.hom_ext
    apply hom_ext₁
    · change app' (show SelectedV7109Lift u w from f ≫ g).val.hom 0 =
        app' f.val.hom 0 ≫ app' g.val.hom 0
      rw [(show SelectedV7109Lift u w from f ≫ g).property.1,f.property.1,g.property.1]
      simp
    · change app' (show SelectedV7109Lift u w from f ≫ g).val.hom 1 =
        app' f.val.hom 1 ≫ app' g.val.hom 1
      rw [(show SelectedV7109Lift u w from f ≫ g).property.2,f.property.2,g.property.2]
      simp

variable (K : Type) [Category.{0} K]

structure SelectedV7111Cone (x y : C) where
  diagram : K ⥤ A₁
  left : ∀ k, x ≅ (diagram.obj k).of.left
  right : ∀ k, y ≅ (diagram.obj k).of.right
  along : ∀ {i j} (f : i ⟶ j),
    app' (diagram.map f).iso.hom 0 = (left i).inv ≫ (left j).hom ∧
    app' (diagram.map f).iso.hom 1 = (right i).inv ≫ (right j).hom

def selectedV7111Cone (F : K ⥤ M₁ x y) : SelectedV7111Cone K x y where
  diagram := F ⋙ selectedV7111Forget x y
  left k := (F.obj k).source
  right k := (F.obj k).target
  along f := (F.map f).property

def selectedV7111Lift (z : SelectedV7111Cone K x y) : K ⥤ M₁ x y where
  obj i := ⟨(z.diagram.obj i).of,z.left i,z.right i⟩
  map f := ⟨(z.diagram.map f).iso,z.along f⟩
  map_id _ := selectedV7110Thin _ _
  map_comp _ _ := selectedV7110Thin _ _

def selectedV7111Represent (x y : C) : (K ⥤ M₁ x y) ≃ SelectedV7111Cone K x y where
  toFun := selectedV7111Cone K
  invFun := selectedV7111Lift K
  left_inv _ := rfl
  right_inv _ := rfl

theorem selectedV7111Universal (z : SelectedV7111Cone K x y) :
    ∃! F : K ⥤ M₁ x y, selectedV7111Cone K F = z :=
  ⟨selectedV7111Lift K z,rfl,fun _ h => (selectedV7111Represent K x y).injective h⟩

def selectedV7111Pull {J : Type} [Category.{0} J] (P : J ⥤ K)
    (z : SelectedV7111Cone K x y) : SelectedV7111Cone J x y where
  diagram := P ⋙ z.diagram
  left i := z.left (P.obj i)
  right i := z.right (P.obj i)
  along f := z.along (P.map f)

theorem selectedV7111Natural {J : Type} [Category.{0} J] (P : J ⥤ K)
    (F : K ⥤ M₁ x y) :
    selectedV7111Cone J (P ⋙ F) = selectedV7111Pull K P (selectedV7111Cone K F) := rfl

def selectedV7111IsoFibre (x y : C) : SSet.{0} where
  obj n := SelectedV7111Cone (Fin (n.unop.len+1)) x y
  map f := TypeCat.ofHom (selectedV7111Pull _ (SimplexCategory.toCat.map f.unop).toFunctor)
  map_id _ := rfl
  map_comp _ _ := rfl

def selectedV7111Comparison (x y : C) :
    selectedV7109Mapping x y ≅ selectedV7111IsoFibre x y where
  hom := { app := fun _ => TypeCat.ofHom (selectedV7111Cone _)
           naturality := fun _ _ _ => rfl }
  inv := { app := fun _ => TypeCat.ofHom (selectedV7111Lift _)
           naturality := fun _ _ _ => rfl }
  hom_inv_id := rfl
  inv_hom_id := rfl

theorem selectedV7111FibreRead (x y : C) :
    ∃ i : selectedV7107Space (x ⟶ y) ⟶ selectedV7111IsoFibre x y,
    ∃ r : selectedV7111IsoFibre x y ⟶ selectedV7107Space (x ⟶ y),
      i ≫ r = 𝟙 _ ∧ Nonempty (SSet.Homotopy (r ≫ i) (𝟙 _)) := by
  let e := selectedV7111Comparison x y
  refine ⟨selectedV7110Write x y ≫ e.hom,e.inv ≫ selectedV7110Read x y,?_,?_⟩
  · rw [Category.assoc,Iso.hom_inv_id_assoc,selectedV7110Retract]
  · have h := selectedV7110FamilyHomotopy e.inv e.hom
    rw [e.inv_hom_id] at h
    rw [Category.assoc]
    exact ⟨h⟩

theorem selectedV7111Exact (x y : C) (n : SimplexCategoryᵒᵖ) :
    IsEmpty ((selectedV7111IsoFibre x y).obj n) ↔ IsEmpty (x ⟶ y) := by
  let e := selectedV7111Comparison x y
  rw [← selectedV7110Empty x y n]
  exact ⟨fun p => ⟨fun u => p.false (e.hom.app n u)⟩,fun p => ⟨fun u => p.false (e.inv.app n u)⟩⟩
end IsoComma

#print axioms selectedV7111Change
#print axioms selectedV7111Decode
#print axioms selectedV7111Preserve
#print axioms selectedV7111Unique
#print axioms selectedV7111Identity
#print axioms selectedV7111Cocycle
#print axioms selectedV7111Descent
#print axioms selectedV7111Factor
#print axioms SelectedV7111Family
#print axioms selectedV7111All
#print axioms selectedV7111Five
#print axioms selectedV7111Forget
#print axioms SelectedV7111Cone
#print axioms selectedV7111Cone
#print axioms selectedV7111Lift
#print axioms selectedV7111Represent
#print axioms selectedV7111Universal
#print axioms selectedV7111Pull
#print axioms selectedV7111Natural
#print axioms selectedV7111IsoFibre
#print axioms selectedV7111Comparison
#print axioms selectedV7111FibreRead
#print axioms selectedV7111Exact
end
end KUOS.Architecture.QiC60SharedEdgeV7111
