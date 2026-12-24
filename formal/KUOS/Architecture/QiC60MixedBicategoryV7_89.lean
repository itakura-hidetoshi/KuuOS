import KUOS.Architecture.QiC60MixedBialgebrasV7_88

/-! Horizontal composition on the actual mixed Eilenberg–Moore hom categories.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV789
open KUOS.Architecture.QiC60SharedEdgeV788
open KUOS.Architecture.QiC60SharedEdgeV735
open KUOS.Architecture.QiC60SharedEdgeV734
open KUOS.DependentOriginationExactUniversalLabelledBiequivalenceV4_89
open KUOS.Architecture.QiC60SharedEdgeV787
open KUOS.Architecture.QiC60SharedEdgeV786
open KUOS.Architecture.QiC60SharedEdgeV785
open KUOS.Architecture.QiC60SharedEdgeV729
open KUOS.Architecture.QiC60SharedEdgeV784
open KUOS.Architecture.QiC60SharedEdgeV728
open KUOS.Architecture.QiC60SharedEdgeV727
open KUOS.Architecture.QiC60SharedEdgeV726
open KUOS.Architecture.QiC60SharedEdgeV725
open KUOS.Architecture.QiC60SharedEdgeV717
open KUOS.Architecture.QiC60SharedEdgeV724
open KUOS.Architecture.QiC60SharedEdgeV716
open KUOS.Architecture.QiC60SharedEdgeV715
open KUOS.Architecture.QiC60SharedEdgeV723
open KUOS.Architecture.QiC60SharedEdgeV722
open KUOS.Architecture.QiC60SharedEdgeV721
open KUOS.Architecture.QiC60SharedEdgeV667
open KUOS.Architecture.QiC60SharedEdgeV709
open KUOS.Architecture.QiC60SharedEdgeV710
open KUOS.Architecture.QiC60SharedEdgeV711
open KUOS.Architecture.QiC60SharedEdgeV712
open KUOS.Architecture.QiC60SharedEdgeV713
open KUOS.Architecture.QiC60SharedEdgeV714
open CategoryTheory
open KUOS.Architecture.QiC60SharedEdgeV720
open KUOS.Architecture.QiC60SharedEdgeV719
open KUOS.Architecture.QiC60SharedEdgeV695
open KUOS.Architecture.QiC60SharedEdgeV696
open KUOS.Architecture.QiC60SharedEdgeV718
open Kuu.F112.Physical
open KUOS.Architecture.QiC60SharedEdgeV621
open KUOS.Architecture.QiC60SharedEdgeV622
open KUOS.Architecture.QiC60SharedEdgeV623
open KUOS.Architecture.QiC60SharedEdgeV665
open KUOS.Architecture.QiC60SharedEdgeV671
open KUOS.Architecture.QiC60SharedEdgeV677
open KUOS.Architecture.QiC60SharedEdgeV685
open KUOS.Architecture.QiC60SharedEdgeV688
open KUOS.Architecture.QiC60SharedEdgeV689
open KUOS.Architecture.QiC60SharedEdgeV699
open KUOS.Architecture.QiC60SharedEdgeV700
open KUOS.Architecture.QiC60SharedEdgeV701
open KUOS.Architecture.QiC60SharedEdgeV702
open KUOS.Architecture.QiC60SharedEdgeV703
open KUOS.Architecture.QiC60SharedEdgeV690
open KUOS.Architecture.QiC60SharedEdgeV704
open KUOS.Architecture.QiC60SharedEdgeV706
open KUOS.Architecture.QiC60SharedEdgeV707
open KUOS.Architecture.QiC60SharedEdgeV708
open KUOS.Architecture.QiC60SharedEdgeV656N
open CategoryTheory.Limits
set_option backward.isDefEq.respectTransparency false
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 32768
set_option maxHeartbeats 64000000
noncomputable section
open scoped CategoryTheory.Bicategory

variable {a b : Fin 9}

structure SelectedV789Vertex (a b : Fin 9) where
  base : SelectedV726Vertex a b

abbrev SelectedV789Hom (P Q : SelectedV789Vertex a b) :=
  (selectedV788LiftC P.base.val Q.base.val).Coalgebra

def selectedV789Forget (P Q : SelectedV789Vertex a b) :
    SelectedV789Hom P Q ⥤ (P.base ⟶ Q.base) :=
  selectedV788Forget P.base.val Q.base.val

def selectedV789Full (P Q : SelectedV789Vertex a b) :
    (selectedV789Forget P Q).FullyFaithful :=
  selectedV788Full P.base.val Q.base.val

