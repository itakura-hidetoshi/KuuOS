import KUOS.Architecture.QiC60EntranceCutV7_93
import Mathlib.CategoryTheory.Bicategory.FunctorBicategory.Oplax

/-! Directed C60 endopseudofunctors, oplax mixed law and strict lifting tests.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV794
open KUOS.Architecture.QiC60SharedEdgeV793
open KUOS.Architecture.QiC60SharedEdgeV733
open KUOS.Architecture.QiC60SharedEdgeV732
open KUOS.Architecture.QiC60SharedEdgeV731
open KUOS.Architecture.QiC60SharedEdgeV691
open KUOS.Architecture.QiC60SharedEdgeV792
open KUOS.Architecture.QiC60SharedEdgeV698
open KUOS.Architecture.QiC60SharedEdgeV791
open KUOS.Architecture.QiC60SharedEdgeV790
open KUOS.Architecture.QiC60SharedEdgeV789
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


open scoped CategoryTheory.Prod


variable {a b : Fin 9}
variable (A B C : SelectedV688Vertex a b)

section
variable {E : Type} [Category.{0} E] {X X' Y Y' : E}

theorem selectedV794Slide (i : X ≅ Y) (j : X' ≅ Y') (f : X ⟶ X') (g : Y ⟶ Y')
    (h : f ≫ j.hom = i.hom ≫ g) : g = i.inv ≫ f ≫ j.hom := by
  rw [h,← Category.assoc,i.inv_hom_id,Category.id_comp]

end

theorem selectedV794TComp (P Q R : SelectedV725Vertex a b) (X : P ⟶ Q) (Y : Q ⟶ R) :
    ((selectedV732T a b).mapComp X Y).hom = selectedV791T P.val Q.val R.val X Y :=
  (selectedV787Rigid P.val R.val ((selectedV732T a b).mapComp X Y)
    (selectedV791T P.val Q.val R.val X Y)).symm

def selectedV794Id :
    (selectedV786Comonad A A).obj (selectedV725Unit A) ≅ selectedV725Unit A :=
  letI := (selectedV785Zero A A _).mpr (selectedV792UnitZero A)
  asIso ((selectedV784Adj A A).counit.app (selectedV725Unit A))

