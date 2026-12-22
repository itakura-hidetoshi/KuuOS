import KUOS.Architecture.DependentOriginationEtaV49

/-! Transport of weighted bicolimits and cocontinuity of stackification.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV50
open CategoryTheory CategoryTheory.Bicategory Opposite
open scoped CategoryTheory.Bicategory CategoryTheory.Pseudofunctor.StrongTrans
open KUOS.Architecture.DependentOriginationEtaV5
open KUOS.Architecture.DependentOriginationEtaV14
open KUOS.Architecture.DependentOriginationEtaV16
open KUOS.Architecture.DependentOriginationEtaV17
open KUOS.Architecture.DependentOriginationEtaV18
open KUOS.Architecture.DependentOriginationEtaV22
open KUOS.Architecture.DependentOriginationEtaV31
open KUOS.Architecture.DependentOriginationEtaV32
open KUOS.Architecture.DependentOriginationEtaV41
open KUOS.Architecture.DependentOriginationEtaV42
open KUOS.Architecture.DependentOriginationEtaV44

open KUOS.Architecture.DependentOriginationEtaV6
open KUOS.Architecture.DependentOriginationEtaV43
open KUOS.Architecture.DependentOriginationEtaV46
open KUOS.Architecture.DependentOriginationEtaV47
open KUOS.Architecture.DependentOriginationEtaV11
open KUOS.Architecture.DependentOriginationEtaV48
open KUOS.Architecture.DependentOriginationEtaV49
open KUOS.DependentOriginationStrongTransModificationPrecompositionV5_61
set_option autoImplicit false
set_option warningAsError true
set_option backward.isDefEq.respectTransparency false
set_option maxRecDepth 32768
set_option maxHeartbeats 64000000
noncomputable section
universe u w v z
variable {I K : Type u} [Category.{u} I] [Category.{u} K]
  {E : Type w} [Bicategory.{u,u} E]

variable {L : Type v} [Bicategory.{u,u} L] {M : Type z} [Bicategory.{u,u} M]
variable (F : Pseudofunctor (LocallyDiscrete Iᵒᵖ) L) (P : Pseudofunctor (LocallyDiscrete I) Cat.{u,u})
  (V : Pseudofunctor L E)
  (X : L) (c : P ⟶ targetLegs F X)

variable (W : Pseudofunctor L E) (t : Pseudofunctor.StrongTrans V W) (Z : E)

theorem reverseUnit (A : L) :
    (t.naturality (𝟙 A)).inv ≫ (V.mapId A).hom ▷ t.app A =
      t.app A ◁ (W.mapId A).hom ≫ (ρ_ (t.app A)).hom ≫ (λ_ (t.app A)).inv := by
  apply (cancel_epi (t.naturality (𝟙 A)).hom).mp
  rw [Iso.hom_inv_id_assoc, ← Category.assoc, t.naturality_id]
  simp only [Category.assoc, Iso.inv_hom_id_assoc, Iso.hom_inv_id, Category.comp_id]

theorem reversePair {A B C : L} (p : A ⟶ B) (q : B ⟶ C) :
    (t.naturality (p ≫ q)).inv ≫ (V.mapComp p q).hom ▷ t.app C =
      t.app A ◁ (W.mapComp p q).hom ≫ (α_ (t.app A) (W.map p) (W.map q)).inv ≫
      (t.naturality p).inv ▷ W.map q ≫ (α_ (V.map p) (t.app B) (W.map q)).hom ≫
      V.map p ◁ (t.naturality q).inv ≫ (α_ (V.map p) (V.map q) (t.app C)).inv := by
  apply (cancel_epi (t.naturality (p ≫ q)).hom).mp
  rw [Iso.hom_inv_id_assoc, ← Category.assoc, t.naturality_comp]
  simp only [Category.assoc, Iso.hom_inv_id_assoc, Iso.inv_hom_id_assoc,
    hom_inv_whiskerRight_assoc, Bicategory.whiskerLeft_hom_inv_assoc,
    Iso.hom_inv_id, Category.comp_id]

def bend {A B : L} (p : A ⟶ B) :
    Bicategory.precomp Z (W.map p) ⋙ Bicategory.precomp Z (t.app A) ≅
      Bicategory.precomp Z (t.app B) ⋙ Bicategory.precomp Z (V.map p) :=
  (Bicategory.associatorNatIsoRight (t.app A) (W.map p) Z).symm ≪≫
    (Bicategory.precomposing _ _ Z).mapIso (t.naturality p).symm ≪≫
    Bicategory.associatorNatIsoRight (V.map p) (t.app B) Z

