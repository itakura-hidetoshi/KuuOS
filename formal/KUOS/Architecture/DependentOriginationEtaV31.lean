import KUOS.Architecture.DependentOriginationEtaV30
import Mathlib.CategoryTheory.Pi.Basic

/-! Reflection into stacks on a groupoid site by proof-indexed families.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV31
open CategoryTheory Opposite
open scoped CategoryTheory.Bicategory CategoryTheory.Pseudofunctor.StrongTrans
open KUOS.Architecture.DependentOriginationEtaV30
open KUOS.Architecture.DependentOriginationEtaV11
open KUOS.Architecture.DependentOriginationEtaV3

set_option autoImplicit false
set_option warningAsError true
set_option backward.isDefEq.respectTransparency false
set_option maxRecDepth 32768
set_option maxHeartbeats 64000000
noncomputable section
universe u v a b

section Families
variable {I J : Type} {A B : Cat.{a,b}} (r : J → I)

def familyMap (f : A ⟶ B) : Cat.of (I → A) ⟶ Cat.of (J → B) :=
  (Functor.pi' (C := fun _ : J => B) (fun j : J =>
    ((Bicategory.precomp B
      (CategoryTheory.Pi.eval (fun _ : I => A) (r j)).toCatHom).obj f).toFunctor)).toCatHom

def familyCell {f g : A ⟶ B} (e : f ⟶ g) : familyMap r f ⟶ familyMap r g :=
  NatTrans.toCatHom₂
    { app := fun x j => e.toNatTrans.app (x (r j))
      naturality := by intro x y m; funext j; exact e.toNatTrans.naturality (m (r j)) }

def familyIso {f g : A ⟶ B} (e : f ≅ g) : familyMap r f ≅ familyMap r g where
  hom := familyCell r e.hom
  inv := familyCell r e.inv
  hom_inv_id := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext x j
    exact congrArg (fun t => t.toNatTrans.app (x (r j))) e.hom_inv_id
  inv_hom_id := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext x j
    exact congrArg (fun t => t.toNatTrans.app (x (r j))) e.inv_hom_id
end Families

variable {K : Type u} [Category.{v} K] (J : GrothendieckTopology K)
local notation "Site" => LocallyDiscrete Kᵒᵖ

abbrev Live (X : Site) := PLift (¬ (⊥ : Sieve X.as.unop) ∈ J X.as.unop)

def back {X Y : Site} (f : X ⟶ Y) (i : Live J Y) : Live J X :=
  ⟨fun h => i.down (by simpa only [Sieve.pullback_bot] using J.pullback_stable f.as.unop h)⟩

variable (F G : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{a,b})

def reflectSystem : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{a,b} where
  obj X := Cat.of (Live J X → F.obj X)
  map f := familyMap (back J f) (F.map f)
  map₂ {X Y f g} m := familyCell (back J f) (F.map₂ m)
  map₂_id f := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext x i
    exact congrArg (fun t => t.toNatTrans.app (x (back J f i))) (F.map₂_id f)
  map₂_comp {X Y f g h} m n := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext x i
    exact congrArg (fun t => t.toNatTrans.app (x (back J f i))) (F.map₂_comp m n)
  mapId X := familyIso (back J (𝟙 X)) (F.mapId X)
  mapComp f g := familyIso (back J (f ≫ g)) (F.mapComp f g)
  map₂_whisker_left {X Y Z} f {g h} m := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext x i
    exact congrArg (fun t => t.toNatTrans.app (x (back J (f ≫ g) i))) (F.map₂_whisker_left f m)
  map₂_whisker_right {X Y Z f g} m h := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext x i
    exact congrArg (fun t => t.toNatTrans.app (x (back J (f ≫ h) i))) (F.map₂_whisker_right m h)
  map₂_associator f g h := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext x i
    exact congrArg (fun t => t.toNatTrans.app (x (back J (f ≫ g ≫ h) i))) (F.map₂_associator f g h)
  map₂_left_unitor f := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext x i
    exact congrArg (fun t => t.toNatTrans.app (x (back J f i))) (F.map₂_left_unitor f)
  map₂_right_unitor f := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext x i
    exact congrArg (fun t => t.toNatTrans.app (x (back J f i))) (F.map₂_right_unitor f)

