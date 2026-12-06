import KUOS.Architecture.QiC60SharedEdgeBundledBicategoryV6_36

/-!
Qi v6.37 R1: candidate strict isomorphism of the two genuine fixed-endpoint
bicategories. Recover the actual inverse on 1-cells and 2-cells, prove
all strict pseudofunctor laws, then prove both composites equal identity.
No claim about arbitrary compatible local objects, weak bilimits,
higher strictification or the historical F125 concrete transport.
-/
namespace KUOS.Architecture.QiC60SharedEdgeV637
open CategoryTheory Bicategory
open KUOS.Architecture.QiC60SharedEdgeV626
open KUOS.Architecture.QiC60SharedEdgeV627
open KUOS.Architecture.QiC60SharedEdgeV631
open KUOS.Architecture.QiC60SharedEdgeV633
open KUOS.Architecture.QiC60SharedEdgeV634
open KUOS.Architecture.QiC60SharedEdgeV635
open KUOS.Architecture.QiC60SharedEdgeV636
open scoped Pseudofunctor.StrongTrans
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 8192
set_option maxHeartbeats 16000000
noncomputable section
universe u v w uC vC uA vA wA uD vD wD

/-- A dependent conjugation along both endpoints is heterogeneous
equality, not identification of unrelated boundary objects. -/
theorem selectedV637Transport_heq {C : Type uC} [Category.{vC} C]
    {X Y X' Y' : C} (hx : X = X') (hy : Y = Y') (m : X' ⟶ Y') :
    HEq (eqToHom hx ≫ m ≫ eqToHom hy.symm) m := by
  subst X'
  subst Y'
  exact heq_of_eq (by simp only [eqToHom_refl, Category.id_comp, Category.comp_id])

/-- Extensionality for the actual underlying prelax functors, keeping
the object equalities and both levels of dependent maps explicit. -/
theorem selectedV637Prelax_ext {A : Type uA} [Bicategory.{wA,vA} A]
    {D : Type uD} [Bicategory.{wD,vD} D]
    {P Q : PrelaxFunctor A D} (ho : P.obj = Q.obj)
    (hm : ∀ {a b : A} (f : a ⟶ b), HEq (P.map f) (Q.map f))
    (h₂ : ∀ {a b : A} {f g : a ⟶ b} (m : f ⟶ g),
      HEq (P.map₂ m) (Q.map₂ m)) : P = Q := by
  cases P with
  | mk p pi pc =>
    cases Q with
    | mk q qi qc =>
      cases p with
      | mk p pm₂ =>
        cases q with
        | mk q qm₂ =>
          cases p with
          | mk po pm =>
            cases q with
            | mk qo qm =>
              change po = qo at ho
              subst qo
              have e : @pm = @qm := by
                funext a b f
                exact eq_of_heq (hm f)
              subst qm
              have e₂ : @pm₂ = @qm₂ := by
                funext a b f g m
                exact eq_of_heq (h₂ m)
              subst qm₂
              rfl

section Descent
variable {B : Type u} [Bicategory.{w,v} B]
variable {F G H I : StrictPseudofunctor B SelectedV626GlobalObject}

/-- The exact inverse on local modifications. The preimage is the
certified v6.32 lift, after transport along the v6.31 inverse identities. -/
def selectedV637LiftHom {T U : SelectedV631Family F G} (m : T ⟶ U) :
    selectedV631Lift T ⟶ selectedV631Lift U :=
  (selectedV633FullyFaithful (F := F) (G := G)).preimage
    (eqToHom (selectedV631ConeOfLift T) ≫ m ≫ eqToHom (selectedV631ConeOfLift U).symm)

theorem selectedV637Localize_liftHom {T U : SelectedV631Family F G} (m : T ⟶ U) :
    HEq (selectedV633LocalizeHom (selectedV637LiftHom m)) m := by
  have e := (selectedV633FullyFaithful (F := F) (G := G)).map_preimage
    (eqToHom (selectedV631ConeOfLift T) ≫ m ≫ eqToHom (selectedV631ConeOfLift U).symm)
  exact (heq_of_eq e).trans
    (selectedV637Transport_heq (selectedV631ConeOfLift T) (selectedV631ConeOfLift U) m)