def restrictLegs : targetLegs (F.comp W) Z ⟶ targetLegs (F.comp V) Z where
  app a := (Bicategory.precomp Z (t.app (F.obj ⟨op a.as⟩))).toCatHom
  naturality f := Cat.Hom.isoMk (bend V W t Z (F.map (homOp f)))
  naturality_naturality {a b f g} k := by
    obtain rfl := LocallyDiscrete.eq_of_hom k
    rw [show k = 𝟙 f from Subsingleton.elim _ _, (targetLegs (F.comp W) Z).map₂_id,
      (targetLegs (F.comp V) Z).map₂_id]
    simp
  naturality_id a := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext S
    change (W.obj (F.obj ⟨op a.as⟩) ⟶ Z) at S
    let i := LocallyDiscrete.mk (op a.as)
    let U := F.comp V
    let T := F.comp W
    let b := StrongTransPrecomposition.strongTrans F t
    let r := b.app i
    change ((α_ r (T.map (𝟙 i)) S).inv ≫ (b.naturality (𝟙 i)).inv ▷ S ≫
        (α_ (U.map (𝟙 i)) r S).hom) ≫ ((U.mapId i).hom ▷ (r ≫ S) ≫ (λ_ _).hom) =
      r ◁ ((T.mapId i).hom ▷ S ≫ (λ_ S).hom) ≫ 𝟙 _ ≫ 𝟙 _
    calc
      _ = (α_ r (T.map (𝟙 i)) S).inv ≫
          ((b.naturality (𝟙 i)).inv ≫ (U.mapId i).hom ▷ r) ▷ S ≫
          (α_ (𝟙 _) r S).hom ≫ (λ_ _).hom := by bicategory
      _ = _ := by
        dsimp only [r]
        rw [reverseUnit U T b i]
        bicategory
  naturality_comp {a d e} f g := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext S
    change (W.obj (F.obj ⟨op a.as⟩) ⟶ Z) at S
    let U := F.comp V
    let T := F.comp W
    let b := StrongTransPrecomposition.strongTrans F t
    let p := homOp g
    let q := homOp f
    let r := b.app ⟨op e.as⟩
    let s := b.app ⟨op d.as⟩
    let u := b.app ⟨op a.as⟩
    change ((α_ r (T.map (p ≫ q)) S).inv ≫ (b.naturality (p ≫ q)).inv ▷ S ≫
        (α_ (U.map (p ≫ q)) u S).hom) ≫
        ((U.mapComp p q).hom ▷ (u ≫ S) ≫ (α_ (U.map p) (U.map q) (u ≫ S)).hom) =
      r ◁ ((T.mapComp p q).hom ▷ S ≫ (α_ (T.map p) (T.map q) S).hom) ≫ 𝟙 _ ≫
        ((α_ r (T.map p) (T.map q ≫ S)).inv ≫ (b.naturality p).inv ▷ (T.map q ≫ S) ≫
          (α_ (U.map p) s (T.map q ≫ S)).hom) ≫ 𝟙 _ ≫
        U.map p ◁ ((α_ s (T.map q) S).inv ≫ (b.naturality q).inv ▷ S ≫
          (α_ (U.map q) u S).hom) ≫ 𝟙 _
    calc
      _ = (α_ r (T.map (p ≫ q)) S).inv ≫
          ((b.naturality (p ≫ q)).inv ≫ (U.mapComp p q).hom ▷ u) ▷ S ≫
          (α_ (U.map p ≫ U.map q) u S).hom ≫ (α_ (U.map p) (U.map q) (u ≫ S)).hom := by
            bicategory
      _ = _ := by
        dsimp only [u, s, r]
        rw [reversePair U T b p q]
        bicategory

