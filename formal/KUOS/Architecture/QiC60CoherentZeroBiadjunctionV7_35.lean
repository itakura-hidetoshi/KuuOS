import KUOS.Architecture.QiC60DirectionalCoherenceV7_34
import KUOS.DependentOriginationCoherentBiadjunctionActualLiftV5_101

/-! Coherent biadjunction on zero descent data. Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV735
open KUOS.Architecture.QiC60SharedEdgeV734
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


open KUOS.DependentOriginationExactUniversalLabelledBiequivalenceV4_89
open KUOS.DependentOriginationClassificationUnitCounitCertificateV5_29
open KUOS.DependentOriginationExactLiftableActualLiftIncoherentBiadjunctionV5_59.Generic
open KUOS.DependentOriginationCoherentBiadjunctionActualLiftV5_101.Generic
open KUOS.DependentOriginationStrongTransModificationPostcompositionV5_62
open KUOS.DependentOriginationForwardSwallowtailPredicateV5_65.Generic.IncoherentBiadjunctionDatum
open KUOS.DependentOriginationReverseSwallowtailPredicateV5_66.Generic.IncoherentBiadjunctionDatum

section
variable {B C : Type} [Bicategory.{0,0} B] [Bicategory.{0,0} C]
variable (F : Pseudofunctor B C) (G : Pseudofunctor C B)
variable (u : Pseudofunctor.id B ⟶ F.comp G) (v : G.comp F ⟶ Pseudofunctor.id C)

def selectedV735FU (h : selectedV733Rigid C) : F ⟶ (F.comp G).comp F where
  app P := F.map (u.app P)
  naturality X := StrongTransPostcomposition.naturalityIso F u X
  naturality_naturality f := StrongTransPostcomposition.naturality_naturality F u f
  naturality_id := by
    intro P
    apply selectedV733Compare h
  naturality_comp := by
    intro P Q R X Y
    apply selectedV733Compare h

def selectedV735VF (h : selectedV733Rigid C) : (F.comp G).comp F ⟶ F where
  app P := v.app (F.obj P)
  naturality X := v.naturality (F.map X)
  naturality_naturality f := v.naturality_naturality (F.map₂ f)
  naturality_id := by
    intro P
    apply selectedV733Compare h
  naturality_comp := by
    intro P Q R X Y
    apply selectedV733Compare h

def selectedV735UG (h : selectedV733Rigid B) : G ⟶ (G.comp F).comp G where
  app P := u.app (G.obj P)
  naturality X := u.naturality (G.map X)
  naturality_naturality f := u.naturality_naturality (G.map₂ f)
  naturality_id := by
    intro P
    apply selectedV733Compare h
  naturality_comp := by
    intro P Q R X Y
    apply selectedV733Compare h

def selectedV735GV (h : selectedV733Rigid B) : (G.comp F).comp G ⟶ G where
  app P := G.map (v.app P)
  naturality X := StrongTransPostcomposition.naturalityIso G v X
  naturality_naturality f := StrongTransPostcomposition.naturality_naturality G v f
  naturality_id := by
    intro P
    apply selectedV733Compare h
  naturality_comp := by
    intro P Q R X Y
    apply selectedV733Compare h

def selectedV735SourceCell (P : B) :
    u.app P ≫ G.map (F.map (u.app P) ≫ v.app (F.obj P)) ≅
      u.app P ≫ (u.app (G.obj (F.obj P)) ≫ G.map (v.app (F.obj P))) :=
  Bicategory.whiskerLeftIso (u.app P) (G.mapComp _ _) ≪≫
    (α_ _ _ _).symm ≪≫
    Bicategory.whiskerRightIso (u.naturality (u.app P)).symm (G.map (v.app (F.obj P))) ≪≫
    (α_ _ _ _)

def selectedV735TargetCell (P : C) :
    (F.map (u.app (G.obj P)) ≫ v.app (F.obj (G.obj P))) ≫ v.app P ≅
      F.map (u.app (G.obj P) ≫ G.map (v.app P)) ≫ v.app P :=
  (α_ _ _ _) ≪≫
    Bicategory.whiskerLeftIso (F.map (u.app (G.obj P))) (v.naturality (v.app P)).symm ≪≫
    (α_ _ _ _).symm ≪≫
    Bicategory.whiskerRightIso (F.mapComp _ _).symm (v.app P)

variable (hB : selectedV733Rigid B) (hC : selectedV733Rigid C)
variable (W : WhiteheadUnitCounitCertificate B C)

def selectedV735Data
    (l : ∀ P, W.whitehead.forward.map (W.unit.app P) ≫
      W.counit.app (W.whitehead.forward.obj P) ≅ 𝟙 _)
    (r : ∀ P, W.unit.app (W.quasiInverse.obj P) ≫
      W.quasiInverse.map (W.counit.app P) ≅ 𝟙 _) :
    IncoherentBiadjunctionDatum B C where
  base := W
  triangulators :=
    { forward :=
        { triangle := selectedV735FU W.whitehead.forward W.quasiInverse W.unit hC ≫
            selectedV735VF W.whitehead.forward W.quasiInverse W.counit hC
          contraction := selectedV733Modify hC _ _ l }
      reverse :=
        { triangle := selectedV735UG W.whitehead.forward W.quasiInverse W.unit hB ≫
            selectedV735GV W.whitehead.forward W.quasiInverse W.counit hB
          contraction := selectedV733Modify hB _ _ r } }