/-- Reflection of two-cell equality requires equality of both genuine
global boundaries; full faithfulness alone is not an untyped reflection. -/
theorem selectedV637Reflect
    {f g f' g' : Pseudofunctor.StrongTrans F.toPseudofunctor G.toPseudofunctor}
    (hf : f = f') (hg : g = g') {m : f ⟶ g} {n : f' ⟶ g'}
    (h : HEq (selectedV633LocalizeHom m) (selectedV633LocalizeHom n)) :
    HEq m n := by
  subst f'
  subst g'
  exact heq_of_eq ((selectedV633FullyFaithful (F := F) (G := G)).map_injective
    (eq_of_heq h))

theorem selectedV637Lift_localizeHom
    {f g : Pseudofunctor.StrongTrans F.toPseudofunctor G.toPseudofunctor} (m : f ⟶ g) :
    HEq (selectedV637LiftHom (selectedV633LocalizeHom m)) m := by
  exact selectedV637Reflect (selectedV631LiftConeOf f) (selectedV631LiftConeOf g)
    (selectedV637Localize_liftHom (selectedV633LocalizeHom m))

theorem selectedV637Lift_id (F : StrictPseudofunctor B SelectedV626GlobalObject) :
    selectedV631Lift (selectedV634Id F) = Pseudofunctor.StrongTrans.id F.toPseudofunctor := by
  apply (selectedV631StrongEquiv (F := F) (G := F)).injective
  change selectedV631ConeOf (selectedV631Lift (selectedV634Id F)) =
    selectedV631ConeOf (Pseudofunctor.StrongTrans.id F.toPseudofunctor)
  rw [selectedV631ConeOfLift, selectedV634ConeOf_id]

theorem selectedV637Lift_comp (T : SelectedV631Family F G) (U : SelectedV631Family G H) :
    selectedV631Lift (selectedV634Comp T U) =
      Pseudofunctor.StrongTrans.vcomp (selectedV631Lift T) (selectedV631Lift U) := by
  apply (selectedV631StrongEquiv (F := F) (G := H)).injective
  change selectedV631ConeOf (selectedV631Lift (selectedV634Comp T U)) =
    selectedV631ConeOf (Pseudofunctor.StrongTrans.vcomp (selectedV631Lift T) (selectedV631Lift U))
  simp only [selectedV631ConeOfLift, selectedV634ConeOf_comp]

theorem selectedV637LiftHom_id (T : SelectedV631Family F G) :
    selectedV637LiftHom (𝟙 T) = 𝟙 (selectedV631Lift T) := by
  apply eq_of_heq
  apply selectedV637Reflect rfl rfl
  have e := (selectedV633LocalizeFunctor (F := F) (G := G)).map_id (selectedV631Lift T)
  exact (selectedV637Localize_liftHom (𝟙 T)).trans
    ((heq_of_eq e).trans (selectedV633Id_heq (selectedV631ConeOfLift T))).symm

theorem selectedV637LiftHom_comp {T U V : SelectedV631Family F G}
    (m : T ⟶ U) (n : U ⟶ V) :
    selectedV637LiftHom (m ≫ n) = selectedV637LiftHom m ≫ selectedV637LiftHom n := by
  apply eq_of_heq
  apply selectedV637Reflect rfl rfl
  have e := (selectedV633LocalizeFunctor (F := F) (G := G)).map_comp
    (selectedV637LiftHom m) (selectedV637LiftHom n)
  exact (selectedV637Localize_liftHom (m ≫ n)).trans
    ((heq_of_eq e).trans (selectedV633Comp_heq
      (selectedV631ConeOfLift T) (selectedV631ConeOfLift U) (selectedV631ConeOfLift V)
      (selectedV637Localize_liftHom m) (selectedV637Localize_liftHom n))).symm