/-- Both actions are recovered on the very same underlying descent object. -/
def selectedV789Pack (P Q : SelectedV789Vertex a b) (Z : P.base ⟶ Q.base) :
    SelectedV789Hom P Q := by
  let A := P.base.val
  let B := Q.base.val
  letI := (selectedV728Zero A B Z.val).mpr Z.property
  letI := (selectedV785Zero A B Z.val).mpr Z.property
  exact selectedV788Mixed A B
    (selectedV729Algebra A B Z.val (inv ((selectedV728Adjunction A B).unit.app Z.val)))
    (inv ((selectedV784Adj A B).counit.app Z.val))

theorem selectedV789Underlying (P Q : SelectedV789Vertex a b) (Z : P.base ⟶ Q.base) :
    (selectedV789Forget P Q).obj (selectedV789Pack P Q Z) = Z := rfl

theorem selectedV789Ext (P Q : SelectedV789Vertex a b) {X Y : SelectedV789Hom P Q}
    {f g : X ⟶ Y} (h : (selectedV789Forget P Q).map f = (selectedV789Forget P Q).map g) :
    f = g := (selectedV789Full P Q).map_injective h

def selectedV789Cell (P Q : SelectedV789Vertex a b) (X Y : SelectedV789Hom P Q)
    (f : (selectedV789Forget P Q).obj X ⟶ (selectedV789Forget P Q).obj Y) : X ⟶ Y :=
  (selectedV789Full P Q).preimage f

theorem selectedV789Unique (P Q : SelectedV789Vertex a b) (X Y : SelectedV789Hom P Q)
    (f : (selectedV789Forget P Q).obj X ⟶ (selectedV789Forget P Q).obj Y) :
    ∃! g : X ⟶ Y, (selectedV789Forget P Q).map g = f :=
  ⟨selectedV789Cell P Q X Y f,rfl,fun _ h => selectedV789Ext P Q h⟩

def selectedV789Iso (P Q : SelectedV789Vertex a b) (X Y : SelectedV789Hom P Q)
    (i : (selectedV789Forget P Q).obj X ≅ (selectedV789Forget P Q).obj Y) : X ≅ Y where
  hom := selectedV789Cell P Q X Y i.hom
  inv := selectedV789Cell P Q Y X i.inv
  hom_inv_id := by apply selectedV789Ext P Q; exact i.hom_inv_id
  inv_hom_id := by apply selectedV789Ext P Q; exact i.inv_hom_id

def selectedV789Id (P : SelectedV789Vertex a b) : SelectedV789Hom P P :=
  selectedV789Pack P P (𝟙 P.base)

def selectedV789Comp (P Q R : SelectedV789Vertex a b)
    (X : SelectedV789Hom P Q) (Y : SelectedV789Hom Q R) : SelectedV789Hom P R :=
  selectedV789Pack P R ((selectedV789Forget P Q).obj X ≫ (selectedV789Forget Q R).obj Y)

theorem selectedV789Horizontal (P Q R : SelectedV789Vertex a b)
    (X : SelectedV789Hom P Q) (Y : SelectedV789Hom Q R) :
    (selectedV789Comp P Q R X Y).A.A =
      selectedV724Object P.base.val Q.base.val R.base.val X.A.A Y.A.A := rfl

theorem selectedV789Closed (P Q R : SelectedV789Vertex a b)
    (X : SelectedV789Hom P Q) (Y : SelectedV789Hom Q R) :
    selectedV720Zero P.base.val R.base.val (selectedV789Comp P Q R X Y).A.A.family
      (selectedV789Comp P Q R X Y).A.A.glue :=
  (selectedV724Zero P.base.val Q.base.val R.base.val X.A.A Y.A.A).mpr
    ⟨((selectedV789Forget P Q).obj X).property,((selectedV789Forget Q R).obj Y).property⟩

