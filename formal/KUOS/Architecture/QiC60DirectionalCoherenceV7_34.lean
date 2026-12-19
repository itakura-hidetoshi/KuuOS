import KUOS.DependentOriginationStrongTransModificationPostcompositionV5_62
import KUOS.Architecture.QiC60BicategoricalIdempotenceV7_33

/-! Transport of the original oplax unit. Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV734
open KUOS.Architecture.QiC60SharedEdgeV733
open KUOS.Architecture.QiC60SharedEdgeV732
open KUOS.Architecture.QiC60SharedEdgeV731
open KUOS.Architecture.QiC60SharedEdgeV730
open KUOS.Architecture.QiC60SharedEdgeV729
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


open scoped CategoryTheory.Bicategory CategoryTheory.Pseudofunctor.StrongTrans
variable {a b : Fin 9}

section
variable {D C : Type} [Bicategory.{0,0} D] [Bicategory.{0,0} C]
variable {F G : Pseudofunctor D C}

def selectedV734Replace (u : F ⟶ G)
    (c : ∀ {P Q : D} (X : P ⟶ Q), F.map X ≫ u.app Q ⟶ u.app P ≫ G.map X)
    (h : ∀ {P Q : D} (X : P ⟶ Q), c X = (u.naturality X).hom) : F ⟶ G where
  app := u.app
  naturality X :=
    { hom := c X
      inv := (u.naturality X).inv
      hom_inv_id := by rw [h, Iso.hom_inv_id]
      inv_hom_id := by rw [h, Iso.inv_hom_id] }
  naturality_naturality := by
    intro P Q X Y f
    simp only [h]
    exact u.naturality_naturality f
  naturality_id := by
    intro P
    simp only [h]
    exact u.naturality_id P
  naturality_comp := by
    intro P Q R X Y
    simp only [h]
    exact u.naturality_comp X Y

end

def selectedV734LeftCell {P Q : SelectedV725Vertex a b} (X : P ⟶ Q) :
    (selectedV731Reflection a b).map X ≫ 𝟙 ((selectedV731Reflection a b).obj Q) ⟶
      𝟙 ((selectedV731Reflection a b).obj P) ≫
        (selectedV731Reflection a b).map ((selectedV732T a b).map X) :=
  let L := selectedV731Reflection a b
  let Y := (selectedV732T a b).map X
  (L.map X ◁ (L.mapId Q).inv) ≫ (L.mapComp X (𝟙 Q)).inv ≫
    L.map₂ ((selectedV732Unit a b).naturality (a := P) (b := Q) X) ≫
    (L.mapComp (𝟙 P) Y).hom ≫ ((L.mapId P).hom ▷ L.map Y)

theorem selectedV734LeftEq {P Q : SelectedV725Vertex a b} (X : P ⟶ Q) :
    selectedV734LeftCell X = ((selectedV733UnitL a b).naturality X).hom :=
  selectedV732Global P.val Q.val ((selectedV733UnitL a b).naturality X) _ _

def selectedV734RightCell {P Q : SelectedV717Vertex a b} (X : P ⟶ Q) :=
  (selectedV732Unit a b).naturality (a := (selectedV726Global a b).obj P)
    (b := (selectedV726Global a b).obj Q) ((selectedV726Global a b).map X)

theorem selectedV734RightEq {P Q : SelectedV717Vertex a b} (X : P ⟶ Q) :
    selectedV734RightCell X = ((selectedV733UnitR a b).naturality X).hom :=
  selectedV732Transport P.val Q.val ((selectedV726Global a b).map X)
    ((selectedV725Right P.val Q.val).app _)
    ((selectedV725Left P.val Q.val).app _) _ _

variable (a b)

def selectedV734Left := selectedV734Replace (selectedV733UnitL a b)
  (fun {_ _} X => selectedV734LeftCell X) (fun {_ _} X => selectedV734LeftEq X)

def selectedV734Right := selectedV734Replace (selectedV733UnitR a b)
  (fun {_ _} X => selectedV734RightCell X) (fun {_ _} X => selectedV734RightEq X)

theorem selectedV734LeftIso {P Q : SelectedV725Vertex a b} (X : P ⟶ Q) :
    IsIso (selectedV734LeftCell X) :=
  by
    rw [selectedV734LeftEq]
    infer_instance

theorem selectedV734RightIso {P Q : SelectedV717Vertex a b} (X : P ⟶ Q) :
    IsIso (selectedV734RightCell X) :=
  by
    rw [selectedV734RightEq]
    infer_instance