def diagonal : F ⟶ reflectSystem J F where
  app X := CategoryTheory.Functor.toCatHom
    { obj := fun x _ => x
      map := fun m _ => m
      map_id := by intros; rfl
      map_comp := by intros; rfl }
  naturality _ := Iso.refl _
  naturality_naturality m := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext x i
    let t := (F.map₂ m).toNatTrans.app x
    change t ≫ 𝟙 _ = 𝟙 _ ≫ t
    rw [Category.comp_id, Category.id_comp]
  naturality_id X := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext x i
    let t := (F.mapId X).hom.toNatTrans.app x
    change 𝟙 _ ≫ t = t ≫ 𝟙 _ ≫ 𝟙 _
    simp only [Category.id_comp, Category.comp_id]
  naturality_comp f g := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext x i
    let t := (F.mapComp f g).hom.toNatTrans.app x
    change 𝟙 _ ≫ t = t ≫ 𝟙 _ ≫ 𝟙 _ ≫ 𝟙 _ ≫
      (F.map g).toFunctor.map (𝟙 ((F.map f).toFunctor.obj x)) ≫ 𝟙 _
    rw [(F.map g).toFunctor.map_id ((F.map f).toFunctor.obj x)]
    simp only [Category.id_comp, Category.comp_id]
    exact (Category.comp_id t).symm

theorem liveEquivalence (X : Site) (i : Live J X) :
    ((diagonal J F).app X).toFunctor.IsEquivalence := by
  let e := CategoryTheory.Equivalence.mk ((diagonal J F).app X).toFunctor
    (CategoryTheory.Pi.eval (fun _ : Live J X => F.obj X) (⟨i.down⟩ : Live J X))
    (Iso.refl _) (Iso.refl _)
  exact e.isEquivalence_functor

theorem emptyFibre (X : Site) (h : (⊥ : Sieve X.as.unop) ∈ J X.as.unop) :
    Nonempty ((reflectSystem J F).obj X ≌ Discrete Unit) := by
  let D := (reflectSystem J F).obj X
  let z : D := fun i => (i.down h).elim
  let L := (Functor.const D).obj (Discrete.mk ())
  let R := (Functor.const (Discrete Unit)).obj z
  have uniq {x y : D} (m n : x ⟶ y) : m = n := by
    funext i
    exact (i.down h).elim
  let arr := fun x y : D => (show x ⟶ y from fun i => (i.down h).elim)
  refine ⟨CategoryTheory.Equivalence.mk L R ?_ ?_⟩
  · exact NatIso.ofComponents (fun x =>
      { hom := arr x z
        inv := arr z x
        hom_inv_id := uniq _ _
        inv_hom_id := uniq _ _ }) (by intros; apply uniq)
  · exact NatIso.ofComponents (fun _ => Discrete.eqToIso (Subsingleton.elim _ _))
      (by intros; apply Subsingleton.elim)

theorem stackResult (hi : ∀ {X Y : K} (g : X ⟶ Y), IsIso g) :
    (reflectSystem J F).IsStack J :=
  (groupoidStackTest _ J hi).mpr (fun X h => emptyFibre J F (.mk (op X)) h)

theorem diagonalEquivalence (h : G.IsStack J) (X : Site) :
    ((diagonal J G).app X).toFunctor.IsEquivalence := by
  by_cases hc : (⊥ : Sieve X.as.unop) ∈ J X.as.unop
  · obtain ⟨d⟩ := forcedTerminal G X.as.unop J h hc
    obtain ⟨e⟩ := emptyFibre J G X hc
    let U := ((diagonal J G).app X).toFunctor
    let t : d.functor ≅ U ⋙ e.functor :=
      NatIso.ofComponents (fun _ => Discrete.eqToIso (Subsingleton.elim _ _))
        (by intros; apply Subsingleton.elim)
    letI : (U ⋙ e.functor).IsEquivalence := Functor.isEquivalence_of_iso t
    exact cancelDescentPostcomp U e.functor
  · exact liveEquivalence J G X ⟨hc⟩

def onStrong (T : F ⟶ G) : reflectSystem J F ⟶ reflectSystem J G where
  app X := familyMap (fun i : Live J X => (⟨i.down⟩ : Live J X)) (T.app X)
  naturality f := familyIso (back J f) (T.naturality f)
  naturality_naturality {X Y f g} m := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext x i
    exact congrArg (fun t => t.toNatTrans.app (x (back J f i))) (T.naturality_naturality m)
  naturality_id X := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext x i
    exact congrArg (fun t => t.toNatTrans.app (x i)) (T.naturality_id X)
  naturality_comp f g := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext x i
    exact congrArg (fun t => t.toNatTrans.app (x (back J (f ≫ g) i))) (T.naturality_comp f g)