instance selectedV789Bicategory : Bicategory.{0,0} (SelectedV789Vertex a b) where
  Hom := SelectedV789Hom
  id := selectedV789Id
  comp := fun {P Q R} => selectedV789Comp P Q R
  homCategory P Q := inferInstanceAs (Category.{0} (SelectedV789Hom P Q))
  whiskerLeft := fun {P Q R} X {Y Z} f =>
    selectedV789Cell P R (selectedV789Comp P Q R X Y) (selectedV789Comp P Q R X Z)
      ((selectedV789Forget P Q).obj X ◁ (selectedV789Forget Q R).map f)
  whiskerRight := fun {P Q R} {X Y} f Z =>
    selectedV789Cell P R (selectedV789Comp P Q R X Z) (selectedV789Comp P Q R Y Z)
      ((selectedV789Forget P Q).map f ▷ (selectedV789Forget Q R).obj Z)
  associator := fun {P Q R S} X Y Z =>
    selectedV789Iso P S (selectedV789Comp P R S (selectedV789Comp P Q R X Y) Z)
      (selectedV789Comp P Q S X (selectedV789Comp Q R S Y Z))
      (Bicategory.associator ((selectedV789Forget P Q).obj X)
        ((selectedV789Forget Q R).obj Y) ((selectedV789Forget R S).obj Z))
  leftUnitor := fun {P Q} X => selectedV789Iso P Q
    (selectedV789Comp P P Q (selectedV789Id P) X) X
    (Bicategory.leftUnitor ((selectedV789Forget P Q).obj X))
  rightUnitor := fun {P Q} X => selectedV789Iso P Q
    (selectedV789Comp P Q Q X (selectedV789Id Q)) X
    (Bicategory.rightUnitor ((selectedV789Forget P Q).obj X))
  whiskerLeft_id := fun {P Q R} X Y => by
    apply selectedV789Ext P R
    exact Bicategory.whiskerLeft_id ((selectedV789Forget P Q).obj X) ((selectedV789Forget Q R).obj Y)
  whiskerLeft_comp := fun {P Q R} X {_ _ _} f g => by
    apply selectedV789Ext P R
    exact Bicategory.whiskerLeft_comp ((selectedV789Forget P Q).obj X) ((selectedV789Forget Q R).map f) ((selectedV789Forget Q R).map g)
  id_whiskerLeft := fun {P Q} {_ _} f => by
    apply selectedV789Ext P Q
    exact Bicategory.id_whiskerLeft ((selectedV789Forget P Q).map f)
  comp_whiskerLeft := fun {P Q R S} X Y {_ _} f => by
    apply selectedV789Ext P S
    exact Bicategory.comp_whiskerLeft ((selectedV789Forget P Q).obj X) ((selectedV789Forget Q R).obj Y) ((selectedV789Forget R S).map f)
  id_whiskerRight := fun {P Q R} X Y => by
    apply selectedV789Ext P R
    exact Bicategory.id_whiskerRight ((selectedV789Forget P Q).obj X) ((selectedV789Forget Q R).obj Y)
  comp_whiskerRight := fun {P Q R} {_ _ _} f g Y => by
    apply selectedV789Ext P R
    exact Bicategory.comp_whiskerRight ((selectedV789Forget P Q).map f) ((selectedV789Forget P Q).map g) ((selectedV789Forget Q R).obj Y)
  whiskerRight_id := fun {P Q} {_ _} f => by
    apply selectedV789Ext P Q
    exact Bicategory.whiskerRight_id ((selectedV789Forget P Q).map f)
  whiskerRight_comp := fun {P Q R S} {_ _} f Y Z => by
    apply selectedV789Ext P S
    exact Bicategory.whiskerRight_comp ((selectedV789Forget P Q).map f) ((selectedV789Forget Q R).obj Y) ((selectedV789Forget R S).obj Z)
  whisker_assoc := fun {P Q R S} X {_ _} f Z => by
    apply selectedV789Ext P S
    exact Bicategory.whisker_assoc ((selectedV789Forget P Q).obj X) ((selectedV789Forget Q R).map f) ((selectedV789Forget R S).obj Z)
  whisker_exchange := fun {P Q R} {_ _ _ _} f g => by
    apply selectedV789Ext P R
    exact Bicategory.whisker_exchange ((selectedV789Forget P Q).map f) ((selectedV789Forget Q R).map g)
  pentagon := fun {P Q R S T} W X Y Z => by
    apply selectedV789Ext P T
    exact Bicategory.pentagon ((selectedV789Forget P Q).obj W) ((selectedV789Forget Q R).obj X) ((selectedV789Forget R S).obj Y) ((selectedV789Forget S T).obj Z)
  triangle := fun {P Q R} X Y => by
    apply selectedV789Ext P R
    exact Bicategory.triangle ((selectedV789Forget P Q).obj X) ((selectedV789Forget Q R).obj Y)

def selectedV789Projection (a b : Fin 9) :
    Pseudofunctor (SelectedV789Vertex a b) (SelectedV726Vertex a b) where
  toPrelaxFunctor := PrelaxFunctor.mkOfHomFunctors
    (fun P : SelectedV789Vertex a b => P.base) selectedV789Forget
  mapId _ := Iso.refl _
  mapComp _ _ := Iso.refl _
  map₂_whisker_left := fun {P Q R} X {_ _} g =>
    (Pseudofunctor.id (SelectedV726Vertex a b)).map₂_whisker_left ((selectedV789Forget P Q).obj X) ((selectedV789Forget Q R).map g)
  map₂_whisker_right := fun {P Q R} {_ _} f Y =>
    (Pseudofunctor.id (SelectedV726Vertex a b)).map₂_whisker_right ((selectedV789Forget P Q).map f) ((selectedV789Forget Q R).obj Y)
  map₂_associator := fun {P Q R S} X Y Z =>
    (Pseudofunctor.id (SelectedV726Vertex a b)).map₂_associator ((selectedV789Forget P Q).obj X) ((selectedV789Forget Q R).obj Y) ((selectedV789Forget R S).obj Z)
  map₂_left_unitor := fun {P Q} X =>
    (Pseudofunctor.id (SelectedV726Vertex a b)).map₂_left_unitor ((selectedV789Forget P Q).obj X)
  map₂_right_unitor := fun {P Q} X =>
    (Pseudofunctor.id (SelectedV726Vertex a b)).map₂_right_unitor ((selectedV789Forget P Q).obj X)

