import KUOS.Architecture.DependentOriginationEtaV48

/-! Internal weighted stack cones and comparison of successive images.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV49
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

def nativeChange {A B : L} (p : A ⟶ B) :
    Bicategory.precomp X p ⋙ V.mapFunctor A X ≅
      V.mapFunctor B X ⋙ Bicategory.precomp (V.obj X) (V.map p) :=
  NatIso.ofComponents (fun s => V.mapComp p s)
    (fun {_ _} m => V.toOplax.mapComp_naturality_right p m)

def nativeLegs : targetLegs F X ⟶ targetLegs (F.comp V) (V.obj X) where
  app a := (V.mapFunctor (F.obj ⟨op a.as⟩) X).toCatHom
  naturality f := Cat.Hom.isoMk (nativeChange V X (F.map (homOp f)))
  naturality_naturality {a b f g} k := by
    obtain rfl := LocallyDiscrete.eq_of_hom k
    rw [show k = 𝟙 f from Subsingleton.elim _ _, (targetLegs F X).map₂_id,
      (targetLegs (F.comp V) (V.obj X)).map₂_id]
    simp
  naturality_id a := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext s
    let i := LocallyDiscrete.mk (op a.as)
    let m := (F.mapId i).hom
    change (V.mapComp (F.map (𝟙 i)) s).hom ≫
        ((V.map₂ m ≫ (V.mapId (F.obj i)).hom) ▷ V.map s ≫ (λ_ (V.map s)).hom) =
      V.map₂ (m ▷ s ≫ (λ_ s).hom) ≫ 𝟙 _ ≫ 𝟙 _
    simp only [PrelaxFunctor.map₂_comp, V.map₂_whisker_right, V.map₂_left_unitor,
      Bicategory.comp_whiskerRight, Category.assoc, Iso.inv_hom_id_assoc, Category.comp_id]
  naturality_comp {a b d} f g := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext s
    let p := F.map (homOp g)
    let q := F.map (homOp f)
    let m := (F.mapComp (homOp g) (homOp f)).hom
    change (V.mapComp (F.map (homOp g ≫ homOp f)) s).hom ≫
        ((V.map₂ m ≫ (V.mapComp p q).hom) ▷ V.map s ≫ (α_ (V.map p) (V.map q) (V.map s)).hom) =
      V.map₂ (m ▷ s ≫ (α_ p q s).hom) ≫ 𝟙 _ ≫ (V.mapComp p (q ≫ s)).hom ≫ 𝟙 _ ≫
        V.map p ◁ (V.mapComp q s).hom ≫ 𝟙 _
    dsimp only [p, q]
    simp only [PrelaxFunctor.map₂_comp, V.map₂_whisker_right, V.map₂_associator,
      Bicategory.comp_whiskerRight, Category.assoc, Iso.inv_hom_id_assoc,
      Category.id_comp, Category.comp_id, Bicategory.whiskerLeft_inv_hom]

variable {Y : L} (r : X ⟶ Y)

def nativeSquare :
    (targetAction F X Y).obj r ≫ nativeLegs F V Y ≅
      nativeLegs F V X ≫ (targetAction (F.comp V) (V.obj X) (V.obj Y)).obj (V.map r) := by
  refine Pseudofunctor.StrongTrans.isoMk (fun a => Cat.Hom.isoMk
    (NatIso.ofComponents (fun s => V.mapComp s r)
      (fun {_ _} m => V.toOplax.mapComp_naturality_left m r))) ?_
  intro a b f
  apply Cat.Hom₂.ext
  apply NatTrans.ext
  funext s
  let p := F.map (homOp f)
  change (V.mapComp (p ≫ s) r).hom ≫
      (𝟙 _ ≫ (V.mapComp p s).hom ▷ V.map r ≫ 𝟙 _ ≫ (α_ (V.map p) (V.map s) (V.map r)).hom ≫ 𝟙 _) =
    (𝟙 _ ≫ V.map₂ (α_ p s r).hom ≫ 𝟙 _ ≫ (V.mapComp p (s ≫ r)).hom ≫ 𝟙 _) ≫
      V.map p ◁ (V.mapComp s r).hom
  simp only [Category.id_comp, Category.comp_id, V.map₂_associator, Category.assoc,
    Iso.inv_hom_id_assoc, Bicategory.whiskerLeft_inv_hom]

