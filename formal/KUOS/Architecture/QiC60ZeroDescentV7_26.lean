import KUOS.Architecture.QiC60CoherentBicategoryV7_25

/-! Directed inclusion, zero comparison weights and the restricted biequivalence criterion.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV726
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

variable {a b : Fin 9}
variable (A B C D E : SelectedV688Vertex a b)

theorem selectedV726CompareLeft (X : SelectedV712Object A B) :
    (selectedV724Include A A B).app (selectedV715Unit A,X) ≪≫
      (selectedV725Left A B).app ((selectedV721Include A B).obj X) =
    (selectedV721Include A B).mapIso
      ((selectedV715Left A B).app X) :=
  selectedV725Thin A B _ _

theorem selectedV726CompareRight (X : SelectedV712Object A B) :
    (selectedV724Include A B B).app (X,selectedV715Unit B) ≪≫
      (selectedV725Right A B).app ((selectedV721Include A B).obj X) =
    (selectedV721Include A B).mapIso
      ((selectedV715Right A B).app X) :=
  selectedV725Thin A B _ _

theorem selectedV726CompareAssoc (X : SelectedV712Object A B)
    (Y : SelectedV712Object B C)
    (Z : SelectedV712Object C D) :
    (selectedV724Include A C D).app
      ((selectedV714Compose A B C).obj (X,Y),Z) ≪≫
    (selectedV725Post A C D ((selectedV721Include C D).obj Z)).mapIso
      ((selectedV724Include A B C).app (X,Y)) ≪≫
    (selectedV725Assoc A B C D).app (((selectedV721Include A B).obj X,
      (selectedV721Include B C).obj Y),(selectedV721Include C D).obj Z) =
    (selectedV721Include A D).mapIso ((selectedV715Assoc A B C D).app ((X,Y),Z)) ≪≫
    (selectedV724Include A B D).app
      (X,(selectedV714Compose B C D).obj (Y,Z)) ≪≫
    (selectedV725Pre A B D ((selectedV721Include A B).obj X)).mapIso
      ((selectedV724Include B C D).app (Y,Z)) :=
  selectedV725Thin A D _ _