def moveAt (S : W.obj X ⟶ Z) :
    (nativeLegs F W X ≫ (targetAction (F.comp W) (W.obj X) Z).obj S) ≫
        restrictLegs F V W t Z ≅
      nativeLegs F V X ≫ (targetAction (F.comp V) (V.obj X) Z).obj (t.app X ≫ S) := by
  refine Pseudofunctor.StrongTrans.isoMk (fun i => Cat.Hom.isoMk
    (NatIso.ofComponents (fun p =>
      (α_ (t.app (F.obj ⟨op i.as⟩)) (W.map p) S).symm ≪≫
        Bicategory.whiskerRightIso (t.naturality p).symm S ≪≫
        (α_ (V.map p) (t.app X) S)) (by
        intro p q m
        let r := t.app (F.obj ⟨op i.as⟩)
        change r ◁ (W.map₂ m ▷ S) ≫
            ((α_ r (W.map q) S).inv ≫ (t.naturality q).inv ▷ S ≫ (α_ (V.map q) (t.app X) S).hom) =
          ((α_ r (W.map p) S).inv ≫ (t.naturality p).inv ▷ S ≫ (α_ (V.map p) (t.app X) S).hom) ≫
            V.map₂ m ▷ (t.app X ≫ S)
        have h : r ◁ W.map₂ m ≫ (t.naturality q).inv =
            (t.naturality p).inv ≫ V.map₂ m ▷ t.app X := by
          have k : (t.naturality p).hom ≫ r ◁ W.map₂ m =
              V.map₂ m ▷ t.app X ≫ (t.naturality q).hom :=
            (t.naturality_naturality m).symm
          apply (cancel_epi (t.naturality p).hom).mp
          rw [Iso.hom_inv_id_assoc, ← Category.assoc, k, Category.assoc,
            Iso.hom_inv_id, Category.comp_id]
        calc
          _ = (α_ r (W.map p) S).inv ≫ (r ◁ W.map₂ m ≫ (t.naturality q).inv) ▷ S ≫
              (α_ (V.map q) (t.app X) S).hom := by bicategory
          _ = _ := by rw [h]; bicategory))) ?_
  · intro i j f
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext q
    let p := F.map (homOp f)
    let r := t.app (F.obj ⟨op j.as⟩)
    let s := t.app (F.obj ⟨op i.as⟩)
    let u := t.app X
    change ((α_ r (W.map (p ≫ q)) S).inv ≫ (t.naturality (p ≫ q)).inv ▷ S ≫
        (α_ (V.map (p ≫ q)) u S).hom) ≫
        (𝟙 _ ≫ (V.mapComp p q).hom ▷ (u ≫ S) ≫ 𝟙 _ ≫ (α_ (V.map p) (V.map q) (u ≫ S)).hom ≫ 𝟙 _) =
      (𝟙 _ ≫ r ◁ (𝟙 _ ≫ (W.mapComp p q).hom ▷ S ≫ 𝟙 _ ≫ (α_ (W.map p) (W.map q) S).hom ≫ 𝟙 _) ≫
        𝟙 _ ≫ ((α_ r (W.map p) (W.map q ≫ S)).inv ≫ (t.naturality p).inv ▷ (W.map q ≫ S) ≫
        (α_ (V.map p) s (W.map q ≫ S)).hom) ≫ 𝟙 _) ≫
        V.map p ◁ ((α_ s (W.map q) S).inv ≫ (t.naturality q).inv ▷ S ≫ (α_ (V.map q) u S).hom)
    calc
      _ = (α_ r (W.map (p ≫ q)) S).inv ≫
          ((t.naturality (p ≫ q)).inv ≫ (V.mapComp p q).hom ▷ u) ▷ S ≫
          (α_ (V.map p ≫ V.map q) u S).hom ≫ (α_ (V.map p) (V.map q) (u ≫ S)).hom := by
            bicategory
      _ = _ := by
        dsimp only [u, s, r]
        rw [reversePair V W t p q]
        bicategory

def moveSquare :
    coneTest (F.comp W) P (W.obj X) (c ≫ nativeLegs F W X) Z ⋙
      Bicategory.postcomp P (restrictLegs F V W t Z) ≅
    Bicategory.precomp Z (t.app X) ⋙
      coneTest (F.comp V) P (V.obj X) (c ≫ nativeLegs F V X) Z := by
  let b := nativeLegs F W X
  let d := restrictLegs F V W t Z
  refine NatIso.ofComponents (fun S =>
    Bicategory.whiskerRightIso (α_ c b ((targetAction (F.comp W) (W.obj X) Z).obj S)) d ≪≫
      (α_ c _ d) ≪≫ Bicategory.whiskerLeftIso c (moveAt F V X W t Z S) ≪≫
      (α_ c (nativeLegs F V X) _).symm) ?_
  intro S T m
  apply Pseudofunctor.StrongTrans.homCategory.ext
  intro i
  apply Cat.Hom₂.ext
  apply NatTrans.ext
  funext q
  let p : F.obj ⟨op i.as⟩ ⟶ X := (c.app i).toFunctor.obj q
  let r := t.app (F.obj ⟨op i.as⟩)
  change r ◁ (W.map p ◁ m) ≫ (r ◁ 𝟙 _ ≫ 𝟙 _ ≫
      ((α_ r (W.map p) T).inv ≫ (t.naturality p).inv ▷ T ≫ (α_ (V.map p) (t.app X) T).hom) ≫ 𝟙 _) =
    (r ◁ 𝟙 _ ≫ 𝟙 _ ≫
      ((α_ r (W.map p) S).inv ≫ (t.naturality p).inv ▷ S ≫ (α_ (V.map p) (t.app X) S).hom) ≫ 𝟙 _) ≫
        V.map p ◁ (t.app X ◁ m)
  simp only [Bicategory.whiskerLeft_id, Category.id_comp, Category.comp_id]
  exact (bend V W t Z p).hom.naturality m