def coneTest (Y : L) :=
  targetAction F X Y ⋙ Bicategory.precomp (targetLegs F Y) c

def NativeUniversal : Prop := ∀ Y, (coneTest F P X c Y).IsEquivalence

def NativePreserved : Prop :=
  NativeUniversal (F.comp V) P (V.obj X) (c ≫ nativeLegs F V X)

def NativeCocont : Prop :=
  ∀ (I : Type u) [Category.{u} I] (F : Pseudofunctor (LocallyDiscrete Iᵒᵖ) L)
    (P : Pseudofunctor (LocallyDiscrete I) Cat.{u,u}) (X : L) (c : P ⟶ targetLegs F X),
    NativeUniversal F P X c → NativePreserved F P V X c

def localSquare (Y : L) :
    coneTest F P X c Y ⋙ Bicategory.postcomp P (nativeLegs F V Y) ≅
    V.mapFunctor X Y ⋙ coneTest (F.comp V) P (V.obj X) (c ≫ nativeLegs F V X) (V.obj Y) := by
  refine NatIso.ofComponents (fun t =>
    (α_ c ((targetAction F X Y).obj t) (nativeLegs F V Y)) ≪≫
      Bicategory.whiskerLeftIso c (nativeSquare F V X t) ≪≫
      (α_ c (nativeLegs F V X) _).symm) ?_
  intro t t' m
  apply Pseudofunctor.StrongTrans.homCategory.ext
  intro i
  apply Cat.Hom₂.ext
  apply NatTrans.ext
  funext q
  let p : F.obj ⟨op i.as⟩ ⟶ X := (c.app i).toFunctor.obj q
  change V.map₂ (p ◁ m) ≫ (𝟙 _ ≫ (V.mapComp p t').hom ≫ 𝟙 _) =
    (𝟙 _ ≫ (V.mapComp p t).hom ≫ 𝟙 _) ≫ V.map p ◁ V.map₂ m
  simp only [Category.id_comp, Category.comp_id]
  exact V.toOplax.mapComp_naturality_right p m

theorem localTestIff (h : ∀ A B, (V.mapFunctor A B).IsEquivalence) (Y : L) :
    (coneTest F P X c Y).IsEquivalence ↔
    (coneTest (F.comp V) P (V.obj X) (c ≫ nativeLegs F V X) (V.obj Y)).IsEquivalence := by
  let A := coneTest F P X c Y
  let B := Bicategory.postcomp P (nativeLegs F V Y)
  let C := V.mapFunctor X Y
  let D := coneTest (F.comp V) P (V.obj X) (c ≫ nativeLegs F V X) (V.obj Y)
  letI : B.IsEquivalence :=
    (densityPost P (promote (nativeLegs F V Y) (fun _ => h _ _))).isEquivalence_inverse
  letI : C.IsEquivalence := h _ _
  have e : (A ⋙ B).IsEquivalence ↔ (C ⋙ D).IsEquivalence :=
    CategoryTheory.Functor.isEquivalence_iff_of_iso (localSquare F P V X c Y)
  constructor
  · intro ha
    letI : A.IsEquivalence := ha
    letI := e.mp (by infer_instance)
    exact CategoryTheory.Functor.isEquivalence_of_comp_left C D
  · intro hd
    letI : D.IsEquivalence := hd
    letI := e.mpr (by infer_instance)
    exact CategoryTheory.Functor.isEquivalence_of_comp_right A B

theorem changeDiagram {D D' : Pseudofunctor (LocallyDiscrete Iᵒᵖ) E} (e : D = D')
    (T : E) (a : targetLegs F X ⟶ targetLegs D T) (b : targetLegs F X ⟶ targetLegs D' T)
    (ha : HEq a.app b.app) (hn : HEq (@a.naturality) (@b.naturality)) :
    NativeUniversal D P T (c ≫ a) ↔ NativeUniversal D' P T (c ≫ b) := by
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

theorem compositeIff (W : Pseudofunctor E M) :
    NativePreserved F P (V.comp W) X c ↔
      NativePreserved (F.comp V) P W (V.obj X) (c ≫ nativeLegs F V X) := by
  let a := nativeLegs F V X
  let b := nativeLegs (F.comp V) W (V.obj X)
  refine (changeDiagram F P X c (pseudoAssocEq F V W).symm (W.obj (V.obj X))
    (nativeLegs F (V.comp W) X) (a ≫ b) ?_ ?_).trans ?_
  · rfl
  · apply heq_of_eq
    funext i j f
    apply Iso.ext
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext s
    let p := F.map (homOp f)
    change W.map₂ (V.mapComp p s).hom ≫ (W.mapComp (V.map p) (V.map s)).hom =
      𝟙 _ ≫ W.map₂ (V.mapComp p s).hom ≫ 𝟙 _ ≫ (W.mapComp (V.map p) (V.map s)).hom ≫ 𝟙 _
    simp only [Category.id_comp, Category.comp_id]
  · unfold NativePreserved NativeUniversal
    apply forall_congr'
    intro Z
    exact CategoryTheory.Functor.isEquivalence_iff_of_iso
      (CategoryTheory.Functor.isoWhiskerLeft (targetAction ((F.comp V).comp W) _ Z)
        ((Bicategory.precomposing P _ (targetLegs ((F.comp V).comp W) Z)).mapIso
          (α_ c a b).symm))

theorem compCocont (W : Pseudofunctor E M) (hV : NativeCocont V) (hW : NativeCocont W) :
    NativeCocont (V.comp W) := by
  intro I _ F P X c hc
  exact (compositeIff F P V X c W).mpr (hW I _ P _ _ (hV I F P X c hc))

variable (J : GrothendieckTopology K)
  (hi : ∀ {A B : K} (g : A ⟶ B), IsIso g)
  (D : Pseudofunctor (LocallyDiscrete Iᵒᵖ) (InducedBicategory _ (fun x : Subtype (fun A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u} => A.IsStack J) => x.val)))
  (B : InducedBicategory _ (fun x : Subtype (fun A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u} => A.IsStack J) => x.val)) (d : P ⟶ targetLegs D B)
  (R : Pseudofunctor (InducedBicategory _ (fun x : Subtype (fun A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u} => A.IsStack J) => x.val)) E)

