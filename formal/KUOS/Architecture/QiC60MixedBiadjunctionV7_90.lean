import KUOS.Architecture.QiC60MixedBicategoryV7_89

/-! Coherent biadjunctions for the mixed bialgebra bicategory.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV790
open KUOS.Architecture.QiC60SharedEdgeV789
open KUOS.Architecture.QiC60SharedEdgeV733
open KUOS.Architecture.QiC60SharedEdgeV732
open KUOS.DependentOriginationClassificationUnitCounitCertificateV5_29
open KUOS.DependentOriginationCoherentBiadjunctionActualLiftV5_101.Generic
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
open scoped CategoryTheory.Bicategory CategoryTheory.Pseudofunctor.StrongTrans

variable {a b : Fin 9}

theorem selectedV790Rigid (a b : Fin 9) : selectedV733Rigid (SelectedV789Vertex a b) := by
  intro P Q X Y i j
  apply CategoryTheory.Iso.ext
  apply selectedV789Ext P Q
  exact congrArg CategoryTheory.Iso.hom (selectedV735Rigid a b
    ((selectedV789Forget P Q).mapIso i) ((selectedV789Forget P Q).mapIso j))

def selectedV790Hom (P Q : SelectedV726Vertex a b) :
    (P ⟶ Q) ⥤ (SelectedV789Hom ⟨P⟩ ⟨Q⟩) where
  obj := selectedV789Pack ⟨P⟩ ⟨Q⟩
  map := fun {X Y} f => selectedV789Cell ⟨P⟩ ⟨Q⟩
    (selectedV789Pack ⟨P⟩ ⟨Q⟩ X) (selectedV789Pack ⟨P⟩ ⟨Q⟩ Y) f
  map_id := by
    intro X
    apply selectedV789Ext ⟨P⟩ ⟨Q⟩
    rfl
  map_comp := by
    intro X Y Z f g
    apply selectedV789Ext ⟨P⟩ ⟨Q⟩
    rfl

def selectedV790Inverse (a b : Fin 9) :
    Pseudofunctor (SelectedV726Vertex a b) (SelectedV789Vertex a b) where
  toPrelaxFunctor := PrelaxFunctor.mkOfHomFunctors
    (fun P : SelectedV726Vertex a b => (⟨P⟩ : SelectedV789Vertex a b)) selectedV790Hom
  mapId _ := Iso.refl _
  mapComp _ _ := Iso.refl _
  map₂_whisker_left := fun {P Q R} X {_ _} g => by
    apply selectedV789Ext ⟨P⟩ ⟨R⟩
    exact (Pseudofunctor.id (SelectedV726Vertex a b)).map₂_whisker_left X g
  map₂_whisker_right := fun {P Q R} {_ _} f Y => by
    apply selectedV789Ext ⟨P⟩ ⟨R⟩
    exact (Pseudofunctor.id (SelectedV726Vertex a b)).map₂_whisker_right f Y
  map₂_associator := fun {P Q R S} X Y Z => by
    apply selectedV789Ext ⟨P⟩ ⟨S⟩
    exact (Pseudofunctor.id (SelectedV726Vertex a b)).map₂_associator X Y Z
  map₂_left_unitor := fun {P Q} X => by
    apply selectedV789Ext ⟨P⟩ ⟨Q⟩
    exact (Pseudofunctor.id (SelectedV726Vertex a b)).map₂_left_unitor X
  map₂_right_unitor := fun {P Q} X => by
    apply selectedV789Ext ⟨P⟩ ⟨Q⟩
    exact (Pseudofunctor.id (SelectedV726Vertex a b)).map₂_right_unitor X

theorem selectedV790Section (P Q : SelectedV726Vertex a b) (X : P ⟶ Q) :
    (selectedV789Projection a b).map ((selectedV790Inverse a b).map X) = X := rfl