def onHom : (F ⟶ G) ⥤ (reflectSystem J F ⟶ reflectSystem J G) where
  obj := onStrong J F G
  map m := { as := {
    app := fun X => familyCell (fun i : Live J X => (⟨i.down⟩ : Live J X)) (m.as.app X)
    naturality := by
      intro X Y f
      apply Cat.Hom₂.ext
      apply NatTrans.ext
      funext x i
      exact congrArg (fun t => t.toNatTrans.app (x (back J f i))) (m.as.naturality f) } }
  map_id _ := by
    apply Pseudofunctor.StrongTrans.homCategory.ext
    intro X
    rfl
  map_comp _ _ := by
    apply Pseudofunctor.StrongTrans.homCategory.ext
    intro X
    rfl

def diagonalSquare (T : F ⟶ G) :
    diagonal J F ≫ onStrong J F G T ≅ T ≫ diagonal J G := by
  refine Pseudofunctor.StrongTrans.isoMk (fun _ => Iso.refl _) ?_
  intro X Y f
  apply Cat.Hom₂.ext
  apply NatTrans.ext
  funext x i
  let t := (T.naturality f).hom.toNatTrans.app x
  change 𝟙 _ ≫ (𝟙 _ ≫ t ≫ 𝟙 _ ≫ 𝟙 _ ≫ 𝟙 _) =
    (𝟙 _ ≫ (T.app Y).toFunctor.map (𝟙 ((F.map f).toFunctor.obj x)) ≫
      𝟙 _ ≫ t ≫ 𝟙 _) ≫ (G.map f).toFunctor.map (𝟙 ((T.app X).toFunctor.obj x))
  rw [(T.app Y).toFunctor.map_id ((F.map f).toFunctor.obj x),
    (G.map f).toFunctor.map_id ((T.app X).toFunctor.obj x)]
  simp only [Category.id_comp, Category.comp_id]
  exact (Category.comp_id t).symm

def reflectedSquare (T : reflectSystem J F ⟶ G) :
    onStrong J F G (diagonal J F ≫ T) ≅ T ≫ diagonal J G := by
  refine Pseudofunctor.StrongTrans.isoMk (fun _ => Iso.refl _) ?_
  intro X Y f
  apply Cat.Hom₂.ext
  apply NatTrans.ext
  funext x i
  let t := (T.naturality f).hom.toNatTrans.app x
  change 𝟙 _ ≫ (𝟙 _ ≫ t ≫ 𝟙 _ ≫ 𝟙 _ ≫ 𝟙 _) =
    (𝟙 _ ≫ (T.app Y).toFunctor.map (𝟙 (((reflectSystem J F).map f).toFunctor.obj x)) ≫
      𝟙 _ ≫ t ≫ 𝟙 _) ≫ (G.map f).toFunctor.map (𝟙 ((T.app X).toFunctor.obj x))
  rw [(T.app Y).toFunctor.map_id (((reflectSystem J F).map f).toFunctor.obj x),
    (G.map f).toFunctor.map_id ((T.app X).toFunctor.obj x)]
  simp only [Category.id_comp, Category.comp_id]
  exact (Category.comp_id t).symm

def diagonalComparison :
    onHom J F G ⋙ Bicategory.precomp (reflectSystem J G) (diagonal J F) ≅
      Bicategory.postcomp F (diagonal J G) := by
  refine NatIso.ofComponents (diagonalSquare J F G) ?_
  intro T U m
  apply Pseudofunctor.StrongTrans.homCategory.ext
  intro X
  apply Cat.Hom₂.ext
  apply NatTrans.ext
  funext x i
  let t := (m.as.app X).toNatTrans.app x
  change t ≫ 𝟙 _ = 𝟙 _ ≫ t
  rw [Category.id_comp, Category.comp_id]

def reflectedComparison :
    Bicategory.precomp G (diagonal J F) ⋙ onHom J F G ≅
      Bicategory.postcomp (reflectSystem J F) (diagonal J G) := by
  refine NatIso.ofComponents (reflectedSquare J F G) ?_
  intro T U m
  apply Pseudofunctor.StrongTrans.homCategory.ext
  intro X
  apply Cat.Hom₂.ext
  apply NatTrans.ext
  funext x i
  let t := (m.as.app X).toNatTrans.app x
  change t ≫ 𝟙 _ = 𝟙 _ ≫ t
  rw [Category.id_comp, Category.comp_id]