def underlyingCone : P ⟶ legs (D.comp (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J)) B.val :=
  d ≫ nativeLegs D (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J) B

theorem stackUniversalIff :
    NativeUniversal D P B d ↔
      StackUniversal J (D.comp (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J)) P B.val (underlyingCone P J D B d) := by
  have e := localTestIff D P (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J) B d
    (fun U T => (forgetHom (fun A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u} =>
      A.IsStack J) U T).isEquivalence_functor)
  constructor
  · intro h Y hY
    exact (e ⟨Y, hY⟩).mp (h _)
  · intro h Y
    exact (e Y).mpr (h Y.val Y.property)

theorem recoveredImageIff :
    NativePreserved D P ((KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J).comp
      ((reflector.{u,u,u,u} J hi).comp R)) B d ↔
    Preserved (D.comp (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J)) P
      ((reflector.{u,u,u,u} J hi).comp R) B.val (underlyingCone P J D B d) :=
  compositeIff D P (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J) B d
    ((reflector.{u,u,u,u} J hi).comp R)

theorem recoveredCocont (h : PresentedCocont J hi R) :
    NativeCocont ((KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J).comp
      ((reflector.{u,u,u,u} J hi).comp R)) := by
  intro I _ D P B d hd
  exact (recoveredImageIff P J hi D B d R).mpr
    (h I _ P B _ ((stackUniversalIff P J D B d).mp hd))

theorem nativeRepresentative (h : PresheafCocont ((reflector.{u,u,u,u} J hi).comp R)) :
    ∃ S, Nonempty (Bicategory.Equivalence R S) ∧ NativeCocont S :=
  ⟨_, ⟨recovery J hi R⟩, recoveredCocont J hi R ((pullbackIff J hi R).mpr h)⟩

end
#print axioms nativeChange
#print axioms nativeLegs
#print axioms nativeSquare
#print axioms coneTest
#print axioms NativeUniversal
#print axioms NativePreserved
#print axioms NativeCocont
#print axioms localSquare
#print axioms localTestIff
#print axioms changeDiagram
#print axioms compositeIff
#print axioms compCocont
#print axioms underlyingCone
#print axioms stackUniversalIff
#print axioms recoveredImageIff
#print axioms recoveredCocont
#print axioms nativeRepresentative
end KUOS.Architecture.DependentOriginationEtaV49