theorem selectedV790SectionCell (P Q : SelectedV726Vertex a b) {X Y : P ⟶ Q} (f : X ⟶ Y) :
    (selectedV789Projection a b).map₂ ((selectedV790Inverse a b).map₂ f) = f := rfl

def selectedV790Roundtrip (P Q : SelectedV789Vertex a b) (X : P ⟶ Q) :
    X ≅ (selectedV790Inverse a b).map ((selectedV789Projection a b).map X) :=
  selectedV789Iso P Q X _ (Iso.refl _)

variable (a b)

def selectedV790ZeroId : Pseudofunctor.id (SelectedV726Vertex a b) ⟶
    Pseudofunctor.id (SelectedV726Vertex a b) := 𝟙 _

def selectedV790Unit :
    Pseudofunctor.id (SelectedV789Vertex a b) ⟶ (selectedV789Projection a b).comp (selectedV790Inverse a b) where
  app P := 𝟙 P
  naturality := fun {P Q} X =>
    selectedV789Iso P Q (X ≫ 𝟙 Q) (𝟙 P ≫ (selectedV790Inverse a b).map ((selectedV789Projection a b).map X))
      ((selectedV790ZeroId a b).naturality ((selectedV789Forget P Q).obj X))
  naturality_naturality := fun {P Q} {_ _} f => by
    apply selectedV789Ext P Q
    exact (selectedV790ZeroId a b).naturality_naturality ((selectedV789Forget P Q).map f)
  naturality_id := by
    intro P
    apply selectedV733Compare (selectedV790Rigid a b)
  naturality_comp := by
    intro P Q R X Y
    apply selectedV733Compare (selectedV790Rigid a b)

def selectedV790Counit :
    (selectedV790Inverse a b).comp (selectedV789Projection a b) ⟶ Pseudofunctor.id (SelectedV726Vertex a b) where
  app P := 𝟙 P
  naturality := fun {_ _} X => (selectedV790ZeroId a b).naturality X
  naturality_naturality := fun {_ _} {_ _} f => (selectedV790ZeroId a b).naturality_naturality f
  naturality_id := by
    intro P
    apply selectedV733Compare (selectedV735Rigid a b)
  naturality_comp := by
    intro P Q R X Y
    apply selectedV733Compare (selectedV735Rigid a b)

theorem selectedV790Components :
    (∀ P, (selectedV790Unit a b).app P = 𝟙 P) ∧
    (∀ Q, (selectedV790Counit a b).app Q = 𝟙 Q) :=
  ⟨fun _ => rfl, fun _ => rfl⟩

def selectedV790Certificate :
    WhiteheadUnitCounitCertificate (SelectedV789Vertex a b) (SelectedV726Vertex a b) where
  whitehead := selectedV789Whitehead a b
  quasiInverse := selectedV790Inverse a b
  unit := selectedV790Unit a b
  counit := selectedV790Counit a b

def selectedV790Coherent :
    CoherentBiadjunctionDatum (SelectedV789Vertex a b) (SelectedV726Vertex a b) :=
  selectedV735Assemble (selectedV790Rigid a b) (selectedV735Rigid a b)
    (selectedV790Certificate a b)
    (fun P => Bicategory.whiskerRightIso ((selectedV789Projection a b).mapId P)
      (𝟙 ((selectedV789Projection a b).obj P)) ≪≫ (λ_ _))
    (fun P => Bicategory.whiskerLeftIso (𝟙 ((selectedV790Inverse a b).obj P))
      ((selectedV790Inverse a b).mapId P) ≪≫ (ρ_ _))

def selectedV790PathInverse : Pseudofunctor (SelectedV717Vertex a b) (SelectedV789Vertex a b) :=
  (selectedV726RestrictedGlobal a b).comp (selectedV790Inverse a b)

