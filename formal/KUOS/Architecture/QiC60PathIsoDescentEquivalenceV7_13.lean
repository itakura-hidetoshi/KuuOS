import KUOS.Architecture.QiC60PathIsoDescentCategoryV7_12

/-! Effective descent equivalence for the face-supported total path diagram.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV713
open KUOS.Architecture.QiC60SharedEdgeV712
open KUOS.Architecture.QiC60SharedEdgeV711
open CategoryTheory
open KUOS.Architecture.QiC60SharedEdgeV709
open KUOS.Architecture.QiC60SharedEdgeV710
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
open KUOS.Architecture.QiC60SharedEdgeV678
open KUOS.Architecture.QiC60SharedEdgeV679
open KUOS.Architecture.QiC60SharedEdgeV708
open KUOS.Architecture.QiC60SharedEdgeV656N
open CategoryTheory.Limits
set_option backward.isDefEq.respectTransparency false
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 32768
set_option maxHeartbeats 64000000
noncomputable section

variable {a b : Fin 9}

variable (A B : SelectedV688Vertex a b)

def selectedV713Object (U : SelectedV688Space selectedV688GlobalH A B) :
    SelectedV712Object A B where
  family s := (selectedV706Project A B s).obj U
  glue _s t h := eqToIso (congrArg
    (fun F : SelectedV688Space selectedV688GlobalH A B ⥤
      SelectedV688Space (selectedV700Site t) A B => F.obj U) (selectedV706Natural A B h))

variable {U V : SelectedV688Space selectedV688GlobalH A B}

def selectedV713Frame (M : SelectedV688Space selectedV688GlobalH A B) :
    selectedV710Frame A B (selectedV713Object A B M).family M :=
  fun _ => Iso.refl _

theorem selectedV713Realizes (M : SelectedV688Space selectedV688GlobalH A B) :
    selectedV710Realizes A B (selectedV713Object A B M).family
      (selectedV713Object A B M).glue M (selectedV713Frame A B M) := by
  intro s t h
  exact selectedV710IsoExt t _ _

def selectedV713Hom (M N : SelectedV688Space selectedV688GlobalH A B) :
    (M ⟶ N) ≃ (selectedV713Object A B M ⟶ selectedV713Object A B N) :=
  selectedV712Equiv A B (X := selectedV713Object A B M) (Y := selectedV713Object A B N)
    (selectedV713Realizes A B M) (selectedV713Realizes A B N)

theorem selectedV713Component (f : U ⟶ V) (s : Site) :
    (selectedV713Hom A B U V f).val s = (selectedV706Project A B s).map f := by
  change 𝟙 _ ≫ (selectedV706Project A B s).map f ≫ 𝟙 _ = _
  rw [Category.id_comp, Category.comp_id]

def selectedV713Comparison :
    SelectedV688Space selectedV688GlobalH A B ⥤ SelectedV712Object A B where
  obj := selectedV713Object A B
  map {M N} f := selectedV713Hom A B M N f
  map_id M := by
    apply Subtype.ext
    funext s
    exact (selectedV713Component A B (𝟙 M) s).trans ((selectedV706Project A B s).map_id M)
  map_comp {M N T} f g := by
    apply Subtype.ext
    funext s
    change (selectedV713Hom A B M T (f ≫ g)).val s =
      (selectedV713Hom A B M N f).val s ≫ (selectedV713Hom A B N T g).val s
    rw [selectedV713Component, selectedV713Component, selectedV713Component,
      (selectedV706Project A B s).map_comp]

def selectedV713FullyFaithful : (selectedV713Comparison A B).FullyFaithful where
  preimage {M N} f := (selectedV713Hom A B M N).symm f
  map_preimage {M N} f := (selectedV713Hom A B M N).apply_symm_apply f
  preimage_map {M N} f := (selectedV713Hom A B M N).symm_apply_apply f

theorem selectedV713Essential (D : SelectedV712Object A B) :
    ∃ M, Nonempty ((selectedV713Comparison A B).obj M ≅ D) := by
  obtain ⟨M,e,he,_⟩ := selectedV710Exists A B D.family D.glue
  let f : selectedV713Object A B M ⟶ D :=
    ⟨fun s => (e s).hom, by
      intro s t h
      exact congrArg CategoryTheory.Iso.hom (he s t h)⟩
  have hf : IsIso f := (selectedV712Iso A B f).mpr (by
    intro s
    change IsIso (e s).hom
    infer_instance)
  exact ⟨M, ⟨asIso f⟩⟩

def selectedV713Equivalence :
    SelectedV688Space selectedV688GlobalH A B ≌ SelectedV712Object A B := by
  let L := selectedV713Comparison A B
  let ff := selectedV713FullyFaithful A B
  letI : L.IsEquivalence :=
    { full := ff.full
      faithful := ff.faithful
      essSurj := ⟨selectedV713Essential A B⟩ }
  exact L.asEquivalence

theorem selectedV713Projection (f : U ⟶ V) (s : Site) :
    (selectedV712Eval A B s).map ((selectedV713Equivalence A B).functor.map f) =
      (selectedV706Project A B s).map f :=
  selectedV713Component A B f s

theorem selectedV713Obstruction (f : U ⟶ V) :
    IsIso ((selectedV713Equivalence A B).functor.map f) ↔
      ∀ t i, selectedV709Weight A B f t i = 0 := by
  rw [← selectedV709Classification A B f, selectedV712Iso]
  constructor
  · intro h
    apply (selectedV706Faces A B f).mpr
    intro P
    rw [← selectedV713Projection A B f (Site.face P)]
    exact h (Site.face P)
  · intro h s
    rw [selectedV713Projection]
    exact (selectedV706Project A B s).map_isIso f

#print axioms selectedV713Object
#print axioms selectedV713Frame
#print axioms selectedV713Realizes
#print axioms selectedV713Hom
#print axioms selectedV713Component
#print axioms selectedV713Comparison
#print axioms selectedV713FullyFaithful
#print axioms selectedV713Essential
#print axioms selectedV713Equivalence
#print axioms selectedV713Projection
#print axioms selectedV713Obstruction
end
end KUOS.Architecture.QiC60SharedEdgeV713