theorem postDiagonal (h : G.IsStack J) :
    (Bicategory.postcomp F (diagonal J G)).IsEquivalence := by
  let e := promote (diagonal J G) (diagonalEquivalence J G h)
  let E := CategoryTheory.Equivalence.mk (Bicategory.postcomp F e.inv)
    (Bicategory.postcomp F e.hom)
    ((Bicategory.rightUnitorNatIso F _).symm ≪≫
      (Bicategory.postcomposing F _ _).mapIso e.counit.symm ≪≫
      (Bicategory.associatorNatIsoLeft F e.inv e.hom).symm)
    (Bicategory.associatorNatIsoLeft F e.hom e.inv ≪≫
      (Bicategory.postcomposing F _ _).mapIso e.unit.symm ≪≫
      Bicategory.rightUnitorNatIso F _)
  exact E.isEquivalence_inverse

section Cancellation
open CategoryTheory.Functor
theorem cancelPair {A B C D : Type*} [Category* A] [Category* B] [Category* C] [Category* D]
    (P : A ⥤ B) (L : B ⥤ C) (Q : C ⥤ D)
    [(P ⋙ L).IsEquivalence] [(L ⋙ Q).IsEquivalence] : P.IsEquivalence := by
  let V := Q ⋙ (L ⋙ Q).asEquivalence.inverse
  let W := (P ⋙ L).asEquivalence.inverse ⋙ P
  let i : 𝟭 B ≅ L ⋙ V := (L ⋙ Q).asEquivalence.unitIso ≪≫
    Functor.associator L Q _
  let j : W ⋙ L ≅ 𝟭 C := Functor.associator _ P L ≪≫
    (P ⋙ L).asEquivalence.counitIso
  let k : V ≅ W := V.leftUnitor.symm ≪≫ isoWhiskerRight j.symm V ≪≫
    Functor.associator W L V ≪≫ isoWhiskerLeft W i.symm ≪≫ W.rightUnitor
  let E := CategoryTheory.Equivalence.mk L V i (isoWhiskerRight k L ≪≫ j)
  letI : L.IsEquivalence := E.isEquivalence_functor
  exact Functor.isEquivalence_of_comp_right P L
end Cancellation

/-- The forward functor is actual precomposition, on every modification. -/
theorem universal (h : G.IsStack J) :
    (Bicategory.precomp G (diagonal J F)).IsEquivalence := by
  letI := postDiagonal J F G h
  letI := postDiagonal J (reflectSystem J F) G h
  letI : (Bicategory.precomp G (diagonal J F) ⋙ onHom J F G).IsEquivalence :=
    Functor.isEquivalence_of_iso (reflectedComparison J F G).symm
  letI : (onHom J F G ⋙ Bicategory.precomp (reflectSystem J G) (diagonal J F)).IsEquivalence :=
    Functor.isEquivalence_of_iso (diagonalComparison J F G).symm
  exact cancelPair (Bicategory.precomp G (diagonal J F)) (onHom J F G)
    (Bicategory.precomp (reflectSystem J G) (diagonal J F))

def stackHomEquivalence (h : G.IsStack J) :
    (reflectSystem J F ⟶ G) ≌ (F ⟶ G) := by
  letI := universal J F G h
  exact (Bicategory.precomp G (diagonal J F)).asEquivalence

theorem stackification (hi : ∀ {X Y : K} (g : X ⟶ Y), IsIso g) :
    (reflectSystem J F).IsStack J ∧
      ∀ T : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{a,b}, T.IsStack J → (Bicategory.precomp T (diagonal J F)).IsEquivalence :=
  ⟨stackResult J F hi, fun T h => universal J F T h⟩

end
#print axioms familyMap
#print axioms familyCell
#print axioms familyIso
#print axioms Live
#print axioms back
#print axioms reflectSystem
#print axioms diagonal
#print axioms liveEquivalence
#print axioms emptyFibre
#print axioms stackResult
#print axioms diagonalEquivalence
#print axioms onStrong
#print axioms onHom
#print axioms diagonalSquare
#print axioms reflectedSquare
#print axioms diagonalComparison
#print axioms reflectedComparison
#print axioms postDiagonal
#print axioms cancelPair
#print axioms universal
#print axioms stackHomEquivalence
#print axioms stackification
end KUOS.Architecture.DependentOriginationEtaV31
