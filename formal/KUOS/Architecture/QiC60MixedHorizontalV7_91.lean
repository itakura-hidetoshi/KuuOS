import KUOS.Architecture.QiC60MixedBiadjunctionV7_90

/-! Horizontal Beck square for directed C60 descent. Copyright Hidetoshi Itakura. -/
namespace KUOS.Architecture.QiC60SharedEdgeV791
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

variable {a b : Fin 9}


section
variable {P Q R : SelectedV789Vertex a b}

theorem selectedV791Compatible (X : P ⟶ Q) (Y : Q ⟶ R) :
    let Z := selectedV789Comp P Q R X Y
    Z.A.A = selectedV724Object P.base.val Q.base.val R.base.val X.A.A Y.A.A ∧
    selectedV720Zero P.base.val R.base.val Z.A.A.family Z.A.A.glue ∧
    (selectedV729Monad P.base.val R.base.val).map Z.a.f ≫
      (selectedV786Order P.base.val R.base.val).app Z.A.A ≫
      (selectedV786Comonad P.base.val R.base.val).map Z.A.a = Z.A.a ≫ Z.a.f :=
  ⟨selectedV789Horizontal P Q R X Y,selectedV789Closed P Q R X Y,
    selectedV788Compatible P.base.val R.base.val _ _ _⟩

def selectedV791Preserves {X Y : P ⟶ Q} (f : X ⟶ Y) : Prop :=
  (selectedV729Monad P.base.val Q.base.val).map f.f.f ≫ Y.A.a = X.A.a ≫ f.f.f ∧
  X.a.f ≫ (selectedV786Comonad P.base.val Q.base.val).map f.f.f = f.f.f ≫ Y.a.f

theorem selectedV791Cell {X Y : P ⟶ Q} (f : X ⟶ Y) : selectedV791Preserves f :=
  ⟨f.f.h,congrArg (fun u => u.f) f.h⟩