def selectedV734CompareL : selectedV734Left a b ≅ selectedV733UnitL a b :=
  selectedV733Modify (selectedV733Path a b) _ _ (fun _ => Iso.refl _)

def selectedV734CompareR : selectedV734Right a b ≅ selectedV733UnitR a b :=
  selectedV733Modify (selectedV733Directed a b) _ _ (fun _ => Iso.refl _)

def selectedV734TriangleL :
    selectedV734Left a b ≫ selectedV733CounitL a b ≅ 𝟙 (selectedV731Reflection a b) :=
  Bicategory.whiskerRightIso (selectedV734CompareL a b) (selectedV733CounitL a b) ≪≫
    selectedV733TriangleL a b

def selectedV734TriangleR :
    selectedV734Right a b ≫ selectedV733CounitR a b ≅ 𝟙 (selectedV726Global a b) :=
  Bicategory.whiskerRightIso (selectedV734CompareR a b) (selectedV733CounitR a b) ≪≫
    selectedV733TriangleR a b

def selectedV734Four := (selectedV733Triple a b).comp (selectedV732T a b)

section
variable {C : Type} [Bicategory.{0,0} C]

/-- Precomposition with the source associated to the left. -/
def selectedV734Pre (h : selectedV733Rigid C) (D T : Pseudofunctor C C)
    (m : T.comp T ⟶ T) : (D.comp T).comp T ⟶ D.comp T where
  app P := m.app (D.obj P)
  naturality X := m.naturality (D.map X)
  naturality_naturality f := m.naturality_naturality (D.map₂ f)
  naturality_id := by
    intro P
    apply selectedV733Compare h
  naturality_comp := by
    intro P Q R X Y
    apply selectedV733Compare h

end

def selectedV734First : selectedV734Four a b ⟶ selectedV733Triple a b :=
  KUOS.DependentOriginationStrongTransModificationPostcompositionV5_62.StrongTransPostcomposition.strongTrans
    (selectedV732T a b) (selectedV733Inner a b)

def selectedV734Middle : selectedV734Four a b ⟶ selectedV733Triple a b :=
  KUOS.DependentOriginationStrongTransModificationPostcompositionV5_62.StrongTransPostcomposition.strongTrans
    (selectedV732T a b) (selectedV733Outer a b)

def selectedV734Last : selectedV734Four a b ⟶ selectedV733Triple a b :=
  selectedV734Pre (selectedV733Directed a b) (selectedV733Double a b)
    (selectedV732T a b) (selectedV733Multiply a b)

def selectedV734Assoc12 :
    selectedV734First a b ≫ selectedV733Inner a b ≅
      selectedV734Middle a b ≫ selectedV733Inner a b :=
  selectedV733Modify (selectedV733Directed a b) _ _ (fun _ => Iso.refl _)

def selectedV734Assoc23 :
    selectedV734Middle a b ≫ selectedV733Outer a b ≅
      selectedV734Last a b ≫ selectedV733Outer a b :=
  selectedV733Modify (selectedV733Directed a b) _ _
    (fun P => Bicategory.whiskerRightIso ((selectedV732T a b).mapId P) (𝟙 P))

def selectedV734Exchange :
    selectedV734First a b ≫ selectedV733Outer a b ≅
      selectedV734Last a b ≫ selectedV733Inner a b :=
  selectedV733Modify (selectedV733Directed a b) _ _
    (fun P => Bicategory.whiskerRightIso ((selectedV732T a b).mapId P) (𝟙 P))

def selectedV734Step (u : selectedV734Four a b ⟶ selectedV733Triple a b) :
    (u ≫ selectedV733Inner a b) ≫ selectedV733Multiply a b ≅
      (u ≫ selectedV733Outer a b) ≫ selectedV733Multiply a b :=
  (α_ u (selectedV733Inner a b) (selectedV733Multiply a b)) ≪≫
    Bicategory.whiskerLeftIso u (selectedV733Associativity a b) ≪≫
    (α_ u (selectedV733Outer a b) (selectedV733Multiply a b)).symm

theorem selectedV734Pentagon :
    Bicategory.whiskerRightIso (selectedV734Assoc12 a b) (selectedV733Multiply a b) ≪≫
      selectedV734Step a b (selectedV734Middle a b) ≪≫
      Bicategory.whiskerRightIso (selectedV734Assoc23 a b) (selectedV733Multiply a b) =
    selectedV734Step a b (selectedV734First a b) ≪≫
      Bicategory.whiskerRightIso (selectedV734Exchange a b) (selectedV733Multiply a b) ≪≫
      selectedV734Step a b (selectedV734Last a b) :=
  selectedV733Coherence (selectedV733Directed a b) _ _

