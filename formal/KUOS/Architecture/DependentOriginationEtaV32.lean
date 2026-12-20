import KUOS.Architecture.DependentOriginationEtaV31
import KUOS.Architecture.DependentOriginationEtaV22
import Mathlib.CategoryTheory.Pi.Basic

/-! Pseudofunctorial reflection and universal arrows into the full bicategory of stacks.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV32
open CategoryTheory CategoryTheory.Bicategory Opposite
open scoped CategoryTheory.Bicategory CategoryTheory.Pseudofunctor.StrongTrans
open KUOS.Architecture.DependentOriginationEtaV31
open KUOS.Architecture.DependentOriginationEtaV22
open KUOS.Architecture.DependentOriginationEtaV11
open KUOS.Architecture.DependentOriginationEtaV3

set_option autoImplicit false
set_option warningAsError true
set_option backward.isDefEq.respectTransparency false
set_option maxRecDepth 32768
set_option maxHeartbeats 64000000
noncomputable section
universe u v a b

variable {K : Type u} [Category.{v} K] (J : GrothendieckTopology K)
variable (F G H : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{a,b})

def fixed (h : G.IsStack J) : Bicategory.Equivalence G (reflectSystem J G) :=
  promote (diagonal J G) (diagonalEquivalence J G h)

def iterate (hi : ∀ {X Y : K} (g : X ⟶ Y), IsIso g) :
    Bicategory.Equivalence (reflectSystem J F) (reflectSystem J (reflectSystem J F)) :=
  fixed J _ (stackResult J F hi)

def comparisonId : onStrong J F F (𝟙 F) ≅ 𝟙 (reflectSystem J F) := by
  refine Pseudofunctor.StrongTrans.isoMk (fun _ => Iso.refl _) ?_
  intro X Y f
  apply Cat.Hom₂.ext
  apply NatTrans.ext
  funext x i
  let e : Pseudofunctor.StrongTrans F F := 𝟙 F
  let t := (e.naturality f).hom.toNatTrans.app (x (back J f i))
  change 𝟙 _ ≫ t = t ≫ (F.map f).toFunctor.map (𝟙 (x (back J f i)))
  rw [(F.map f).toFunctor.map_id (x (back J f i)), Category.id_comp]
  exact (Category.comp_id t).symm

def comparisonComp (p : F ⟶ G) (q : G ⟶ H) :
    onStrong J F H (p ≫ q) ≅ onStrong J F G p ≫ onStrong J G H q := by
  refine Pseudofunctor.StrongTrans.isoMk (fun _ => Iso.refl _) ?_
  intro X Y f
  apply Cat.Hom₂.ext
  apply NatTrans.ext
  funext x i
  let y := x (back J f i)
  let t := ((p ≫ q).naturality f).hom.toNatTrans.app y
  change 𝟙 _ ≫ t = t ≫ (H.map f).toFunctor.map (𝟙 ((q.app X).toFunctor.obj ((p.app X).toFunctor.obj y)))
  rw [(H.map f).toFunctor.map_id ((q.app X).toFunctor.obj ((p.app X).toFunctor.obj y)),
    Category.id_comp]
  exact (Category.comp_id t).symm