theorem selectedV637WhiskerLeft_heq
    {T T' : SelectedV631Family F G} {U V U' V' : SelectedV631Family G H}
    (ht : T = T') (hu : U = U') (hv : V = V')
    {m : U ⟶ V} {n : U' ⟶ V'} (hm : HEq m n) :
    HEq (selectedV634WhiskerLeft T m) (selectedV634WhiskerLeft T' n) := by
  subst T'
  subst U'
  subst V'
  have e : m = n := eq_of_heq hm
  subst n
  rfl

theorem selectedV637WhiskerRight_heq
    {T U T' U' : SelectedV631Family F G} {V V' : SelectedV631Family G H}
    (ht : T = T') (hu : U = U') (hv : V = V')
    {m : T ⟶ U} {n : T' ⟶ U'} (hm : HEq m n) :
    HEq (selectedV634WhiskerRight m V) (selectedV634WhiskerRight n V') := by
  subst T'
  subst U'
  subst V'
  have e : m = n := eq_of_heq hm
  subst n
  rfl

theorem selectedV637Left_heq {T U : SelectedV631Family F G} (h : T = U) :
    HEq (selectedV635Left T).hom (selectedV635Left U).hom := by
  subst U
  rfl

theorem selectedV637Right_heq {T U : SelectedV631Family F G} (h : T = U) :
    HEq (selectedV635Right T).hom (selectedV635Right U).hom := by
  subst U
  rfl

theorem selectedV637Assoc_heq
    {T T' : SelectedV631Family F G} {U U' : SelectedV631Family G H}
    {V V' : SelectedV631Family H I} (ht : T = T') (hu : U = U') (hv : V = V') :
    HEq (selectedV635Assoc T U V).hom (selectedV635Assoc T' U' V').hom := by
  subst T'
  subst U'
  subst V'
  rfl

theorem selectedV637LiftHom_left (T : SelectedV631Family F G)
    {U V : SelectedV631Family G H} (m : U ⟶ V) :
    HEq (selectedV637LiftHom (selectedV634WhiskerLeft T m))
      (Pseudofunctor.StrongTrans.whiskerLeft (selectedV631Lift T) (selectedV637LiftHom m)) := by
  apply selectedV637Reflect (selectedV637Lift_comp T U) (selectedV637Lift_comp T V)
  exact (selectedV637Localize_liftHom (selectedV634WhiskerLeft T m)).trans
    ((selectedV634Localize_left (selectedV631Lift T) (selectedV637LiftHom m)).trans
      (selectedV637WhiskerLeft_heq (selectedV631ConeOfLift T) (selectedV631ConeOfLift U)
        (selectedV631ConeOfLift V) (selectedV637Localize_liftHom m))).symm

theorem selectedV637LiftHom_right {T U : SelectedV631Family F G}
    (m : T ⟶ U) (V : SelectedV631Family G H) :
    HEq (selectedV637LiftHom (selectedV634WhiskerRight m V))
      (Pseudofunctor.StrongTrans.whiskerRight (selectedV637LiftHom m) (selectedV631Lift V)) := by
  apply selectedV637Reflect (selectedV637Lift_comp T V) (selectedV637Lift_comp U V)
  exact (selectedV637Localize_liftHom (selectedV634WhiskerRight m V)).trans
    ((selectedV634Localize_right (selectedV637LiftHom m) (selectedV631Lift V)).trans
      (selectedV637WhiskerRight_heq (selectedV631ConeOfLift T) (selectedV631ConeOfLift U)
        (selectedV631ConeOfLift V) (selectedV637Localize_liftHom m))).symm

theorem selectedV637LeftBoundary (T : SelectedV631Family F G) :
    selectedV631Lift (selectedV634Comp (selectedV634Id F) T) =
      Pseudofunctor.StrongTrans.vcomp (Pseudofunctor.StrongTrans.id F.toPseudofunctor)
        (selectedV631Lift T) := by
  rw [selectedV637Lift_comp, selectedV637Lift_id]

theorem selectedV637RightBoundary (T : SelectedV631Family F G) :
    selectedV631Lift (selectedV634Comp T (selectedV634Id G)) =
      Pseudofunctor.StrongTrans.vcomp (selectedV631Lift T)
        (Pseudofunctor.StrongTrans.id G.toPseudofunctor) := by
  rw [selectedV637Lift_comp, selectedV637Lift_id]

theorem selectedV637AssocLeftBoundary (T : SelectedV631Family F G)
    (U : SelectedV631Family G H) (V : SelectedV631Family H I) :
    selectedV631Lift (selectedV634Comp (selectedV634Comp T U) V) =
      Pseudofunctor.StrongTrans.vcomp
        (Pseudofunctor.StrongTrans.vcomp (selectedV631Lift T) (selectedV631Lift U))
        (selectedV631Lift V) := by
  simp only [selectedV637Lift_comp]

theorem selectedV637AssocRightBoundary (T : SelectedV631Family F G)
    (U : SelectedV631Family G H) (V : SelectedV631Family H I) :
    selectedV631Lift (selectedV634Comp T (selectedV634Comp U V)) =
      Pseudofunctor.StrongTrans.vcomp (selectedV631Lift T)
        (Pseudofunctor.StrongTrans.vcomp (selectedV631Lift U) (selectedV631Lift V)) := by
  simp only [selectedV637Lift_comp]

theorem selectedV637LiftHom_left_unitor (T : SelectedV631Family F G) :
    HEq (selectedV637LiftHom (selectedV635Left T).hom)
      (Pseudofunctor.StrongTrans.leftUnitor (selectedV631Lift T)).hom := by
  apply selectedV637Reflect (selectedV637LeftBoundary T) rfl
  exact (selectedV637Localize_liftHom (selectedV635Left T).hom).trans
    ((selectedV635Localize_left_hom (selectedV631Lift T)).trans
      (selectedV637Left_heq (selectedV631ConeOfLift T))).symm

theorem selectedV637LiftHom_right_unitor (T : SelectedV631Family F G) :
    HEq (selectedV637LiftHom (selectedV635Right T).hom)
      (Pseudofunctor.StrongTrans.rightUnitor (selectedV631Lift T)).hom := by
  apply selectedV637Reflect (selectedV637RightBoundary T) rfl
  exact (selectedV637Localize_liftHom (selectedV635Right T).hom).trans
    ((selectedV635Localize_right_hom (selectedV631Lift T)).trans
      (selectedV637Right_heq (selectedV631ConeOfLift T))).symm

theorem selectedV637LiftHom_assoc (T : SelectedV631Family F G)
    (U : SelectedV631Family G H) (V : SelectedV631Family H I) :
    HEq (selectedV637LiftHom (selectedV635Assoc T U V).hom)
      (Pseudofunctor.StrongTrans.associator (selectedV631Lift T)
        (selectedV631Lift U) (selectedV631Lift V)).hom := by
  apply selectedV637Reflect (selectedV637AssocLeftBoundary T U V)
    (selectedV637AssocRightBoundary T U V)
  exact (selectedV637Localize_liftHom (selectedV635Assoc T U V).hom).trans
    ((selectedV635Localize_assoc_hom (selectedV631Lift T) (selectedV631Lift U)
      (selectedV631Lift V)).trans
      (selectedV637Assoc_heq (selectedV631ConeOfLift T) (selectedV631ConeOfLift U)
        (selectedV631ConeOfLift V))).symm

set_option backward.isDefEq.respectTransparency false in
/-- Bundle the inverse on actual compatible families as an actual strict
pseudofunctor. Every coherence comparison is supplied by boundary equality. -/
def selectedV637LiftCore :
    StrictPseudofunctorCore (SelectedV636Local B) (SelectedV636Global B) where
  obj a := ⟨a.strict⟩
  map {a b} T := selectedV631Lift (F := a.strict) (G := b.strict) T
  map₂ {a b} {_ _} m := selectedV637LiftHom (F := a.strict) (G := b.strict) m
  map₂_id := by
    intro a b T
    exact selectedV637LiftHom_id T
  map₂_comp := by
    intro a b T U V m n
    exact selectedV637LiftHom_comp m n
  map_id a := selectedV637Lift_id a.strict
  map_comp {a b c} T U := selectedV637Lift_comp (F := a.strict) (G := b.strict) (H := c.strict) T U
  map₂_whisker_left := by
    intro a b c T U V m
    exact selectedV636Hom_transport (C := Pseudofunctor.StrongTrans a.strict.toPseudofunctor c.strict.toPseudofunctor)
      (selectedV637Lift_comp T U) (selectedV637Lift_comp T V) (selectedV637LiftHom_left T m)
  map₂_whisker_right := by
    intro a b c T U m V
    exact selectedV636Hom_transport (C := Pseudofunctor.StrongTrans a.strict.toPseudofunctor c.strict.toPseudofunctor)
      (selectedV637Lift_comp T V) (selectedV637Lift_comp U V) (selectedV637LiftHom_right m V)
  map₂_left_unitor := by
    intro a b T
    simpa only [eqToHom_refl, Category.comp_id] using
      (selectedV636Hom_transport (C := Pseudofunctor.StrongTrans a.strict.toPseudofunctor b.strict.toPseudofunctor)
        (selectedV637LeftBoundary T) rfl (selectedV637LiftHom_left_unitor T))
  map₂_right_unitor := by
    intro a b T
    simpa only [eqToHom_refl, Category.comp_id] using
      (selectedV636Hom_transport (C := Pseudofunctor.StrongTrans a.strict.toPseudofunctor b.strict.toPseudofunctor)
        (selectedV637RightBoundary T) rfl (selectedV637LiftHom_right_unitor T))
  map₂_associator := by
    intro a b c d T U V
    exact selectedV636Hom_transport (C := Pseudofunctor.StrongTrans a.strict.toPseudofunctor d.strict.toPseudofunctor)
      (selectedV637AssocLeftBoundary T U V) (selectedV637AssocRightBoundary T U V)
      (selectedV637LiftHom_assoc T U V)

def selectedV637Lift :
    StrictPseudofunctor (SelectedV636Local B) (SelectedV636Global B) :=
  StrictPseudofunctor.mk' (selectedV637LiftCore (B := B))

set_option backward.isDefEq.respectTransparency false in
/-- The composite of localization and descent is the actual identity
strict pseudofunctor, including dependent action on two-morphisms. -/
theorem selectedV637Localization_comp_lift :
    (selectedV636Localization (B := B)).comp (selectedV637Lift (B := B)) =
      StrictPseudofunctor.id (SelectedV636Global B) := by
  apply selectedV627Strict_ext
  apply selectedV637Prelax_ext
  · funext a
    cases a
    rfl
  · intro a b f
    exact heq_of_eq (selectedV631LiftConeOf f)
  · intro a b f g m
    exact selectedV637Lift_localizeHom m

set_option backward.isDefEq.respectTransparency false in
theorem selectedV637Lift_comp_localization :
    (selectedV637Lift (B := B)).comp (selectedV636Localization (B := B)) =
      StrictPseudofunctor.id (SelectedV636Local B) := by
  apply selectedV627Strict_ext
  apply selectedV637Prelax_ext
  · funext a
    cases a
    rfl
  · intro a b T
    exact heq_of_eq (selectedV631ConeOfLift T)
  · intro a b T U m
    exact selectedV637Localize_liftHom m

/-- Exact strict inverse data on the two fixed-endpoint bicategories.
This is stronger than the existence of local Hom equivalences alone.
It does not enlarge the local object type to arbitrary weak cones. -/
structure SelectedV637StrictIsomorphism (B : Type u) [Bicategory.{w,v} B] where
  forward : StrictPseudofunctor (SelectedV636Global B) (SelectedV636Local B)
  inverse : StrictPseudofunctor (SelectedV636Local B) (SelectedV636Global B)
  forward_inverse : forward.comp inverse = StrictPseudofunctor.id (SelectedV636Global B)
  inverse_forward : inverse.comp forward = StrictPseudofunctor.id (SelectedV636Local B)

def selectedV637StrictIsomorphism : SelectedV637StrictIsomorphism B where
  forward := selectedV636Localization
  inverse := selectedV637Lift
  forward_inverse := selectedV637Localization_comp_lift
  inverse_forward := selectedV637Lift_comp_localization

end Descent
#print axioms selectedV637Transport_heq
#print axioms selectedV637Prelax_ext
#print axioms selectedV637LiftHom
#print axioms selectedV637Localize_liftHom
#print axioms selectedV637Reflect
#print axioms selectedV637Lift_localizeHom
#print axioms selectedV637Lift_id
#print axioms selectedV637Lift_comp
#print axioms selectedV637LiftHom_id
#print axioms selectedV637LiftHom_comp
#print axioms selectedV637WhiskerLeft_heq
#print axioms selectedV637WhiskerRight_heq
#print axioms selectedV637Left_heq
#print axioms selectedV637Right_heq
#print axioms selectedV637Assoc_heq
#print axioms selectedV637LiftHom_left
#print axioms selectedV637LiftHom_right
#print axioms selectedV637LeftBoundary
#print axioms selectedV637RightBoundary
#print axioms selectedV637AssocLeftBoundary
#print axioms selectedV637AssocRightBoundary
#print axioms selectedV637LiftHom_left_unitor
#print axioms selectedV637LiftHom_right_unitor
#print axioms selectedV637LiftHom_assoc
#print axioms selectedV637LiftCore
#print axioms selectedV637Lift
#print axioms selectedV637Localization_comp_lift
#print axioms selectedV637Lift_comp_localization
#print axioms SelectedV637StrictIsomorphism
#print axioms selectedV637StrictIsomorphism
end
end KUOS.Architecture.QiC60SharedEdgeV637
