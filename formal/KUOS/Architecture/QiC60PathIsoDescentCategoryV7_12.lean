import KUOS.Architecture.QiC60PathIsoMorphismDescentV7_11

/-! Isomorphism descent category for the face-supported total path diagram.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV712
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

structure SelectedV712Object where
  family : selectedV707Family A B
  glue : selectedV710Data A B family

abbrev selectedV712Hom (X Y : SelectedV712Object A B) :=
  {f : selectedV711Family A B X.family Y.family //
    selectedV711Compatible A B X.glue Y.glue f}

theorem selectedV712Identity (X : SelectedV712Object A B) :
    selectedV711Compatible A B X.glue X.glue (fun s => 𝟙 (X.family s)) := by
  intro s t h
  simp

theorem selectedV712Compose {X Y Z : SelectedV712Object A B}
    (f : selectedV712Hom A B X Y) (g : selectedV712Hom A B Y Z) :
    selectedV711Compatible A B X.glue Z.glue (fun s => f.val s ≫ g.val s) := by
  intro s t h
  rw [Functor.map_comp, Category.assoc, g.property s t h, ← Category.assoc,
    f.property s t h, Category.assoc]

instance selectedV712Category : Category.{0} (SelectedV712Object A B) where
  Hom := selectedV712Hom A B
  id X := ⟨fun s => 𝟙 (X.family s), selectedV712Identity A B X⟩
  comp f g := ⟨fun s => f.val s ≫ g.val s, selectedV712Compose A B f g⟩
  id_comp := by
    intro X Y f
    apply Subtype.ext
    funext s
    exact Category.id_comp (f.val s)
  comp_id := by
    intro X Y f
    apply Subtype.ext
    funext s
    exact Category.comp_id (f.val s)
  assoc := by
    intro X Y Z T f g k
    apply Subtype.ext
    funext s
    exact Category.assoc (f.val s) (g.val s) (k.val s)

variable {X Y : SelectedV712Object A B}

def selectedV712Eval (s : Site) :
    SelectedV712Object A B ⥤ SelectedV688Space (selectedV700Site s) A B where
  obj D := D.family s
  map f := f.val s
  map_id _ := rfl
  map_comp _ _ := rfl

theorem selectedV712Faithful (f g : X ⟶ Y)
    (h : ∀ s, (selectedV712Eval A B s).map f = (selectedV712Eval A B s).map g) :
    f = g :=
  Subtype.ext (funext h)

def selectedV712Comparison {s t : Site} (h : s ≤ t) :
    selectedV712Eval A B s ⋙ selectedV706Restrict A B h ≅ selectedV712Eval A B t :=
  NatIso.ofComponents (fun D => D.glue s t h) (by
    intro D E f
    exact f.property s t h)

theorem selectedV712Inverse (f : X ⟶ Y)
    (i : ∀ s, X.family s ≅ Y.family s) (hi : ∀ s, (i s).hom = f.val s) :
    selectedV711Compatible A B Y.glue X.glue (fun s => (i s).inv) := by
  intro s t h
  have k : (selectedV706Restrict A B h).map (i s).hom ≫ (Y.glue s t h).hom =
      (X.glue s t h).hom ≫ (i t).hom := by
    rw [hi s, hi t]
    exact f.property s t h
  rw [← cancel_mono (i t).hom, Category.assoc, ← k, ← Category.assoc,
    ← Functor.map_comp, Iso.inv_hom_id, CategoryTheory.Functor.map_id, Category.id_comp,
    Category.assoc, Iso.inv_hom_id, Category.comp_id]

theorem selectedV712Iso (f : X ⟶ Y) :
    IsIso f ↔ ∀ s, IsIso ((selectedV712Eval A B s).map f) := by
  constructor
  · intro hf s
    exact (selectedV712Eval A B s).map_isIso f
  · intro hf
    let i : ∀ s, X.family s ≅ Y.family s := fun s =>
      by
        have h : IsIso (f.val s) := hf s
        exact asIso (f.val s)
    let g : Y ⟶ X := ⟨fun s => (i s).inv, selectedV712Inverse A B f i (fun _ => rfl)⟩
    refine ⟨⟨g, ?_, ?_⟩⟩
    · apply selectedV712Faithful A B
      intro s
      exact (i s).hom_inv_id
    · apply selectedV712Faithful A B
      intro s
      exact (i s).inv_hom_id

def selectedV712Equiv {U V : SelectedV688Space selectedV688GlobalH A B}
    {e : selectedV710Frame A B X.family U} {r : selectedV710Frame A B Y.family V}
    (he : selectedV710Realizes A B X.family X.glue U e)
    (hr : selectedV710Realizes A B Y.family Y.glue V r) :
    (U ⟶ V) ≃ (X ⟶ Y) :=
  selectedV711Equiv A B he hr

#print axioms SelectedV712Object
#print axioms selectedV712Hom
#print axioms selectedV712Identity
#print axioms selectedV712Compose
#print axioms selectedV712Category
#print axioms selectedV712Eval
#print axioms selectedV712Faithful
#print axioms selectedV712Comparison
#print axioms selectedV712Inverse
#print axioms selectedV712Iso
#print axioms selectedV712Equiv
end
end KUOS.Architecture.QiC60SharedEdgeV712