theorem moveTestIff (h : ∀ A, (Bicategory.precomp Z (t.app A)).IsEquivalence) :
    (coneTest (F.comp W) P (W.obj X) (c ≫ nativeLegs F W X) Z).IsEquivalence ↔
    (coneTest (F.comp V) P (V.obj X) (c ≫ nativeLegs F V X) Z).IsEquivalence := by
  let A := coneTest (F.comp W) P (W.obj X) (c ≫ nativeLegs F W X) Z
  let B := Bicategory.postcomp P (restrictLegs F V W t Z)
  let C := Bicategory.precomp Z (t.app X)
  let D := coneTest (F.comp V) P (V.obj X) (c ≫ nativeLegs F V X) Z
  letI : B.IsEquivalence :=
    (densityPost P (promote (restrictLegs F V W t Z) (fun _ => h _))).isEquivalence_inverse
  letI : C.IsEquivalence := h X
  have e : (A ⋙ B).IsEquivalence ↔ (C ⋙ D).IsEquivalence :=
    CategoryTheory.Functor.isEquivalence_iff_of_iso (moveSquare F P V X c W t Z)
  constructor
  · intro ha
    letI : A.IsEquivalence := ha
    letI := e.mp (by infer_instance)
    exact CategoryTheory.Functor.isEquivalence_of_comp_left C D
  · intro hd
    letI : D.IsEquivalence := hd
    letI := e.mpr (by infer_instance)
    exact CategoryTheory.Functor.isEquivalence_of_comp_right A B

theorem equivCocont (e : Bicategory.Equivalence V W) :
    NativeCocont W ↔ NativeCocont V := by
  have h (I : Type u) [Category.{u} I] (D : Pseudofunctor (LocallyDiscrete Iᵒᵖ) L)
      (Q : Pseudofunctor (LocallyDiscrete I) Cat.{u,u}) (A : L) (d : Q ⟶ targetLegs D A) :
      NativePreserved D Q W A d ↔ NativePreserved D Q V A d := by
    apply forall_congr'
    intro Y
    exact moveTestIff D Q V A d W e.hom Y (fun B => precompOfInverse _ ⟨atObject e B, rfl⟩ Y)
  exact ⟨fun k I _ D Q A d hd => (h I D Q A d).mp (k I D Q A d hd),
    fun k I _ D Q A d hd => (h I D Q A d).mpr (k I D Q A d hd)⟩