def selectedV734Forget (P Q : SelectedV726Vertex a b) :
    SelectedV726Zero P.val Q.val ⥤ SelectedV721Object P.val Q.val where
  obj X := X.val
  map f := f
  map_id _ := rfl
  map_comp _ _ := rfl

def selectedV734L0 : Pseudofunctor (SelectedV726Vertex a b) (SelectedV717Vertex a b) where
  toPrelaxFunctor := PrelaxFunctor.mkOfHomFunctors
    (fun P : SelectedV726Vertex a b => (⟨P.val⟩ : SelectedV717Vertex a b))
    (fun P Q => selectedV734Forget a b P Q ⋙ selectedV728Reflection P.val Q.val)
  mapId P := selectedV730Unit P.val
  mapComp := fun {P Q R} X Y => (selectedV730Horizontal P.val Q.val R.val).app (X.val,Y.val)
  map₂_whisker_left := fun {P Q R} X {Y Z} g =>
    selectedV731MapLeft P.val Q.val R.val X.val (Y := Y.val) (Y' := Z.val) g
  map₂_whisker_right := fun {P Q R} {X Z} f Y =>
    selectedV731MapRight P.val Q.val R.val (X := X.val) (X' := Z.val) f Y.val
  map₂_associator := fun {P Q R S} X Y Z => selectedV717Cancel
    (selectedV731CompareAssoc P.val Q.val R.val S.val X.val Y.val Z.val)
  map₂_left_unitor := fun {P Q} X =>
    congrArg CategoryTheory.Iso.hom (selectedV731CompareLeft P.val Q.val X.val).symm
  map₂_right_unitor := fun {P Q} X =>
    congrArg CategoryTheory.Iso.hom (selectedV731CompareRight P.val Q.val X.val).symm

def selectedV734Unit0 :
    Pseudofunctor.id (SelectedV726Vertex a b) ⟶
      (selectedV734L0 a b).comp (selectedV726RestrictedGlobal a b) where
  app P := 𝟙 P
  naturality := fun {P Q} X =>
    letI := selectedV733Restricted (a := a) (b := b) ⟨P.val⟩ ⟨Q.val⟩ X
    selectedV726Iso P.val Q.val (asIso
      ((selectedV732Unit a b).naturality (a := ⟨P.val⟩) (b := ⟨Q.val⟩) X.val))
  naturality_naturality := fun {P Q} {X Y} f =>
    (selectedV732Unit a b).naturality_naturality
      (a := ⟨P.val⟩) (b := ⟨Q.val⟩) (f := X.val) (g := Y.val) f
  naturality_id := fun P => (selectedV732Unit a b).naturality_id ⟨P.val⟩
  naturality_comp := fun {P Q R} X Y => (selectedV732Unit a b).naturality_comp
    (a := ⟨P.val⟩) (b := ⟨Q.val⟩) (c := ⟨R.val⟩) X.val Y.val

def selectedV734Counit0 :
    (selectedV726RestrictedGlobal a b).comp (selectedV734L0 a b) ⟶
      Pseudofunctor.id (SelectedV717Vertex a b) where
  app P := 𝟙 P
  naturality := fun {_ _} X => (selectedV732Counit a b).naturality X
  naturality_naturality := fun {_ _} {_ _} f => (selectedV732Counit a b).naturality_naturality f
  naturality_id := fun P => (selectedV732Counit a b).naturality_id P
  naturality_comp := fun {_ _ _} X Y => (selectedV732Counit a b).naturality_comp X Y

#print axioms selectedV734Replace
#print axioms selectedV734LeftCell
#print axioms selectedV734LeftEq
#print axioms selectedV734RightCell
#print axioms selectedV734RightEq
#print axioms selectedV734Left
#print axioms selectedV734Right
#print axioms selectedV734LeftIso
#print axioms selectedV734RightIso
#print axioms selectedV734CompareL
#print axioms selectedV734CompareR
#print axioms selectedV734TriangleL
#print axioms selectedV734TriangleR
#print axioms selectedV734Four
#print axioms selectedV734Pre
#print axioms selectedV734First
#print axioms selectedV734Middle
#print axioms selectedV734Last
#print axioms selectedV734Assoc12
#print axioms selectedV734Assoc23
#print axioms selectedV734Exchange
#print axioms selectedV734Step
#print axioms selectedV734Pentagon
#print axioms selectedV734Forget
#print axioms selectedV734L0
#print axioms selectedV734Unit0
#print axioms selectedV734Counit0
end
end KUOS.Architecture.QiC60SharedEdgeV734