def selectedV790PathUnit :
    Pseudofunctor.id (SelectedV789Vertex a b) ⟶ (selectedV789Global a b).comp (selectedV790PathInverse a b) where
  app P := 𝟙 P
  naturality := fun {P Q} X =>
    selectedV789Iso P Q (X ≫ 𝟙 Q) (𝟙 P ≫ (selectedV790PathInverse a b).map ((selectedV789Global a b).map X))
      ((selectedV734Unit0 a b).naturality ((selectedV789Forget P Q).obj X))
  naturality_naturality := fun {P Q} {_ _} f => by
    apply selectedV789Ext P Q
    exact (selectedV734Unit0 a b).naturality_naturality ((selectedV789Forget P Q).map f)
  naturality_id := by
    intro P
    apply selectedV733Compare (selectedV790Rigid a b)
  naturality_comp := by
    intro P Q R X Y
    apply selectedV733Compare (selectedV790Rigid a b)

def selectedV790PathCounit :
    (selectedV790PathInverse a b).comp (selectedV789Global a b) ⟶ Pseudofunctor.id (SelectedV717Vertex a b) where
  app P := 𝟙 P
  naturality := fun {_ _} X => (selectedV734Counit0 a b).naturality X
  naturality_naturality := fun {_ _} {_ _} f => (selectedV734Counit0 a b).naturality_naturality f
  naturality_id := by
    intro P
    apply selectedV733Compare (selectedV733Path a b)
  naturality_comp := by
    intro P Q R X Y
    apply selectedV733Compare (selectedV733Path a b)

theorem selectedV790PathComponents :
    (∀ P, (selectedV790PathUnit a b).app P = 𝟙 P) ∧
    (∀ Q, (selectedV790PathCounit a b).app Q = 𝟙 Q) :=
  ⟨fun _ => rfl, fun _ => rfl⟩

def selectedV790PathCertificate :
    WhiteheadUnitCounitCertificate (SelectedV789Vertex a b) (SelectedV717Vertex a b) where
  whitehead := selectedV789Paths a b
  quasiInverse := selectedV790PathInverse a b
  unit := selectedV790PathUnit a b
  counit := selectedV790PathCounit a b

def selectedV790PathCoherent :
    CoherentBiadjunctionDatum (SelectedV789Vertex a b) (SelectedV717Vertex a b) :=
  selectedV735Assemble (selectedV790Rigid a b) (selectedV733Path a b)
    (selectedV790PathCertificate a b)
    (fun P => Bicategory.whiskerRightIso ((selectedV789Global a b).mapId P)
      (𝟙 ((selectedV789Global a b).obj P)) ≪≫ (λ_ _))
    (fun P => Bicategory.whiskerLeftIso (𝟙 ((selectedV790PathInverse a b).obj P))
      ((selectedV790PathInverse a b).mapId P) ≪≫ (ρ_ _))

theorem selectedV790Boundary :
    Nonempty (CoherentBiadjunctionDatum (SelectedV789Vertex 0 0) (SelectedV717Vertex 0 0)) ∧
    ¬ (∀ (P Q : SelectedV725Vertex 0 0) (X : P ⟶ Q),
      IsIso ((selectedV732Unit 0 0).naturality X)) :=
  ⟨⟨selectedV790PathCoherent 0 0⟩, selectedV732NoUpgrade⟩

#print axioms selectedV790Rigid
#print axioms selectedV790Hom
#print axioms selectedV790Inverse
#print axioms selectedV790Section
#print axioms selectedV790SectionCell
#print axioms selectedV790Roundtrip
#print axioms selectedV790ZeroId
#print axioms selectedV790Unit
#print axioms selectedV790Counit
#print axioms selectedV790Components
#print axioms selectedV790Certificate
#print axioms selectedV790Coherent
#print axioms selectedV790PathInverse
#print axioms selectedV790PathUnit
#print axioms selectedV790PathCounit
#print axioms selectedV790PathComponents
#print axioms selectedV790PathCertificate
#print axioms selectedV790PathCoherent
#print axioms selectedV790Boundary
end
end KUOS.Architecture.QiC60SharedEdgeV790