theorem changeTest {D D' : Pseudofunctor (LocallyDiscrete Iᵒᵖ) E} (e : D = D')
    (T Y : E) (a : targetLegs F X ⟶ targetLegs D T) (b : targetLegs F X ⟶ targetLegs D' T)
    (ha : HEq a.app b.app) (hn : HEq (@a.naturality) (@b.naturality)) :
    (coneTest D P T (c ≫ a) Y).IsEquivalence ↔ (coneTest D' P T (c ≫ b) Y).IsEquivalence := by
  subst D'
  have extData (p q : Pseudofunctor.StrongTrans (targetLegs F X) (targetLegs D T))
      (h : HEq p.app q.app) (k : HEq (@p.naturality) (@q.naturality)) : p = q := by
    rcases p with ⟨x, f, _, _, _⟩
    rcases q with ⟨y, g, _, _, _⟩
    change HEq x y at h
    have e₁ := eq_of_heq h
    subst y
    change HEq (@f) (@g) at k
    have e₂ := eq_of_heq k
    subst g
    rfl
  have h : a = b := extData a b ha hn
  rw [h]

theorem compositeTest (G : Pseudofunctor E M) (Y : M) :
    (coneTest (F.comp (V.comp G)) P (G.obj (V.obj X)) (c ≫ nativeLegs F (V.comp G) X) Y).IsEquivalence ↔
    (coneTest ((F.comp V).comp G) P (G.obj (V.obj X))
      ((c ≫ nativeLegs F V X) ≫ nativeLegs (F.comp V) G (V.obj X)) Y).IsEquivalence := by
  let a := nativeLegs F V X
  let b := nativeLegs (F.comp V) G (V.obj X)
  refine (changeTest F P X c (pseudoAssocEq F V G).symm (G.obj (V.obj X)) Y
    (nativeLegs F (V.comp G) X) (a ≫ b) ?_ ?_).trans ?_
  · rfl
  · apply heq_of_eq
    funext i j f
    apply Iso.ext
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext s
    let p := F.map (homOp f)
    change G.map₂ (V.mapComp p s).hom ≫ (G.mapComp (V.map p) (V.map s)).hom =
      𝟙 _ ≫ G.map₂ (V.mapComp p s).hom ≫ 𝟙 _ ≫ (G.mapComp (V.map p) (V.map s)).hom ≫ 𝟙 _
    simp only [Category.id_comp, Category.comp_id]
  · exact CategoryTheory.Functor.isEquivalence_iff_of_iso
      (CategoryTheory.Functor.isoWhiskerLeft (targetAction ((F.comp V).comp G) _ Y)
        ((Bicategory.precomposing P _ (targetLegs ((F.comp V).comp G) Y)).mapIso
          (α_ c a b).symm))

variable (J : GrothendieckTopology K)
  (hi : ∀ {A B : K} (g : A ⟶ B), IsIso g)
  (R : Pseudofunctor (InducedBicategory _ (fun x : Subtype (fun A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u} => A.IsStack J) => x.val)) E)

theorem reflectorCocont : NativeCocont (reflector.{u,u,u,u} J hi) := by
  intro I _ D Q A d hd B
  let a := reflector.{u,u,u,u} J hi
  let i := KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J
  let U := Pseudofunctor.id (Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u})
  have hU : ∀ X Y, (U.mapFunctor X Y).IsEquivalence := by
    intro X Y
    change (𝟭 (X ⟶ Y)).IsEquivalence
    infer_instance
  have hi' : ∀ X Y, (i.mapFunctor X Y).IsEquivalence := fun X Y =>
    (forgetHom (fun A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u} => A.IsStack J) X Y).isEquivalence_functor
  have h := (localTestIff D Q U A d hU B.val).mp (hd B.val)
  have k := (moveTestIff D Q U A d (a.comp i) (unitInto J hi) B.val
    (fun X => KUOS.Architecture.DependentOriginationEtaV31.universal J X B.val B.property)).mpr h
  exact (localTestIff (D.comp a) Q i (a.obj A) (d ≫ nativeLegs D a A) hi' B).mpr
    ((compositeTest D Q a A d i B.val).mp k)

theorem reflectCocont (h : PresheafCocont ((reflector.{u,u,u,u} J hi).comp R)) :
    NativeCocont R :=
  (equivCocont R _ (recovery J hi R)).mp
    (recoveredCocont J hi R ((pullbackIff J hi R).mpr h))

theorem transferCocont (h : NativeCocont R) :
    PresheafCocont ((reflector.{u,u,u,u} J hi).comp R) :=
  compCocont (reflector.{u,u,u,u} J hi) R (reflectorCocont J hi) h

theorem stackCocontIff :
    NativeCocont R ↔ PresheafCocont ((reflector.{u,u,u,u} J hi).comp R) :=
  ⟨transferCocont J hi R, reflectCocont J hi R⟩

theorem presentationIff :
    NativeCocont R ↔ PresentedCocont J hi R :=
  (stackCocontIff J hi R).trans (pullbackIff J hi R).symm

end
#print axioms reverseUnit
#print axioms reversePair
#print axioms bend
#print axioms restrictLegs
#print axioms moveAt
#print axioms moveSquare
#print axioms moveTestIff
#print axioms equivCocont
#print axioms changeTest
#print axioms compositeTest
#print axioms reflectorCocont
#print axioms reflectCocont
#print axioms transferCocont
#print axioms stackCocontIff
#print axioms presentationIff
end KUOS.Architecture.DependentOriginationEtaV50