theorem selectedV794Left (X : SelectedV721Object A B)
    {Y Y' : SelectedV721Object B C} (g : Y ⟶ Y') :
    (selectedV786Comonad A C).map ((selectedV725Pre A B C X).map g) =
      (selectedV793Iso A B C X Y).inv ≫
        (selectedV725Pre A B C ((selectedV786Comonad A B).obj X)).map ((selectedV786Comonad B C).map g) ≫
        (selectedV793Iso A B C X Y').hom := by
  apply selectedV794Slide (selectedV793Iso A B C X Y) (selectedV793Iso A B C X Y')
  have h := selectedV792CNatural A B C X Y (𝟙 X) g
  erw [(selectedV786Comonad A B).toFunctor.map_id] at h
  exact h

theorem selectedV794Right {X X' : SelectedV721Object A B} (f : X ⟶ X')
    (Y : SelectedV721Object B C) :
    (selectedV786Comonad A C).map ((selectedV725Post A B C Y).map f) =
      (selectedV793Iso A B C X Y).inv ≫
        (selectedV725Post A B C ((selectedV786Comonad B C).obj Y)).map ((selectedV786Comonad A B).map f) ≫
        (selectedV793Iso A B C X' Y).hom := by
  apply selectedV794Slide (selectedV793Iso A B C X Y) (selectedV793Iso A B C X' Y)
  have h := selectedV792CNatural A B C X Y f (𝟙 Y)
  erw [(selectedV786Comonad B C).toFunctor.map_id] at h
  exact h

def selectedV794C (a b : Fin 9) : Pseudofunctor (SelectedV725Vertex a b) (SelectedV725Vertex a b) where
  toPrelaxFunctor := PrelaxFunctor.mkOfHomFunctors
    (fun P : SelectedV725Vertex a b => P)
    (fun P Q => (selectedV786Comonad P.val Q.val).toFunctor)
  mapId P := selectedV794Id P.val
  mapComp := fun {P Q R} X Y => (selectedV793Iso P.val Q.val R.val X Y).symm
  map₂_whisker_left := fun {P Q R} X {_ _} g => selectedV794Left P.val Q.val R.val X g
  map₂_whisker_right := fun {P Q R} {_ _} f Y => selectedV794Right P.val Q.val R.val f Y
  map₂_associator := by
    intro P Q R S X Y Z
    symm
    exact selectedV787Rigid P.val S.val ((selectedV786Comonad P.val S.val).toFunctor.mapIso (α_ X Y Z)) _
  map₂_left_unitor := by
    intro P Q X
    symm
    exact selectedV787Rigid P.val Q.val ((selectedV786Comonad P.val Q.val).toFunctor.mapIso (λ_ X)) _
  map₂_right_unitor := by
    intro P Q X
    symm
    exact selectedV787Rigid P.val Q.val ((selectedV786Comonad P.val Q.val).toFunctor.mapIso (ρ_ X)) _

theorem selectedV794Entry (D : SelectedV721Object A B)
    (f g : (selectedV786Comonad A B).obj D ⟶ D) : f = g := by
  have z := selectedV792CZero A B D
  have h (r : (selectedV786Comonad A B).obj D ⟶ D) :
      r = (selectedV786Comonad A B).ε.app D := by
    have k := selectedV791InEq A B z r
    rw [selectedV723End A B (selectedV791In A B z r),Category.id_comp] at k
    exact k.symm
  exact (h f).trans (h g).symm

theorem selectedV794Transport (D : SelectedV721Object A B)
    {X Y : SelectedV721Object A B}
    (i : X ≅ (selectedV786Comonad A B).obj D) (j : Y ≅ D) (f g : X ⟶ Y) : f = g := by
  apply (cancel_epi i.inv).mp
  apply (cancel_mono j.hom).mp
  exact selectedV794Entry A B D _ _

def selectedV794Counit (a b : Fin 9) :
    Oplax.OplaxTrans (selectedV794C a b).toOplax
      (Pseudofunctor.id (SelectedV725Vertex a b)).toOplax where
  app P := selectedV725Unit P.val
  naturality := fun {P Q} X =>
    ((selectedV725Right P.val Q.val).app ((selectedV794C a b).map X)).hom ≫
      (selectedV784Adj P.val Q.val).counit.app X ≫ ((selectedV725Left P.val Q.val).app X).inv
  naturality_naturality := fun {P Q} {_ _} f => selectedV732Square
    ((selectedV725Right P.val Q.val).hom.naturality ((selectedV794C a b).map₂ f))
    (selectedV784Counit P.val Q.val f)
    ((selectedV725Left P.val Q.val).inv.naturality f)
  naturality_id := fun P =>
    selectedV794Transport P.val P.val (selectedV725Unit P.val)
      ((selectedV725Right P.val P.val).app ((selectedV794C a b).map (𝟙 P)))
      ((selectedV725Left P.val P.val).app (selectedV725Unit P.val)) _ _
  naturality_comp := fun {P Q R} X Y =>
    selectedV794Transport P.val R.val (selectedV724Object P.val Q.val R.val X Y)
      ((selectedV725Right P.val R.val).app ((selectedV794C a b).map (X ≫ Y)))
      ((selectedV725Left P.val R.val).app (selectedV724Object P.val Q.val R.val X Y)) _ _


section Strong
open scoped CategoryTheory.Pseudofunctor.StrongTrans
variable (a b)

def selectedV794CC := (selectedV794C a b).comp (selectedV794C a b)
def selectedV794CCC := (selectedV794CC a b).comp (selectedV794C a b)

def selectedV794Delta : selectedV794C a b ⟶ selectedV794CC a b :=
  selectedV733Lift (selectedV733Directed a b) _ _ (fun P => selectedV725Unit P.val)
    (fun P Q => selectedV733WrapDirected P.val Q.val (selectedV786CC P.val Q.val).symm)

def selectedV794Inner : selectedV794CC a b ⟶ selectedV794CCC a b :=
  selectedV733Lift (selectedV733Directed a b) _ _ (fun P => selectedV725Unit P.val)
    (fun P Q => selectedV733WrapDirected P.val Q.val
      (CategoryTheory.Functor.isoWhiskerRight (selectedV786CC P.val Q.val).symm
        (selectedV786Comonad P.val Q.val).toFunctor))

def selectedV794Outer : selectedV794CC a b ⟶ selectedV794CCC a b :=
  selectedV733Lift (selectedV733Directed a b) _ _ (fun P => selectedV725Unit P.val)
    (fun P Q => selectedV733WrapDirected P.val Q.val
      (CategoryTheory.Functor.isoWhiskerLeft (selectedV786Comonad P.val Q.val).toFunctor
        (selectedV786CC P.val Q.val).symm))

def selectedV794Coassoc :
    selectedV794Delta a b ≫ selectedV794Inner a b ≅ selectedV794Delta a b ≫ selectedV794Outer a b :=
  selectedV733Modify (selectedV733Directed a b) _ _ (fun _ => Iso.refl _)

theorem selectedV794CoassocUnique
    (i : selectedV794Delta a b ≫ selectedV794Inner a b ≅ selectedV794Delta a b ≫ selectedV794Outer a b) :
    i = selectedV794Coassoc a b :=
  selectedV733Coherence (selectedV733Directed a b) _ _
end Strong

def selectedV794TC (a b : Fin 9) := (selectedV794C a b).comp (selectedV732T a b)
def selectedV794CT (a b : Fin 9) := (selectedV732T a b).comp (selectedV794C a b)

section
variable {E : Type} [Category.{0} E] {U V W X Y Z : E}

theorem selectedV794Rotate (i : U ≅ V) (j : W ≅ X) (d : V ⟶ Y) (r : Y ⟶ X)
    (l : U ⟶ Z) (k : Z ⟶ W) (h : i.hom ≫ d ≫ r = l ≫ k ≫ j.hom) :
    d ≫ r ≫ j.inv = (i.inv ≫ l) ≫ k := by
  apply (cancel_epi i.hom).mp
  rw [← Category.assoc d,← Category.assoc i.hom,h,Category.assoc,Category.assoc,
    j.hom_inv_id,Category.comp_id,← Category.assoc i.hom,i.hom_inv_id_assoc]
end

section
variable {E : Type} [Bicategory.{0,0} E] {P Q R : E}
variable {X X' : P ⟶ Q} {Y Y' : Q ⟶ R} {U V : P ⟶ R}

theorem selectedV794Wrap (d : U ⟶ V) (i : U ⟶ X ≫ Y) (j : V ⟶ X' ≫ Y')
    (x : X ⟶ X') (y : Y ⟶ Y') (h : d ≫ j = i ≫ X ◁ y ≫ x ▷ Y') :
    ((ρ_ U).hom ≫ d ≫ (λ_ V).inv) ≫ 𝟙 P ◁ j =
      i ▷ 𝟙 R ≫ (α_ X Y (𝟙 R)).hom ≫ X ◁ ((ρ_ Y).hom ≫ y ≫ (λ_ Y').inv) ≫
      (α_ X (𝟙 Q) Y').inv ≫ ((ρ_ X).hom ≫ x ≫ (λ_ X').inv) ▷ Y' ≫
      (α_ (𝟙 P) X' Y').hom := by
  rw [Category.assoc,Category.assoc,← Bicategory.leftUnitor_inv_naturality,
    ← Category.assoc d,h]
  bicategory
end

theorem selectedV794Pair (P Q R : SelectedV725Vertex a b)
    {X X' : P ⟶ Q} {Y Y' : Q ⟶ R} (x : X ⟶ X') (y : Y ⟶ Y') :
    (selectedV724Compose P.val Q.val R.val).map (x ×ₘ y) = X ◁ y ≫ x ▷ Y' := by
  have h := selectedV792Pair P.val Q.val R.val (𝟙 X) y x (𝟙 Y')
  rw [Category.id_comp,Category.comp_id] at h
  exact h.symm

theorem selectedV794Horizontal (P Q R : SelectedV725Vertex a b) (X : P ⟶ Q) (Y : Q ⟶ R) :
    (selectedV786Order P.val R.val).app (X ≫ Y) ≫ ((selectedV794CT a b).mapComp X Y).hom =
    ((selectedV794TC a b).mapComp X Y).hom ≫
      (selectedV724Compose P.val Q.val R.val).map
        ((selectedV786Order P.val Q.val).app X ×ₘ (selectedV786Order Q.val R.val).app Y) := by
  let A := P.val
  let B := Q.val
  let D := R.val
  let T := (selectedV729Monad A D).toFunctor
  let K := (selectedV786Comonad A D).toFunctor
  let L := selectedV794C a b
  have h := selectedV794Rotate (T.mapIso (selectedV793Iso A B D X Y))
    (selectedV793Iso A B D ((selectedV729Monad A B).obj X) ((selectedV729Monad B D).obj Y))
    ((selectedV786Order A D).app (X ≫ Y)) (K.map (selectedV791T A B D X Y))
    (selectedV791T A B D (L.map X) (L.map Y))
    ((selectedV724Compose A B D).map ((selectedV786Order A B).app X ×ₘ (selectedV786Order B D).app Y))
    (selectedV791Horizontal A B D X Y)
  change (selectedV786Order A D).app (X ≫ Y) ≫ K.map ((selectedV732T a b).mapComp X Y).hom ≫
    (selectedV793Iso A B D ((selectedV729Monad A B).obj X) ((selectedV729Monad B D).obj Y)).inv =
    (T.map (selectedV793Iso A B D X Y).inv ≫ ((selectedV732T a b).mapComp (L.map X) (L.map Y)).hom) ≫ _
  rw [selectedV794TComp P Q R X Y,selectedV794TComp P Q R (L.map X) (L.map Y)]
  exact h

def selectedV794Law (a b : Fin 9) :
    Oplax.OplaxTrans (selectedV794TC a b).toOplax (selectedV794CT a b).toOplax where
  app P := selectedV725Unit P.val
  naturality := fun {P Q} X =>
    ((selectedV725Right P.val Q.val).app ((selectedV794TC a b).map X)).hom ≫
      (selectedV786Order P.val Q.val).app X ≫
        ((selectedV725Left P.val Q.val).app ((selectedV794CT a b).map X)).inv
  naturality_naturality := fun {P Q} {_ _} f => selectedV732Square
    ((selectedV725Right P.val Q.val).hom.naturality ((selectedV794TC a b).map₂ f))
    ((selectedV786Order P.val Q.val).naturality f)
    ((selectedV725Left P.val Q.val).inv.naturality ((selectedV794CT a b).map₂ f))
  naturality_id := fun P => selectedV787Rigid P.val P.val
    (((selectedV725Right P.val P.val).app ((selectedV794TC a b).map (𝟙 P))) ≪≫
      (selectedV794TC a b).mapId P ≪≫ ((selectedV725Left P.val P.val).app (𝟙 P)).symm) _
    |>.trans (selectedV787Rigid P.val P.val
      (((selectedV725Right P.val P.val).app ((selectedV794TC a b).map (𝟙 P))) ≪≫
        (selectedV794TC a b).mapId P ≪≫ ((selectedV725Left P.val P.val).app (𝟙 P)).symm) _).symm
  naturality_comp := by
    intro P Q R X Y
    have h := selectedV794Horizontal P Q R X Y
    erw [selectedV794Pair P Q R (X := (selectedV794TC a b).map X)
      (X' := (selectedV794CT a b).map X) (Y := (selectedV794TC a b).map Y)
      (Y' := (selectedV794CT a b).map Y)] at h
    exact selectedV794Wrap (E := SelectedV725Vertex a b) (P := P) (Q := Q) (R := R)
      (X := (selectedV794TC a b).map X) (Y := (selectedV794TC a b).map Y)
      (X' := (selectedV794CT a b).map X) (Y' := (selectedV794CT a b).map Y)
      ((selectedV786Order P.val R.val).app (X ≫ Y)) ((selectedV794TC a b).mapComp X Y).hom
      ((selectedV794CT a b).mapComp X Y).hom ((selectedV786Order P.val Q.val).app X)
      ((selectedV786Order Q.val R.val).app Y) h

theorem selectedV794Criterion (P Q : SelectedV725Vertex a b) (X : P ⟶ Q) :
    IsIso ((selectedV794Law a b).naturality X) ↔
      selectedV720Zero P.val Q.val X.family X.glue := by
  let i := (selectedV725Right P.val Q.val).app ((selectedV794TC a b).map X)
  let j := (selectedV725Left P.val Q.val).app ((selectedV794CT a b).map X)
  let d := (selectedV786Order P.val Q.val).app X
  have h := selectedV787Invertible P.val Q.val _ (selectedV787Mixed P.val Q.val) X
  change IsIso (i.hom ≫ d ≫ j.inv) ↔ _
  constructor
  · intro e
    apply h.mp
    apply (selectedV791Reverse P.val Q.val d).mp
    exact ⟨j.inv ≫ inv (i.hom ≫ d ≫ j.inv) ≫ i.hom⟩
  · intro z
    haveI : IsIso d := h.mpr z
    infer_instance

theorem selectedV794Obstruction :
    ∃ (P : SelectedV725Vertex 0 0) (X : P ⟶ P),
      IsEmpty ((𝟙 P ≫ (selectedV794CT 0 0).map X) ⟶ ((selectedV794TC 0 0).map X ≫ 𝟙 P)) := by
  obtain ⟨U,_,Y,_,_,bad⟩ := selectedV787Closed
  let P : SelectedV725Vertex 0 0 := ⟨U⟩
  let X : P ⟶ P := Y
  refine ⟨P,X,⟨fun f => bad.false ?_⟩⟩
  exact ((selectedV725Left U U).app ((selectedV794CT 0 0).map X)).inv ≫ f ≫
    ((selectedV725Right U U).app ((selectedV794TC 0 0).map X)).hom

section
open scoped CategoryTheory.Oplax.OplaxTrans
attribute [local instance] CategoryTheory.Oplax.OplaxTrans.OplaxFunctor.bicategory
variable {D E : Type} [Bicategory.{0,0} D] [Bicategory.{0,0} E]
variable {F G H : OplaxFunctor D E}

theorem selectedV794Exchange {u v : F ⟶ G} {w z : G ⟶ H} (f : u ⟶ v) (g : w ⟶ z) :
    u ◁ g ≫ f ▷ z = f ▷ w ≫ v ◁ g := Bicategory.whisker_exchange f g

theorem selectedV794Modification {u v : F ⟶ G} (m : u ⟶ v) {P Q : D} (X : P ⟶ Q) :
    F.map X ◁ m.as.app Q ≫ v.naturality X = u.naturality X ≫ m.as.app P ▷ G.map X :=
  m.as.naturality X

def selectedV794TriangleAt (u : F ⟶ G) (v : G ⟶ H) : Prop :=
  (α_ u (𝟙 G) v).hom ≫ u ◁ (λ_ v).hom = (ρ_ u).hom ▷ v

theorem selectedV794TriangleAll (u : F ⟶ G) (v : G ⟶ H) : selectedV794TriangleAt u v :=
  Bicategory.triangle u v

theorem selectedV794Triangle (a b : Fin 9) :
    selectedV794TriangleAt (F := (selectedV794C a b).toOplax)
      (G := (Pseudofunctor.id (SelectedV725Vertex a b)).toOplax) (H := (selectedV732T a b).toOplax)
      (selectedV794Counit a b) (selectedV732Unit a b) :=
  selectedV794TriangleAll _ _
end

section Strict
/- A fixed 1-category and strict local 2-categories are inputs here.
   The remaining data are the outer composition functors on 2- and 3-cells. -/
variable {V : Type} [Category.{0} V]
variable (S : ∀ A B : V, SelectedV691Strict (A ⟶ B))
variable (K : ∀ {A B C : V} (f f' : A ⟶ B) (g g' : B ⟶ C),
  ((S A B).hom f f' × (S B C).hom g g') ⥤ (S A C).hom (f ≫ g) (f' ≫ g'))

def selectedV794Exact (D E F : Cat.{0,0}) (_ : E = F) (u : D ⥤ E) (v : D ⥤ F) : Prop :=
  HEq u v

def selectedV794Pointwise (D E F : Cat.{0,0}) (_ : E = F) (u : D ⥤ E) (v : D ⥤ F) : Prop :=
  (∀ X, HEq (u.obj X) (v.obj X)) ∧
    ∀ {X Y : D} (f : X ⟶ Y), HEq (u.map f) (v.map f)

theorem selectedV794Test : selectedV794Exact = selectedV794Pointwise := by
  funext D E F h u v
  subst F
  apply propext
  constructor
  · intro w
    have e : u = v := eq_of_heq w
    subst v
    exact ⟨fun _ => HEq.rfl,fun _ => HEq.rfl⟩
  · intro w
    apply heq_of_eq
    apply CategoryTheory.Functor.hext
    · exact fun X => eq_of_heq (w.1 X)
    · intro X Y f
      exact w.2 f

def selectedV794Laws
    (test : ∀ D E F : Cat.{0,0}, E = F → (D ⥤ E) → (D ⥤ F) → Prop) : Prop :=
  (∀ (P Q R : V) (f : P ⟶ Q) (g : Q ⟶ R),
    (K f f g g).obj ((S P Q).unit f,(S Q R).unit g) = (S P R).unit (f ≫ g)) ∧
  (∀ (P Q : V) (f f' : P ⟶ Q),
    test ((S P Q).hom f f') ((S P Q).hom (𝟙 P ≫ f) (𝟙 P ≫ f')) ((S P Q).hom f f')
      (by rw [Category.id_comp,Category.id_comp])
      (CategoryTheory.Prod.sectR ((S P P).unit (𝟙 P)) ((S P Q).hom f f') ⋙ K (𝟙 P) (𝟙 P) f f')
      (𝟭 _)) ∧
  (∀ (P Q : V) (f f' : P ⟶ Q),
    test ((S P Q).hom f f') ((S P Q).hom (f ≫ 𝟙 Q) (f' ≫ 𝟙 Q)) ((S P Q).hom f f')
      (by rw [Category.comp_id,Category.comp_id])
      (CategoryTheory.Prod.sectL ((S P Q).hom f f') ((S Q Q).unit (𝟙 Q)) ⋙ K f f' (𝟙 Q) (𝟙 Q))
      (𝟭 _)) ∧
  (∀ (P Q R U : V) (f f' : P ⟶ Q) (g g' : Q ⟶ R) (h h' : R ⟶ U),
    test (Cat.of (((S P Q).hom f f' × (S Q R).hom g g') × (S R U).hom h h'))
      ((S P U).hom ((f ≫ g) ≫ h) ((f' ≫ g') ≫ h'))
      ((S P U).hom (f ≫ g ≫ h) (f' ≫ g' ≫ h')) (by rw [Category.assoc,Category.assoc])
      (selectedV690Pair (CategoryTheory.Prod.fst _ _ ⋙ K f f' g g') (CategoryTheory.Prod.snd _ _) ⋙
        K (f ≫ g) (f' ≫ g') h h')
      (selectedV690Pair (CategoryTheory.Prod.fst _ _ ⋙ CategoryTheory.Prod.fst _ _)
        (selectedV690Pair (CategoryTheory.Prod.fst _ _ ⋙ CategoryTheory.Prod.snd _ _)
          (CategoryTheory.Prod.snd _ _) ⋙ K g g' h h') ⋙ K f f' (g ≫ h) (g' ≫ h'))) ∧
  ∀ (P Q R : V) (f f' f'' : P ⟶ Q) (g g' g'' : Q ⟶ R),
    test (Cat.of (((S P Q).hom f f' × (S Q R).hom g g') × ((S P Q).hom f' f'' × (S Q R).hom g' g'')))
      ((S P R).hom (f ≫ g) (f'' ≫ g'')) ((S P R).hom (f ≫ g) (f'' ≫ g'')) rfl
      (selectedV690Pair (CategoryTheory.Prod.fst _ _ ⋙ K f f' g g')
        (CategoryTheory.Prod.snd _ _ ⋙ K f' f'' g' g'') ⋙ (S P R).comp (f ≫ g) (f' ≫ g') (f'' ≫ g''))
      (selectedV690Pair
        (selectedV690Pair (CategoryTheory.Prod.fst _ _ ⋙ CategoryTheory.Prod.fst _ _)
          (CategoryTheory.Prod.snd _ _ ⋙ CategoryTheory.Prod.fst _ _) ⋙ (S P Q).comp f f' f'')
        (selectedV690Pair (CategoryTheory.Prod.fst _ _ ⋙ CategoryTheory.Prod.snd _ _)
          (CategoryTheory.Prod.snd _ _ ⋙ CategoryTheory.Prod.snd _ _) ⋙ (S Q R).comp g g' g'') ⋙ K f f'' g g'')

theorem selectedV794StrictIff :
    selectedV794Laws S (@K) selectedV794Exact ↔ selectedV794Laws S (@K) selectedV794Pointwise := by
  rw [selectedV794Test]
end Strict

#print axioms selectedV794Slide
#print axioms selectedV794TComp
#print axioms selectedV794Id
#print axioms selectedV794Left
#print axioms selectedV794Right
#print axioms selectedV794C
#print axioms selectedV794Entry
#print axioms selectedV794Transport
#print axioms selectedV794Counit
#print axioms selectedV794CC
#print axioms selectedV794CCC
#print axioms selectedV794Delta
#print axioms selectedV794Inner
#print axioms selectedV794Outer
#print axioms selectedV794Coassoc
#print axioms selectedV794CoassocUnique
#print axioms selectedV794TC
#print axioms selectedV794CT
#print axioms selectedV794Rotate
#print axioms selectedV794Wrap
#print axioms selectedV794Pair
#print axioms selectedV794Horizontal
#print axioms selectedV794Law
#print axioms selectedV794Criterion
#print axioms selectedV794Obstruction
#print axioms selectedV794Exchange
#print axioms selectedV794Modification
#print axioms selectedV794TriangleAt
#print axioms selectedV794TriangleAll
#print axioms selectedV794Triangle
#print axioms selectedV794Exact
#print axioms selectedV794Pointwise
#print axioms selectedV794Test
#print axioms selectedV794Laws
#print axioms selectedV794StrictIff
end
end KUOS.Architecture.QiC60SharedEdgeV794