theorem selectedV726MapLeft (X : SelectedV712Object A B) {Y Y' : SelectedV712Object B C}
    (g : Y ⟶ Y') :
    (selectedV721Include A C).map ((selectedV715Pre A B C X).map g) =
      ((selectedV724Include A B C).app (X,Y)).hom ≫
      (selectedV725Pre A B C ((selectedV721Include A B).obj X)).map
        ((selectedV721Include B C).map g) ≫
      ((selectedV724Include A B C).app (X,Y')).inv := by
  refine (selectedV716Natural (selectedV724Include A B C)
    ((𝟙 X,g) : (X,Y) ⟶ (X,Y'))).trans ?_
  exact congrArg (fun i => ((selectedV724Include A B C).app (X,Y)).hom ≫
    (selectedV724Compose A B C).map ((i,(selectedV721Include B C).map g) :
      ((selectedV721Include A B).obj X,(selectedV721Include B C).obj Y) ⟶
      ((selectedV721Include A B).obj X,(selectedV721Include B C).obj Y')) ≫
    ((selectedV724Include A B C).app (X,Y')).inv) ((selectedV721Include A B).map_id X)

theorem selectedV726MapRight {X X' : SelectedV712Object A B} (f : X ⟶ X')
    (Y : SelectedV712Object B C) :
    (selectedV721Include A C).map ((selectedV715Post A B C Y).map f) =
      ((selectedV724Include A B C).app (X,Y)).hom ≫
      (selectedV725Post A B C ((selectedV721Include B C).obj Y)).map
        ((selectedV721Include A B).map f) ≫
      ((selectedV724Include A B C).app (X',Y)).inv := by
  refine (selectedV716Natural (selectedV724Include A B C)
    ((f,𝟙 Y) : (X,Y) ⟶ (X',Y))).trans ?_
  exact congrArg (fun i => ((selectedV724Include A B C).app (X,Y)).hom ≫
    (selectedV724Compose A B C).map (((selectedV721Include A B).map f,i) :
      ((selectedV721Include A B).obj X,(selectedV721Include B C).obj Y) ⟶
      ((selectedV721Include A B).obj X',(selectedV721Include B C).obj Y)) ≫
    ((selectedV724Include A B C).app (X',Y)).inv) ((selectedV721Include B C).map_id Y)

def selectedV726Include (a b : Fin 9) :
    Pseudofunctor (SelectedV716Vertex a b) (SelectedV725Vertex a b) where
  toPrelaxFunctor := PrelaxFunctor.mkOfHomFunctors
    (fun P : SelectedV716Vertex a b => (⟨P.val⟩ : SelectedV725Vertex a b))
    (fun P Q => selectedV721Include P.val Q.val)
  mapId _ := Iso.refl _
  mapComp := fun {P Q R} X Y => (selectedV724Include P.val Q.val R.val).app (X,Y)
  map₂_whisker_left := fun {P Q R} X {_ _} g => selectedV726MapLeft P.val Q.val R.val X g
  map₂_whisker_right := fun {P Q R} {_ _} f Y => selectedV726MapRight P.val Q.val R.val f Y
  map₂_associator := fun {P Q R S} X Y Z => selectedV717Cancel
    (selectedV726CompareAssoc P.val Q.val R.val S.val X Y Z)
  map₂_left_unitor := by
    intro P Q X
    have h := congrArg CategoryTheory.Iso.hom (selectedV726CompareLeft P.val Q.val X).symm
    exact h.trans (congrArg (fun i =>
      ((selectedV724Include P.val P.val Q.val).app (selectedV715Unit P.val,X)).hom ≫ i)
      ((Category.id_comp _).symm.trans (congrArg (fun t => t ≫
        ((selectedV725Left P.val Q.val).app ((selectedV721Include P.val Q.val).obj X)).hom)
        ((selectedV725Post P.val P.val Q.val ((selectedV721Include P.val Q.val).obj X)).map_id
          (selectedV725Unit P.val)).symm)))
  map₂_right_unitor := by
    intro P Q X
    have h := congrArg CategoryTheory.Iso.hom (selectedV726CompareRight P.val Q.val X).symm
    exact h.trans (congrArg (fun i =>
      ((selectedV724Include P.val Q.val Q.val).app (X,selectedV715Unit Q.val)).hom ≫ i)
      ((Category.id_comp _).symm.trans (congrArg (fun t => t ≫
        ((selectedV725Right P.val Q.val).app ((selectedV721Include P.val Q.val).obj X)).hom)
        ((selectedV725Pre P.val Q.val Q.val ((selectedV721Include P.val Q.val).obj X)).map_id
          (selectedV725Unit Q.val)).symm)))

theorem selectedV726Surjective (a b : Fin 9) :
    Function.Surjective (selectedV726Include a b).obj := by
  intro X
  exact ⟨⟨X.val⟩, rfl⟩


def selectedV726Global (a b : Fin 9) :=
  (selectedV717Comparison a b).comp (selectedV726Include a b)

def selectedV726LocalFull (P Q : SelectedV716Vertex a b) :
    ((selectedV726Include a b).mapFunctor P Q).FullyFaithful :=
  selectedV721FullyFaithful P.val Q.val

def selectedV726GlobalFull (P Q : SelectedV717Vertex a b) :
    ((selectedV726Global a b).mapFunctor P Q).FullyFaithful :=
  selectedV723Full P.val Q.val

abbrev SelectedV726Zero :=
  {X : SelectedV721Object A B // selectedV720Zero A B X.family X.glue}

instance selectedV726Category : Category.{0} (SelectedV726Zero A B) where
  Hom X Y := X.val ⟶ Y.val
  id X := 𝟙 X.val
  comp f g := f ≫ g
  id_comp f := Category.id_comp f
  comp_id f := Category.comp_id f
  assoc f g h := Category.assoc f g h

def selectedV726Restrict : SelectedV712Object A B ⥤ SelectedV726Zero A B where
  obj X := ⟨selectedV721Object A B X, (selectedV721Image A B _).mp ⟨X,⟨Iso.refl _⟩⟩⟩
  map f := (selectedV721Include A B).map f
  map_id := (selectedV721Include A B).map_id
  map_comp := (selectedV721Include A B).map_comp

def selectedV726Recover (X : SelectedV726Zero A B) : SelectedV712Object A B where
  family := X.val.family
  glue s t h := by
    letI := (selectedV720Iso A B X.val.family X.val.glue).mp X.property s t h
    exact asIso (X.val.glue s t h)

def selectedV726Exact : SelectedV712Object A B ≃ SelectedV726Zero A B where
  toFun := (selectedV726Restrict A B).obj
  invFun := selectedV726Recover A B
  left_inv := by
    rintro ⟨l,d⟩
    apply congrArg (SelectedV712Object.mk l)
    funext s t h
    exact selectedV710IsoExt t _ _
  right_inv X := Subtype.ext (by rfl)

def selectedV726Full : (selectedV726Restrict A B).FullyFaithful where
  preimage f := (selectedV721FullyFaithful A B).preimage f
  map_preimage f := (selectedV721FullyFaithful A B).map_preimage f
  preimage_map f := (selectedV721FullyFaithful A B).preimage_map f

theorem selectedV726Equivalence : (selectedV726Restrict A B).IsEquivalence := by
  let h := selectedV726Full A B
  exact { full := h.full, faithful := h.faithful, essSurj := ⟨fun X =>
    ⟨selectedV726Recover A B X, ⟨eqToIso ((selectedV726Exact A B).apply_symm_apply X)⟩⟩⟩ }

structure SelectedV726Vertex (a b : Fin 9) where
  val : SelectedV688Vertex a b

def selectedV726Iso {X Y : SelectedV726Zero A B} (i : X.val ≅ Y.val) : X ≅ Y where
  hom := i.hom
  inv := i.inv
  hom_inv_id := i.hom_inv_id
  inv_hom_id := i.inv_hom_id

instance selectedV726Bicategory : Bicategory.{0,0} (SelectedV726Vertex a b) where
  Hom P Q := SelectedV726Zero P.val Q.val
  id P := (selectedV726Restrict P.val P.val).obj (selectedV715Unit P.val)
  comp := fun {P Q R} X Y => ⟨selectedV724Object P.val Q.val R.val X.val Y.val,
    (selectedV724Zero P.val Q.val R.val X.val Y.val).mpr ⟨X.property,Y.property⟩⟩
  homCategory P Q := selectedV726Category P.val Q.val
  whiskerLeft := fun {P Q R} X {Y Z} f =>
    (selectedV725Pre P.val Q.val R.val X.val).map (X := Y.val) (Y := Z.val) f
  whiskerRight := fun {P Q R} {X Y} f Z =>
    (selectedV725Post P.val Q.val R.val Z.val).map (X := X.val) (Y := Y.val) f
  associator := fun {P Q R S} X Y Z => selectedV726Iso P.val S.val
    ((selectedV725Assoc P.val Q.val R.val S.val).app ((X.val,Y.val),Z.val))
  leftUnitor := fun {P Q} X => selectedV726Iso P.val Q.val ((selectedV725Left P.val Q.val).app X.val)
  rightUnitor := fun {P Q} X => selectedV726Iso P.val Q.val ((selectedV725Right P.val Q.val).app X.val)
  whiskerLeft_id := fun {P Q R} X Y => (selectedV725Pre P.val Q.val R.val X.val).map_id Y.val
  whiskerLeft_comp := fun {P Q R} X {_ _ _} f g => (selectedV725Pre P.val Q.val R.val X.val).map_comp f g
  id_whiskerLeft := fun {P Q} {_ _} f => selectedV716Natural (selectedV725Left P.val Q.val) f
  comp_whiskerLeft := fun {P Q R S} X Y {_ _} f => selectedV725LeftComp P.val Q.val R.val S.val X.val Y.val f
  id_whiskerRight := fun {P Q R} X Y => (selectedV725Post P.val Q.val R.val Y.val).map_id X.val
  comp_whiskerRight := fun {P Q R} {_ _ _} f g Y => (selectedV725Post P.val Q.val R.val Y.val).map_comp f g
  whiskerRight_id := fun {P Q} {_ _} f => selectedV716Natural (selectedV725Right P.val Q.val) f
  whiskerRight_comp := fun {P Q R S} {_ _} f Y Z => selectedV725RightComp P.val Q.val R.val S.val f Y.val Z.val
  whisker_assoc := fun {P Q R S} X {Y Y'} f Z =>
    selectedV716Natural (selectedV725Assoc P.val Q.val R.val S.val)
      (((𝟙 X.val, f), 𝟙 Z.val) : ((X.val,Y.val),Z.val) ⟶ ((X.val,Y'.val),Z.val))
  whisker_exchange := fun {P Q R} {_ _ _ _} f g => selectedV725Exchange P.val Q.val R.val f g
  pentagon := fun {P Q R S T} W X Y Z => congrArg CategoryTheory.Iso.hom
    (selectedV725Pentagon P.val Q.val R.val S.val T.val W.val X.val Y.val Z.val)
  triangle := fun {P Q R} X Y => congrArg CategoryTheory.Iso.hom
    (selectedV725Triangle P.val Q.val R.val X.val Y.val)


def selectedV726Factor (a b : Fin 9) :
    Pseudofunctor (SelectedV716Vertex a b) (SelectedV726Vertex a b) where
  toPrelaxFunctor := PrelaxFunctor.mkOfHomFunctors
    (fun P : SelectedV716Vertex a b => (⟨P.val⟩ : SelectedV726Vertex a b))
    (fun P Q => selectedV726Restrict P.val Q.val)
  mapId _ := Iso.refl _
  mapComp := fun {P Q R} X Y => selectedV726Iso P.val R.val
    ((selectedV724Include P.val Q.val R.val).app (X,Y))
  map₂_whisker_left := fun {P Q R} X {_ _} g => selectedV726MapLeft P.val Q.val R.val X g
  map₂_whisker_right := fun {P Q R} {_ _} f Y => selectedV726MapRight P.val Q.val R.val f Y
  map₂_associator := fun {P Q R S} X Y Z => selectedV717Cancel
    (selectedV726CompareAssoc P.val Q.val R.val S.val X Y Z)
  map₂_left_unitor := fun {_ _} X => (selectedV726Include a b).map₂_left_unitor X
  map₂_right_unitor := fun {_ _} X => (selectedV726Include a b).map₂_right_unitor X

theorem selectedV726Onto (a b : Fin 9) :
    Function.Surjective (selectedV726Factor a b).obj :=
  fun X => ⟨⟨X.val⟩,rfl⟩

theorem selectedV726Local (P Q : SelectedV716Vertex a b) :
    ((selectedV726Factor a b).mapFunctor P Q).IsEquivalence :=
  selectedV726Equivalence P.val Q.val

def selectedV726RestrictedGlobal (a b : Fin 9) :=
  (selectedV717Comparison a b).comp (selectedV726Factor a b)

theorem selectedV726GlobalOnto (a b : Fin 9) :
    Function.Surjective (selectedV726RestrictedGlobal a b).obj :=
  fun X => ⟨⟨X.val⟩,rfl⟩

theorem selectedV726GlobalLocal (P Q : SelectedV717Vertex a b) :
    ((selectedV726RestrictedGlobal a b).mapFunctor P Q).IsEquivalence := by
  letI := selectedV717LocalEquivalence P Q
  letI := selectedV726Equivalence P.val Q.val
  change ((selectedV717Comparison a b).mapFunctor P Q ⋙
    selectedV726Restrict P.val Q.val).IsEquivalence
  infer_instance

theorem selectedV726Proper :
    ∃ T : SelectedV688Vertex 0 0,
      ¬ ((selectedV726Include 0 0).mapFunctor ⟨T⟩ ⟨T⟩).EssSurj ∧
      ¬ ((selectedV726Global 0 0).mapFunctor ⟨T⟩ ⟨T⟩).EssSurj := by
  obtain ⟨T,h,_⟩ := selectedV722Closed
  refine ⟨T,h,?_⟩
  intro k
  apply h
  refine ⟨fun D => ?_⟩
  obtain ⟨U,i⟩ := k.mem_essImage D
  exact ⟨(selectedV713Comparison T T).obj U,i⟩

#print axioms selectedV726CompareLeft
#print axioms selectedV726CompareRight
#print axioms selectedV726CompareAssoc
#print axioms selectedV726MapLeft
#print axioms selectedV726MapRight
#print axioms selectedV726Include
#print axioms selectedV726Surjective
#print axioms selectedV726Global
#print axioms selectedV726LocalFull
#print axioms selectedV726GlobalFull
#print axioms SelectedV726Zero
#print axioms selectedV726Category
#print axioms selectedV726Restrict
#print axioms selectedV726Recover
#print axioms selectedV726Exact
#print axioms selectedV726Full
#print axioms selectedV726Equivalence
#print axioms SelectedV726Vertex
#print axioms selectedV726Iso
#print axioms selectedV726Bicategory
#print axioms selectedV726Factor
#print axioms selectedV726Onto
#print axioms selectedV726Local
#print axioms selectedV726RestrictedGlobal
#print axioms selectedV726GlobalOnto
#print axioms selectedV726GlobalLocal
#print axioms selectedV726Proper
end
end KUOS.Architecture.QiC60SharedEdgeV726