theorem selectedV789Local (P Q : SelectedV789Vertex a b) :
    ((selectedV789Projection a b).mapFunctor P Q).IsEquivalence :=
  selectedV788Equivalence P.base.val Q.base.val

def selectedV789Equiv (P Q : SelectedV789Vertex a b) :
    CategoryTheory.Equivalence (P ⟶ Q) (P.base ⟶ Q.base) := by
  letI := selectedV789Local P Q
  exact ((selectedV789Projection a b).mapFunctor P Q).asEquivalence

def selectedV789Whitehead (a b : Fin 9) :
    WhiteheadBiequivalenceData (SelectedV789Vertex a b) (SelectedV726Vertex a b) where
  forward := selectedV789Projection a b
  homEquiv := selectedV789Equiv
  homEquiv_functor _ _ := rfl
  object_essentially_surjective Z := ⟨⟨Z⟩,⟨Bicategory.Equivalence.id Z⟩⟩

def selectedV789Global (a b : Fin 9) :
    Pseudofunctor (SelectedV789Vertex a b) (SelectedV717Vertex a b) :=
  (selectedV789Projection a b).comp (selectedV734L0 a b)

def selectedV789Paths (a b : Fin 9) :
    WhiteheadBiequivalenceData (SelectedV789Vertex a b) (SelectedV717Vertex a b) where
  forward := selectedV789Global a b
  homEquiv P Q := (selectedV789Equiv P Q).trans (selectedV735Local P.base Q.base)
  homEquiv_functor _ _ := rfl
  object_essentially_surjective Z := ⟨⟨⟨Z.val⟩⟩,⟨Bicategory.Equivalence.id Z⟩⟩

theorem selectedV789Pentagon {P Q R S T : SelectedV789Vertex a b}
    (W : P ⟶ Q) (X : Q ⟶ R) (Y : R ⟶ S) (Z : S ⟶ T) :
    (α_ W X Y).hom ▷ Z ≫ (α_ W (X ≫ Y) Z).hom ≫ W ◁ (α_ X Y Z).hom =
      (α_ (W ≫ X) Y Z).hom ≫ (α_ W X (Y ≫ Z)).hom :=
  Bicategory.pentagon W X Y Z

theorem selectedV789Triangle {P Q R : SelectedV789Vertex a b} (X : P ⟶ Q) (Y : Q ⟶ R) :
    (α_ X (𝟙 Q) Y).hom ≫ X ◁ (λ_ Y).hom = (ρ_ X).hom ▷ Y :=
  Bicategory.triangle X Y

theorem selectedV789Boundary (P Q : SelectedV789Vertex a b) (D : SelectedV721Object P.base.val Q.base.val) :
    (¬ ∃ X : P ⟶ Q, X.A.A = D) ↔
      ∃ (s t : Site) (h : s ≤ t) (q : SelectedV623Over t) (e : Edge),
        0 < selectedV720Weight P.base.val Q.base.val D.family D.glue h q e :=
  selectedV788Obstruction P.base.val Q.base.val D

#print axioms SelectedV789Vertex
#print axioms SelectedV789Hom
#print axioms selectedV789Forget
#print axioms selectedV789Full
#print axioms selectedV789Pack
#print axioms selectedV789Underlying
#print axioms selectedV789Ext
#print axioms selectedV789Cell
#print axioms selectedV789Unique
#print axioms selectedV789Iso
#print axioms selectedV789Id
#print axioms selectedV789Comp
#print axioms selectedV789Horizontal
#print axioms selectedV789Closed
#print axioms selectedV789Bicategory
#print axioms selectedV789Projection
#print axioms selectedV789Local
#print axioms selectedV789Equiv
#print axioms selectedV789Whitehead
#print axioms selectedV789Global
#print axioms selectedV789Paths
#print axioms selectedV789Pentagon
#print axioms selectedV789Triangle
#print axioms selectedV789Boundary
end
end KUOS.Architecture.QiC60SharedEdgeV789