theorem selectedV791Exchange {X X' : P ⟶ Q} {Y Y' : Q ⟶ R} (f : X ⟶ X') (g : Y ⟶ Y') :
    selectedV791Preserves (f ▷ Y) ∧ selectedV791Preserves (X' ◁ g) ∧
    selectedV791Preserves (f ▷ Y ≫ X' ◁ g) ∧
    f ▷ Y ≫ X' ◁ g = X ◁ g ≫ f ▷ Y' :=
  ⟨selectedV791Cell _,selectedV791Cell _,selectedV791Cell _,(Bicategory.whisker_exchange f g).symm⟩

theorem selectedV791Coherence {S U : SelectedV789Vertex a b}
    (W : P ⟶ Q) (X : Q ⟶ R) (Y : R ⟶ S) (Z : S ⟶ U) :
    selectedV791Preserves (α_ W X Y).hom ∧ selectedV791Preserves (λ_ W).hom ∧
    selectedV791Preserves (ρ_ W).hom ∧
    selectedV791Preserves ((α_ (W ≫ X) Y Z).hom ≫ (α_ W X (Y ≫ Z)).hom) ∧
    (α_ W X Y).hom ▷ Z ≫ (α_ W (X ≫ Y) Z).hom ≫ W ◁ (α_ X Y Z).hom =
      (α_ (W ≫ X) Y Z).hom ≫ (α_ W X (Y ≫ Z)).hom ∧
    (α_ W (𝟙 Q) X).hom ≫ W ◁ (λ_ X).hom = (ρ_ W).hom ▷ X :=
  ⟨selectedV791Cell _,selectedV791Cell _,selectedV791Cell _,selectedV791Cell _,
    selectedV789Pentagon W X Y Z,selectedV789Triangle W X⟩
end

section
variable (A B : SelectedV688Vertex a b)

def selectedV791Out {X Y : SelectedV721Object A B}
    (h : selectedV720Zero A B Y.family Y.glue) (f : X ⟶ Y) : (selectedV729Monad A B).obj X ⟶ Y :=
  letI : IsIso ((selectedV729Monad A B).η.app Y) := (selectedV728Zero A B Y).mpr h
  (selectedV729Monad A B).map f ≫ inv ((selectedV729Monad A B).η.app Y)

theorem selectedV791OutEq {X Y : SelectedV721Object A B}
    (h : selectedV720Zero A B Y.family Y.glue) (f : X ⟶ Y) :
    (selectedV729Monad A B).η.app X ≫ selectedV791Out A B h f = f := by
  letI : IsIso ((selectedV729Monad A B).η.app Y) := (selectedV728Zero A B Y).mpr h
  unfold selectedV791Out
  erw [← Category.assoc,← (selectedV729Monad A B).unit_naturality,Category.assoc,IsIso.hom_inv_id,Category.comp_id]

def selectedV791In {X Y : SelectedV721Object A B}
    (h : selectedV720Zero A B X.family X.glue) (f : X ⟶ Y) : X ⟶ (selectedV786Comonad A B).obj Y :=
  letI : IsIso ((selectedV786Comonad A B).ε.app X) := (selectedV785Zero A B X).mpr h
  inv ((selectedV786Comonad A B).ε.app X) ≫ (selectedV786Comonad A B).map f

theorem selectedV791InEq {X Y : SelectedV721Object A B}
    (h : selectedV720Zero A B X.family X.glue) (f : X ⟶ Y) :
    selectedV791In A B h f ≫ (selectedV786Comonad A B).ε.app Y = f := by
  letI : IsIso ((selectedV786Comonad A B).ε.app X) := (selectedV785Zero A B X).mpr h
  unfold selectedV791In
  erw [Category.assoc,(selectedV786Comonad A B).counit_naturality,← Category.assoc,IsIso.inv_hom_id,Category.id_comp]

theorem selectedV791Reverse {U V : SelectedV721Object A B} (f : U ⟶ V) :
    Nonempty (V ⟶ U) ↔ IsIso f := by
  constructor
  · rintro ⟨g⟩
    exact ⟨⟨g,selectedV723End A B _,selectedV723End A B _⟩⟩
  · intro h
    exact ⟨inv f⟩

theorem selectedV791Sandwich {U V D : SelectedV721Object A B}
    (hu : selectedV720Zero A B U.family U.glue)
    (hv : selectedV720Zero A B V.family V.glue)
    (l : U ⟶ (selectedV786Comonad A B).obj D) (r : (selectedV729Monad A B).obj D ⟶ V) (p : (selectedV729Monad A B).obj U ⟶ (selectedV786Comonad A B).obj V)
    (hp : (selectedV729Monad A B).η.app U ≫ p ≫ (selectedV786Comonad A B).ε.app V = (l ≫ (selectedV786Comonad A B).ε.app D) ≫ (selectedV729Monad A B).η.app D ≫ r) :
    (selectedV729Monad A B).map l ≫ (selectedV786Order A B).app D ≫ (selectedV786Comonad A B).map r = p := by
  haveI : IsIso ((selectedV729Monad A B).η.app U) := (selectedV728Zero A B U).mpr hu
  haveI : IsIso ((selectedV786Comonad A B).ε.app V) := (selectedV785Zero A B V).mpr hv
  apply (cancel_epi ((selectedV729Monad A B).η.app U)).mp
  apply (cancel_mono ((selectedV786Comonad A B).ε.app V)).mp
  have e := selectedV787Recover A B D
  simp only [Category.assoc]
  erw [hp]
  erw [(selectedV786Comonad A B).counit_naturality,
    ← Category.assoc ((selectedV729Monad A B).η.app U) ((selectedV729Monad A B).map l),
    ← (selectedV729Monad A B).unit_naturality,Category.assoc l,
    ← Category.assoc ((selectedV786Order A B).app D) ((selectedV786Comonad A B).ε.app ((selectedV729Monad A B).obj D)),
    ← Category.assoc ((selectedV729Monad A B).η.app ((selectedV786Comonad A B).obj D)),
    e]
  simp only [Category.assoc]
end

variable (A B D : SelectedV688Vertex a b)
variable (X : SelectedV721Object A B) (Y : SelectedV721Object B D)

theorem selectedV791TZ :
    selectedV720Zero A D ((selectedV724Compose A B D).obj ((selectedV729Monad A B).obj X,(selectedV729Monad B D).obj Y)).family ((selectedV724Compose A B D).obj ((selectedV729Monad A B).obj X,(selectedV729Monad B D).obj Y)).glue :=
  (selectedV724Zero A B D ((selectedV729Monad A B).obj X) ((selectedV729Monad B D).obj Y)).mpr
    ⟨selectedV729Reflected A B X,selectedV729Reflected B D Y⟩

theorem selectedV791CZ :
    selectedV720Zero A D ((selectedV724Compose A B D).obj ((selectedV786Comonad A B).obj X,(selectedV786Comonad B D).obj Y)).family ((selectedV724Compose A B D).obj ((selectedV786Comonad A B).obj X,(selectedV786Comonad B D).obj Y)).glue :=
  (selectedV724Zero A B D ((selectedV786Comonad A B).obj X) ((selectedV786Comonad B D).obj Y)).mpr
    ⟨selectedV727Zero A B ((selectedV784Right A B).obj X),
     selectedV727Zero B D ((selectedV784Right B D).obj Y)⟩

def selectedV791T : (selectedV729Monad A D).obj ((selectedV724Compose A B D).obj (X,Y)) ⟶ (selectedV724Compose A B D).obj ((selectedV729Monad A B).obj X,(selectedV729Monad B D).obj Y) :=
  selectedV791Out A D (selectedV791TZ A B D X Y)
    ((selectedV724Compose A B D).map (CategoryTheory.Prod.mkHom ((selectedV729Monad A B).η.app X) ((selectedV729Monad B D).η.app Y)))

def selectedV791C : (selectedV724Compose A B D).obj ((selectedV786Comonad A B).obj X,(selectedV786Comonad B D).obj Y) ⟶ (selectedV786Comonad A D).obj ((selectedV724Compose A B D).obj (X,Y)) :=
  selectedV791In A D (selectedV791CZ A B D X Y)
    ((selectedV724Compose A B D).map (CategoryTheory.Prod.mkHom ((selectedV786Comonad A B).ε.app X) ((selectedV786Comonad B D).ε.app Y)))

theorem selectedV791Horizontal :
    (selectedV729Monad A D).map (selectedV791C A B D X Y) ≫ (selectedV786Order A D).app ((selectedV724Compose A B D).obj (X,Y)) ≫
      (selectedV786Comonad A D).map (selectedV791T A B D X Y) =
    selectedV791T A B D ((selectedV786Comonad A B).obj X) ((selectedV786Comonad B D).obj Y) ≫
      (selectedV724Compose A B D).map (CategoryTheory.Prod.mkHom ((selectedV786Order A B).app X) ((selectedV786Order B D).app Y)) ≫
      selectedV791C A B D ((selectedV729Monad A B).obj X) ((selectedV729Monad B D).obj Y) := by
  apply selectedV791Sandwich A D (selectedV791CZ A B D X Y) (selectedV791TZ A B D X Y)
  unfold selectedV791T selectedV791C
  rw [Category.assoc,Category.assoc,← Category.assoc ((selectedV729Monad A D).η.app _)]
  erw [selectedV791InEq,selectedV791OutEq,selectedV791InEq,selectedV791OutEq]
  erw [← (selectedV724Compose A B D).map_comp,← (selectedV724Compose A B D).map_comp,← (selectedV724Compose A B D).map_comp]
  apply congrArg (selectedV724Compose A B D).map
  exact CategoryTheory.Prod.hom_ext (selectedV787Recover A B X) (selectedV787Recover B D Y)

theorem selectedV791Boundary :
    IsIso ((selectedV786Order A D).app ((selectedV724Compose A B D).obj (X,Y))) ↔
      selectedV720Zero A B X.family X.glue ∧ selectedV720Zero B D Y.family Y.glue :=
  (selectedV787Invertible A D _ (selectedV787Mixed A D) _).trans
    (selectedV724Zero A B D X Y)

theorem selectedV791Weight :
    ∃ U : SelectedV688Vertex 0 0,
      selectedV787Law (selectedV729Monad U U) (selectedV786Comonad U U) (selectedV786Order U U) ∧
      ∃ (Y : SelectedV721Object U U) (p : SelectedV623Flag),
        (∀ e : Edge, selectedV718Weight U U (Site.face (selectedV623Face p))
          (((selectedV786Order U U).app Y).val (Site.face (selectedV623Face p))) ⟨p,le_rfl⟩ e = 1) ∧
        IsEmpty (((selectedV729Monad U U).toFunctor ⋙ (selectedV786Comonad U U).toFunctor).obj Y ⟶
          ((selectedV786Comonad U U).toFunctor ⋙ (selectedV729Monad U U).toFunctor).obj Y) := by
  exact selectedV787Closed

#print axioms selectedV791Compatible
#print axioms selectedV791Preserves
#print axioms selectedV791Cell
#print axioms selectedV791Exchange
#print axioms selectedV791Coherence
#print axioms selectedV791Out
#print axioms selectedV791OutEq
#print axioms selectedV791In
#print axioms selectedV791InEq
#print axioms selectedV791Reverse
#print axioms selectedV791Sandwich
#print axioms selectedV791TZ
#print axioms selectedV791CZ
#print axioms selectedV791T
#print axioms selectedV791C
#print axioms selectedV791Horizontal
#print axioms selectedV791Boundary
#print axioms selectedV791Weight
end
end KUOS.Architecture.QiC60SharedEdgeV791