include hB in
theorem selectedV735Forward (D : IncoherentBiadjunctionDatum B C)
    (i : ForwardSwallowtailInterchanger D) : ForwardSwallowtailPredicate D i :=
  selectedV733Coherence hB i (forwardTriangulatorPaste D)

include hC in
theorem selectedV735Reverse (D : IncoherentBiadjunctionDatum B C)
    (i : ReverseSwallowtailInterchanger D) : ReverseSwallowtailPredicate D i :=
  selectedV733Coherence hC i (reverseTriangulatorPaste D)

def selectedV735Assemble
    (l : ∀ P, W.whitehead.forward.map (W.unit.app P) ≫
      W.counit.app (W.whitehead.forward.obj P) ≅ 𝟙 _)
    (r : ∀ P, W.unit.app (W.quasiInverse.obj P) ≫
      W.quasiInverse.map (W.counit.app P) ≅ 𝟙 _) :
    CoherentBiadjunctionDatum B C where
  datum := selectedV735Data hB hC W l r
  forwardInterchanger := selectedV733Modify hB _ _
    (selectedV735SourceCell W.whitehead.forward W.quasiInverse W.unit W.counit)
  reverseInterchanger := selectedV733Modify hC _ _
    (selectedV735TargetCell W.whitehead.forward W.quasiInverse W.unit W.counit)
  forward_swallowtail := selectedV735Forward hB _ _
  reverse_swallowtail := selectedV735Reverse hC _ _

end

theorem selectedV735Rigid (a b : Fin 9) : selectedV733Rigid (SelectedV726Vertex a b) := by
  intro P Q X Y i j
  let forget (k : X ≅ Y) : X.val ≅ Y.val :=
    { hom := k.hom
      inv := k.inv
      hom_inv_id := k.hom_inv_id
      inv_hom_id := k.inv_hom_id }
  apply CategoryTheory.Iso.ext
  have h := congrArg (fun k : X.val ≅ Y.val => k.hom)
    (selectedV725Thin P.val Q.val (forget i) (forget j))
  exact h

def selectedV735Local (P Q : SelectedV726Vertex a b) :
    CategoryTheory.Equivalence (P ⟶ Q)
      ((selectedV734L0 a b).obj P ⟶ (selectedV734L0 a b).obj Q) where
  functor := (selectedV734L0 a b).mapFunctor P Q
  inverse := (selectedV726RestrictedGlobal a b).mapFunctor
    ((selectedV734L0 a b).obj P) ((selectedV734L0 a b).obj Q)
  unitIso := NatIso.ofComponents (fun X =>
    letI := (selectedV728Zero P.val Q.val X.val).mpr X.property
    selectedV726Iso P.val Q.val (asIso ((selectedV728Adjunction P.val Q.val).unit.app X.val)))
    (fun {X Y} f => (selectedV728Adjunction P.val Q.val).unit.naturality
      (X := X.val) (Y := Y.val) f)
  counitIso := selectedV728Retract P.val Q.val
  functor_unitIso_comp X := (selectedV728Adjunction P.val Q.val).left_triangle_components X.val

variable (a b)

def selectedV735Whitehead :
    WhiteheadBiequivalenceData (SelectedV726Vertex a b) (SelectedV717Vertex a b) where
  forward := selectedV734L0 a b
  homEquiv := selectedV735Local
  homEquiv_functor _ _ := rfl
  object_essentially_surjective Z := ⟨⟨Z.val⟩, ⟨Bicategory.Equivalence.id Z⟩⟩

def selectedV735Certificate :
    WhiteheadUnitCounitCertificate (SelectedV726Vertex a b) (SelectedV717Vertex a b) where
  whitehead := selectedV735Whitehead a b
  quasiInverse := selectedV726RestrictedGlobal a b
  unit := selectedV734Unit0 a b
  counit := selectedV734Counit0 a b

def selectedV735Coherent :
    CoherentBiadjunctionDatum (SelectedV726Vertex a b) (SelectedV717Vertex a b) :=
  selectedV735Assemble (selectedV735Rigid a b) (selectedV733Path a b)
    (selectedV735Certificate a b)
    (fun P => Bicategory.whiskerRightIso ((selectedV734L0 a b).mapId P)
      (𝟙 ((selectedV734L0 a b).obj P)) ≪≫ (λ_ _))
    (fun P => Bicategory.whiskerLeftIso (𝟙 ((selectedV726RestrictedGlobal a b).obj P))
      ((selectedV726RestrictedGlobal a b).mapId P) ≪≫ (ρ_ _))

theorem selectedV735Boundary :
    Nonempty (CoherentBiadjunctionDatum (SelectedV726Vertex 0 0) (SelectedV717Vertex 0 0)) ∧
    ¬ (∀ (P Q : SelectedV725Vertex 0 0) (X : P ⟶ Q),
      IsIso ((selectedV732Unit 0 0).naturality X)) :=
  ⟨⟨selectedV735Coherent 0 0⟩, selectedV732NoUpgrade⟩

#print axioms selectedV735FU
#print axioms selectedV735VF
#print axioms selectedV735UG
#print axioms selectedV735GV
#print axioms selectedV735SourceCell
#print axioms selectedV735TargetCell
#print axioms selectedV735Data
#print axioms selectedV735Forward
#print axioms selectedV735Reverse
#print axioms selectedV735Assemble
#print axioms selectedV735Rigid
#print axioms selectedV735Local
#print axioms selectedV735Whitehead
#print axioms selectedV735Certificate
#print axioms selectedV735Coherent
#print axioms selectedV735Boundary
end
end KUOS.Architecture.QiC60SharedEdgeV735