def reflection : Pseudofunctor (Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{a,b}) (Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{a,b}) where
  obj := reflectSystem J
  map {A B} := onStrong J A B
  map₂ {A B} := (onHom J A B).map
  map₂_id {A B} := (onHom J A B).map_id
  map₂_comp {A B} := (onHom J A B).map_comp
  mapId := comparisonId J
  mapComp {A B C} := comparisonComp J A B C
  map₂_whisker_left {A B C} p {q r} m := by
    apply Pseudofunctor.StrongTrans.homCategory.ext
    intro X
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext x i
    let t := (m.as.app X).toNatTrans.app ((p.app X).toFunctor.obj (x i))
    change t = 𝟙 _ ≫ t ≫ 𝟙 _
    rw [Category.id_comp, Category.comp_id]
  map₂_whisker_right {A B C p q} m r := by
    apply Pseudofunctor.StrongTrans.homCategory.ext
    intro X
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext x i
    let t := (r.app X).toFunctor.map ((m.as.app X).toNatTrans.app (x i))
    change t = 𝟙 _ ≫ t ≫ 𝟙 _
    rw [Category.id_comp, Category.comp_id]
  map₂_associator p q r := by
    apply Pseudofunctor.StrongTrans.homCategory.ext
    intro X
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext x i
    let y := (q.app X).toFunctor.obj ((p.app X).toFunctor.obj (x i))
    change 𝟙 _ = 𝟙 _ ≫ (r.app X).toFunctor.map (𝟙 y) ≫ 𝟙 _ ≫ 𝟙 _ ≫ 𝟙 _
    rw [(r.app X).toFunctor.map_id y]
    simp only [Category.id_comp]
  map₂_left_unitor p := by
    apply Pseudofunctor.StrongTrans.homCategory.ext
    intro X
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext x i
    change 𝟙 _ = 𝟙 _ ≫ (p.app X).toFunctor.map (𝟙 (x i)) ≫ 𝟙 _
    rw [(p.app X).toFunctor.map_id (x i)]
    simp only [Category.id_comp]
  map₂_right_unitor p := by
    apply Pseudofunctor.StrongTrans.homCategory.ext
    intro X
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext x i
    change 𝟙 ((p.app X).toFunctor.obj (x i)) = 𝟙 _ ≫ 𝟙 _ ≫ 𝟙 _
    simp only [Category.id_comp]

def globalUnit : Pseudofunctor.StrongTrans (Pseudofunctor.id (Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{a,b})) (reflection.{u,v,a,b} J) where
  app := diagonal J
  naturality {A B} p := (diagonalSquare J A B p).symm
  naturality_naturality {A B p q} m := by
    apply Pseudofunctor.StrongTrans.homCategory.ext
    intro X
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext x i
    let t := (m.as.app X).toNatTrans.app x
    change t ≫ 𝟙 _ = 𝟙 _ ≫ t
    rw [Category.comp_id, Category.id_comp]
  naturality_id A := by
    apply Pseudofunctor.StrongTrans.homCategory.ext
    intro X
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext x i
    change 𝟙 x ≫ 𝟙 _ = 𝟙 _ ≫ 𝟙 _ ≫ 𝟙 _
    simp only [Category.id_comp]
  naturality_comp p q := by
    apply Pseudofunctor.StrongTrans.homCategory.ext
    intro X
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext x i
    let y := (p.app X).toFunctor.obj x
    change 𝟙 _ ≫ 𝟙 _ = 𝟙 _ ≫ 𝟙 _ ≫ 𝟙 _ ≫ 𝟙 _ ≫ (q.app X).toFunctor.map (𝟙 y) ≫ 𝟙 _
    rw [(q.app X).toFunctor.map_id y]
    simp only [Category.id_comp]

variable (hi : ∀ {X Y : K} (g : X ⟶ Y), IsIso g)

def reflector : Pseudofunctor (Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{a,b}) (InducedBicategory _ (fun x : Subtype (fun A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{a,b} => A.IsStack J) => x.val)) where
  obj A := ⟨reflectSystem J A, stackResult J A hi⟩
  map p := InducedBicategory.mkHom ((reflection J).map p)
  map₂ m := ⟨(reflection J).map₂ m⟩
  mapId A := {
    hom := ⟨((reflection J).mapId A).hom⟩
    inv := ⟨((reflection J).mapId A).inv⟩
    hom_inv_id := by apply InducedBicategory.hom₂_ext; exact ((reflection J).mapId A).hom_inv_id
    inv_hom_id := by apply InducedBicategory.hom₂_ext; exact ((reflection J).mapId A).inv_hom_id }
  mapComp p q := {
    hom := ⟨((reflection J).mapComp p q).hom⟩
    inv := ⟨((reflection J).mapComp p q).inv⟩
    hom_inv_id := by apply InducedBicategory.hom₂_ext; exact ((reflection J).mapComp p q).hom_inv_id
    inv_hom_id := by apply InducedBicategory.hom₂_ext; exact ((reflection J).mapComp p q).inv_hom_id }
  map₂_id p := by apply InducedBicategory.hom₂_ext; exact (reflection J).map₂_id p
  map₂_comp m n := by apply InducedBicategory.hom₂_ext; exact (reflection J).map₂_comp m n
  map₂_whisker_left {A B C} p {q r} m := by apply InducedBicategory.hom₂_ext; exact (reflection J).map₂_whisker_left p m
  map₂_whisker_right m p := by apply InducedBicategory.hom₂_ext; exact (reflection J).map₂_whisker_right m p
  map₂_associator p q r := by apply InducedBicategory.hom₂_ext; exact (reflection J).map₂_associator p q r
  map₂_left_unitor p := by apply InducedBicategory.hom₂_ext; exact (reflection J).map₂_left_unitor p
  map₂_right_unitor p := by apply InducedBicategory.hom₂_ext; exact (reflection J).map₂_right_unitor p

