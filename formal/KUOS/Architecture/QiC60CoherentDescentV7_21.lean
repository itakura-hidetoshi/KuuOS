import KUOS.Architecture.QiC60ComparisonCocycleV7_20

/-! Triangle fillers, coherent descent and the essential image of isomorphism data.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV721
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

variable {a b : Fin 9}
variable (A B : SelectedV688Vertex a b)

section Triangle
variable (L : selectedV707Family A B) (d : selectedV719Data A B L)
    {s t u : Site} (h : s ≤ t) (k : t ≤ u)

def selectedV721Fill :
    (selectedV706Restrict A B (le_trans h k)).obj (L s) ⟶ L u :=
  (selectedV720Transport A B L h k).inv ≫
    (selectedV706Restrict A B k).map (d s t h) ≫ d t u k

theorem selectedV721Triangle
    (w : (selectedV706Restrict A B (le_trans h k)).obj (L s) ⟶ L u) :
    (selectedV706Restrict A B k).map (d s t h) ≫ d t u k =
      (selectedV720Transport A B L h k).hom ≫ w ↔
    selectedV721Fill A B L d h k = w := by
  unfold selectedV721Fill
  constructor
  · intro hw
    rw [hw, ← Category.assoc, Iso.inv_hom_id, Category.id_comp]
  · intro hw
    rw [← hw, ← Category.assoc, Iso.hom_inv_id, Category.id_comp]

theorem selectedV721All :
    (∀ w : (selectedV706Restrict A B (le_trans h k)).obj (L s) ⟶ L u,
      (selectedV706Restrict A B k).map (d s t h) ≫ d t u k =
        (selectedV720Transport A B L h k).hom ≫ w) ↔
    Subsingleton ((selectedV706Restrict A B (le_trans h k)).obj (L s) ⟶ L u) := by
  constructor
  · intro p
    exact ⟨fun x y => ((selectedV721Triangle A B L d h k x).mp (p x)).symm.trans
      ((selectedV721Triangle A B L d h k y).mp (p y))⟩
  · intro p w
    exact (selectedV721Triangle A B L d h k w).mpr (p.elim _ _)

theorem selectedV721Blind
    (w : (selectedV706Restrict A B (le_trans h k)).obj (L s) ⟶ L u)
    (q : SelectedV623Over u) (e : Edge) :
    selectedV718Weight A B u w q e =
      selectedV720Weight A B L d h (selectedV623Include k q) e +
      selectedV720Weight A B L d k q e :=
  (selectedV719Parallel A B u w (d s u (le_trans h k)) q e).trans
    (selectedV720Add A B L d h k q e)

end Triangle

structure SelectedV721Object where
  family : selectedV707Family A B
  glue : selectedV719Data A B family
  coherent : selectedV720Cocycle A B family glue

abbrev selectedV721Hom (X Y : SelectedV721Object A B) :=
  {f : selectedV711Family A B X.family Y.family //
    selectedV719Compatible A B X.glue Y.glue f}

theorem selectedV721Identity (X : SelectedV721Object A B) :
    selectedV719Compatible A B X.glue X.glue (fun s => 𝟙 (X.family s)) := by
  intro s t h
  simp

theorem selectedV721Compose {X Y Z : SelectedV721Object A B}
    (f : selectedV721Hom A B X Y) (g : selectedV721Hom A B Y Z) :
    selectedV719Compatible A B X.glue Z.glue (fun s => f.val s ≫ g.val s) := by
  intro s t h
  rw [Functor.map_comp, Category.assoc, g.property s t h, ← Category.assoc,
    f.property s t h, Category.assoc]

instance selectedV721Category : Category.{0} (SelectedV721Object A B) where
  Hom := selectedV721Hom A B
  id X := ⟨fun s => 𝟙 (X.family s), selectedV721Identity A B X⟩
  comp f g := ⟨fun s => f.val s ≫ g.val s, selectedV721Compose A B f g⟩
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

variable {X Y : SelectedV721Object A B}

def selectedV721Eval (s : Site) :
    SelectedV721Object A B ⥤ SelectedV688Space (selectedV700Site s) A B where
  obj D := D.family s
  map f := f.val s
  map_id _ := rfl
  map_comp _ _ := rfl

theorem selectedV721Faithful (f g : X ⟶ Y)
    (h : ∀ s, (selectedV721Eval A B s).map f = (selectedV721Eval A B s).map g) :
    f = g :=
  Subtype.ext (funext h)

def selectedV721Comparison {s t : Site} (h : s ≤ t) :
    selectedV721Eval A B s ⋙ selectedV706Restrict A B h ⟶ selectedV721Eval A B t where
  app D := D.glue s t h
  naturality _ _ f := f.property s t h