def inclusion : Pseudofunctor (InducedBicategory _ (fun x : Subtype (fun A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{a,b} => A.IsStack J) => x.val)) (Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{a,b}) :=
  (InducedBicategory.forget (F := fun x : Subtype (fun A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{a,b} => A.IsStack J) => x.val)).toPseudofunctor

def unitInto : Pseudofunctor.StrongTrans (Pseudofunctor.id (Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{a,b}))
    ((reflector J hi).comp (inclusion J)) where
  app := diagonal J
  naturality {A B} p := (diagonalSquare J A B p).symm
  naturality_naturality m := (globalUnit J).naturality_naturality m
  naturality_id A := by
    apply Pseudofunctor.StrongTrans.homCategory.ext
    intro X
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext x i
    change 𝟙 x ≫ (𝟙 _ ≫ 𝟙 _) = 𝟙 _ ≫ 𝟙 _ ≫ 𝟙 _
    simp only [Category.id_comp]
  naturality_comp p q := by
    apply Pseudofunctor.StrongTrans.homCategory.ext
    intro X
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext x i
    let y := (p.app X).toFunctor.obj x
    change 𝟙 _ ≫ (𝟙 _ ≫ 𝟙 _) = 𝟙 _ ≫ 𝟙 _ ≫ 𝟙 _ ≫ 𝟙 _ ≫ (q.app X).toFunctor.map (𝟙 y) ≫ 𝟙 _
    rw [(q.app X).toFunctor.map_id y]
    simp only [Category.id_comp]

def homAdjunction (T : InducedBicategory _ (fun x : Subtype (fun A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{a,b} => A.IsStack J) => x.val)) :
    ((reflector J hi).obj F ⟶ T) ≌ (F ⟶ (inclusion J).obj T) :=
  (forgetHom (fun A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{a,b} => A.IsStack J) ((reflector J hi).obj F) T).trans (stackHomEquivalence J F T.val T.property)

theorem universalArrow (T : InducedBicategory _ (fun x : Subtype (fun A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{a,b} => A.IsStack J) => x.val)) :
    ((forgetHom (fun A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{a,b} => A.IsStack J) ((reflector J hi).obj F) T).functor ⋙
      Bicategory.precomp T.val ((unitInto J hi).app F)).IsEquivalence :=
  (homAdjunction J F hi T).isEquivalence_functor

theorem idempotent (A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{a,b}) (h : ∀ {X Y : K} (g : X ⟶ Y), IsIso g) :
    Nonempty (Bicategory.Equivalence ((reflection J).obj A)
      ((reflection J).obj ((reflection J).obj A))) :=
  ⟨iterate J A h⟩

end
#print axioms fixed
#print axioms iterate
#print axioms comparisonId
#print axioms comparisonComp
#print axioms reflection
#print axioms globalUnit
#print axioms reflector
#print axioms inclusion
#print axioms unitInto
#print axioms homAdjunction
#print axioms universalArrow
#print axioms idempotent
end KUOS.Architecture.DependentOriginationEtaV32