theorem selectedV721Inverse (f : X ⟶ Y)
    (i : ∀ s, X.family s ≅ Y.family s) (hi : ∀ s, (i s).hom = f.val s) :
    selectedV719Compatible A B Y.glue X.glue (fun s => (i s).inv) := by
  intro s t h
  have k : (selectedV706Restrict A B h).map (i s).hom ≫ Y.glue s t h =
      X.glue s t h ≫ (i t).hom := by
    rw [hi s, hi t]
    exact f.property s t h
  rw [← cancel_mono (i t).hom, Category.assoc, ← k, ← Category.assoc,
    ← Functor.map_comp, Iso.inv_hom_id, CategoryTheory.Functor.map_id, Category.id_comp,
    Category.assoc, Iso.inv_hom_id, Category.comp_id]

theorem selectedV721Iso (f : X ⟶ Y) :
    IsIso f ↔ ∀ s, IsIso ((selectedV721Eval A B s).map f) := by
  constructor
  · intro hf s
    exact (selectedV721Eval A B s).map_isIso f
  · intro hf
    let i : ∀ s, X.family s ≅ Y.family s := fun s =>
      by
        have h : IsIso (f.val s) := hf s
        exact asIso (f.val s)
    let g : Y ⟶ X := ⟨fun s => (i s).inv, selectedV721Inverse A B f i (fun _ => rfl)⟩
    refine ⟨⟨g, ?_, ?_⟩⟩
    · apply selectedV721Faithful A B
      intro s
      exact (i s).hom_inv_id
    · apply selectedV721Faithful A B
      intro s
      exact (i s).inv_hom_id

def selectedV721Object (D : SelectedV712Object A B) : SelectedV721Object A B where
  family := D.family
  glue s t h := (D.glue s t h).hom
  coherent := by
    intro s t u h k
    exact congrArg CategoryTheory.Iso.hom (selectedV710Cocycle A B D.family D.glue h k)

def selectedV721Include : SelectedV712Object A B ⥤ SelectedV721Object A B where
  obj := selectedV721Object A B
  map {D E} f := ⟨f.val, (selectedV719Specialize A B D.glue E.glue f.val).mpr f.property⟩
  map_id _ := rfl
  map_comp _ _ := rfl

def selectedV721FullyFaithful : (selectedV721Include A B).FullyFaithful where
  preimage {D E} f := ⟨f.val, (selectedV719Specialize A B D.glue E.glue f.val).mp f.property⟩
  map_preimage _ := rfl
  preimage_map _ := rfl

theorem selectedV721Invariant (i : X ≅ Y) {s t : Site} (h : s ≤ t)
    (q : SelectedV623Over t) (e : Edge) :
    selectedV720Weight A B X.family X.glue h q e =
      selectedV720Weight A B Y.family Y.glue h q e := by
  have hi := (selectedV721Iso A B i.hom).mp (by infer_instance)
  apply (selectedV719Order A B h (i.hom.val s) (i.hom.val t)
    (X.glue s t h) (Y.glue s t h) q e).1.mp
  exact ((selectedV718Classification A B s (i.hom.val s)).mp (hi s)
    (selectedV623Include h q) e).trans
    ((selectedV718Classification A B t (i.hom.val t)).mp (hi t) q e).symm

theorem selectedV721Image (D : SelectedV721Object A B) :
    (∃ E : SelectedV712Object A B, Nonempty ((selectedV721Include A B).obj E ≅ D)) ↔
      selectedV720Zero A B D.family D.glue := by
  constructor
  · rintro ⟨E, ⟨i⟩⟩ s t h q e
    exact (selectedV721Invariant A B i h q e).symm.trans
      ((selectedV718Classification A B t (E.glue s t h).hom).mp (by infer_instance) q e)
  · intro z
    have p := (selectedV720Iso A B D.family D.glue).mp z
    let c : selectedV710Data A B D.family := fun s t h => by
      letI := p s t h
      exact asIso (D.glue s t h)
    exact ⟨⟨D.family,c⟩, ⟨eqToIso (by rfl)⟩⟩

theorem selectedV721Effective (D : SelectedV721Object A B) :
    (∃ E : SelectedV712Object A B, Nonempty ((selectedV721Include A B).obj E ≅ D)) ↔
      ∃ U : SelectedV688Space selectedV688GlobalH A B,
        Nonempty (selectedV710Frame A B D.family U) :=
  (selectedV721Image A B D).trans (selectedV720Frame A B D.family D.glue)

#print axioms selectedV721Fill
#print axioms selectedV721Triangle
#print axioms selectedV721All
#print axioms selectedV721Blind
#print axioms SelectedV721Object
#print axioms selectedV721Hom
#print axioms selectedV721Identity
#print axioms selectedV721Compose
#print axioms selectedV721Category
#print axioms selectedV721Eval
#print axioms selectedV721Faithful
#print axioms selectedV721Comparison
#print axioms selectedV721Inverse
#print axioms selectedV721Iso
#print axioms selectedV721Object
#print axioms selectedV721Include
#print axioms selectedV721FullyFaithful
#print axioms selectedV721Invariant
#print axioms selectedV721Image
#print axioms selectedV721Effective
end
end KUOS.Architecture.QiC60SharedEdgeV721
