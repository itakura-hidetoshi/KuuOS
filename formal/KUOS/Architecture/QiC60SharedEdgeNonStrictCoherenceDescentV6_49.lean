import KUOS.Architecture.QiC60SharedEdgeNonStrictHorizontalDescentV6_48
import Mathlib.CategoryTheory.Bicategory.FunctorBicategory.Pseudo

/-!
Qi v6.49 R1 candidate: non-strict intrinsic unitors and associator for genuine
compatible local strong transformations. Their legs are the actual mathlib
modification isomorphisms. Prove dependent coordinate compatibility,
localization of both directions, all remaining whiskering coherences,
pentagon and triangle. No new quotient, weak bilimit, bundled bicategory
equivalence or strictification claim.
-/
namespace KUOS.Architecture.QiC60SharedEdgeV649
open CategoryTheory Bicategory
open Kuu.F112.Physical
open KUOS.Architecture.QiC60SharedEdgeV622
open KUOS.Architecture.QiC60SharedEdgeV623
open KUOS.Architecture.QiC60SharedEdgeV626
open KUOS.Architecture.QiC60SharedEdgeV627
open KUOS.Architecture.QiC60SharedEdgeV645
open KUOS.Architecture.QiC60SharedEdgeV647
open KUOS.Architecture.QiC60SharedEdgeV648
open scoped Pseudofunctor.StrongTrans
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 8192
set_option maxHeartbeats 16000000
noncomputable section
universe u v w

/-- The two directions of each genuine native unitor respect dependent
overlap equality, without identifying distinct native boundaries. -/
theorem selectedV649LeftCells_heq {q : SelectedV623Flag} {a b : Fin 9}
    {X X' : SelectedV623Local q a b} (hx : X = X') :
    HEq (nativeV622IsoOf (.leftUnit X.term)).hom
        (nativeV622IsoOf (.leftUnit X'.term)).hom ∧
      HEq (nativeV622IsoOf (.leftUnit X.term)).inv
        (nativeV622IsoOf (.leftUnit X'.term)).inv := by
  subst X'
  exact ⟨HEq.rfl, HEq.rfl⟩

theorem selectedV649RightCells_heq {q : SelectedV623Flag} {a b : Fin 9}
    {X X' : SelectedV623Local q a b} (hx : X = X') :
    HEq (nativeV622IsoOf (.rightUnit X.term)).hom
        (nativeV622IsoOf (.rightUnit X'.term)).hom ∧
      HEq (nativeV622IsoOf (.rightUnit X.term)).inv
        (nativeV622IsoOf (.rightUnit X'.term)).inv := by
  subst X'
  exact ⟨HEq.rfl, HEq.rfl⟩

/-- All three actual associator inputs must agree on the overlap. -/
theorem selectedV649AssocCells_heq {q : SelectedV623Flag} {a b c d : Fin 9}
    {X X' : SelectedV623Local q a b} {Y Y' : SelectedV623Local q b c}
    {Z Z' : SelectedV623Local q c d}
    (hx : X = X') (hy : Y = Y') (hz : Z = Z') :
    HEq (nativeV622IsoOf (.associator X.term Y.term Z.term)).hom
        (nativeV622IsoOf (.associator X'.term Y'.term Z'.term)).hom ∧
      HEq (nativeV622IsoOf (.associator X.term Y.term Z.term)).inv
        (nativeV622IsoOf (.associator X'.term Y'.term Z'.term)).inv := by
  subst X'
  subst Y'
  subst Z'
  exact ⟨HEq.rfl, HEq.rfl⟩

section Descent
variable {B : Type u} [Bicategory.{w,v} B]
variable {F G H I J : Pseudofunctor B SelectedV626GlobalObject}

/-- The actual local left unitor; both directions are genuine site
modifications, with native coordinate compatibility and inverse laws. -/
def selectedV649Left (T : SelectedV645Family F G) : selectedV648Comp (selectedV648Id F) T ≅ T where
  hom := {
    leg s := (Pseudofunctor.StrongTrans.leftUnitor (T.leg s)).hom.as
    app_compat := by
      intro s t h a q
      exact (selectedV649LeftCells_heq (q := q.val) (a := (F.obj a).index)
        (b := (G.obj a).index) (congrFun (T.app_compat h a) q)).1 }
  inv := {
    leg s := (Pseudofunctor.StrongTrans.leftUnitor (T.leg s)).inv.as
    app_compat := by
      intro s t h a q
      exact (selectedV649LeftCells_heq (q := q.val) (a := (F.obj a).index)
        (b := (G.obj a).index) (congrFun (T.app_compat h a) q)).2 }
  hom_inv_id := by
    apply selectedV647Hom_ext
    intro s
    apply Pseudofunctor.StrongTrans.Modification.ext
    funext a
    exact (Bicategory.leftUnitor ((T.leg s).app a)).hom_inv_id
  inv_hom_id := by
    apply selectedV647Hom_ext
    intro s
    apply Pseudofunctor.StrongTrans.Modification.ext
    funext a
    exact (Bicategory.leftUnitor ((T.leg s).app a)).inv_hom_id

/-- The actual local right unitor; both directions are genuine site
modifications, with native coordinate compatibility and inverse laws. -/
def selectedV649Right (T : SelectedV645Family F G) : selectedV648Comp T (selectedV648Id G) ≅ T where
  hom := {
    leg s := (Pseudofunctor.StrongTrans.rightUnitor (T.leg s)).hom.as
    app_compat := by
      intro s t h a q
      exact (selectedV649RightCells_heq (q := q.val) (a := (F.obj a).index)
        (b := (G.obj a).index) (congrFun (T.app_compat h a) q)).1 }
  inv := {
    leg s := (Pseudofunctor.StrongTrans.rightUnitor (T.leg s)).inv.as
    app_compat := by
      intro s t h a q
      exact (selectedV649RightCells_heq (q := q.val) (a := (F.obj a).index)
        (b := (G.obj a).index) (congrFun (T.app_compat h a) q)).2 }
  hom_inv_id := by
    apply selectedV647Hom_ext
    intro s
    apply Pseudofunctor.StrongTrans.Modification.ext
    funext a
    exact (Bicategory.rightUnitor ((T.leg s).app a)).hom_inv_id
  inv_hom_id := by
    apply selectedV647Hom_ext
    intro s
    apply Pseudofunctor.StrongTrans.Modification.ext
    funext a
    exact (Bicategory.rightUnitor ((T.leg s).app a)).inv_hom_id

/-- The actual local associator, not transported as a chosen global
isomorphism. Every site carries the mathlib associator modification. -/
def selectedV649Assoc (T : SelectedV645Family F G) (U : SelectedV645Family G H)
    (V : SelectedV645Family H I) :
    selectedV648Comp (selectedV648Comp T U) V ≅
      selectedV648Comp T (selectedV648Comp U V) where
  hom := {
    leg s := (Pseudofunctor.StrongTrans.associator (T.leg s) (U.leg s) (V.leg s)).hom.as
    app_compat := by
      intro s t h a q
      exact (selectedV649AssocCells_heq (q := q.val) (a := (F.obj a).index)
        (b := (G.obj a).index) (c := (H.obj a).index) (d := (I.obj a).index)
        (congrFun (T.app_compat h a) q) (congrFun (U.app_compat h a) q)
        (congrFun (V.app_compat h a) q)).1 }
  inv := {
    leg s := (Pseudofunctor.StrongTrans.associator (T.leg s) (U.leg s) (V.leg s)).inv.as
    app_compat := by
      intro s t h a q
      exact (selectedV649AssocCells_heq (q := q.val) (a := (F.obj a).index)
        (b := (G.obj a).index) (c := (H.obj a).index) (d := (I.obj a).index)
        (congrFun (T.app_compat h a) q) (congrFun (U.app_compat h a) q)
        (congrFun (V.app_compat h a) q)).2 }
  hom_inv_id := by
    apply selectedV647Hom_ext
    intro s
    apply Pseudofunctor.StrongTrans.Modification.ext
    funext a
    exact (Bicategory.associator ((T.leg s).app a) ((U.leg s).app a)
      ((V.leg s).app a)).hom_inv_id
  inv_hom_id := by
    apply selectedV647Hom_ext
    intro s
    apply Pseudofunctor.StrongTrans.Modification.ext
    funext a
    exact (Bicategory.associator ((T.leg s).app a) ((U.leg s).app a)
      ((V.leg s).app a)).inv_hom_id

/-- Explicit family-boundary equalities used to compare dependent cells. -/
theorem selectedV649LeftBoundary
    (eta : Pseudofunctor.StrongTrans F G) :
    selectedV645ConeOf (Pseudofunctor.StrongTrans.vcomp
      (Pseudofunctor.StrongTrans.id F) eta) =
      selectedV648Comp (selectedV648Id F) (selectedV645ConeOf eta) := by
  exact (selectedV648ConeOf_comp (Pseudofunctor.StrongTrans.id F) eta).trans
    (congrArg (fun X : SelectedV645Family F F =>
      selectedV648Comp X (selectedV645ConeOf eta)) (selectedV648ConeOf_id F))

theorem selectedV649RightBoundary
    (eta : Pseudofunctor.StrongTrans F G) :
    selectedV645ConeOf (Pseudofunctor.StrongTrans.vcomp eta
      (Pseudofunctor.StrongTrans.id G)) =
      selectedV648Comp (selectedV645ConeOf eta) (selectedV648Id G) := by
  exact (selectedV648ConeOf_comp eta (Pseudofunctor.StrongTrans.id G)).trans
    (congrArg (fun X : SelectedV645Family G G =>
      selectedV648Comp (selectedV645ConeOf eta) X) (selectedV648ConeOf_id G))

theorem selectedV649AssocLeftBoundary
    (eta : Pseudofunctor.StrongTrans F G)
    (theta : Pseudofunctor.StrongTrans G H)
    (iota : Pseudofunctor.StrongTrans H I) :
    selectedV645ConeOf (Pseudofunctor.StrongTrans.vcomp
      (Pseudofunctor.StrongTrans.vcomp eta theta) iota) =
      selectedV648Comp (selectedV648Comp (selectedV645ConeOf eta)
        (selectedV645ConeOf theta)) (selectedV645ConeOf iota) := by
  exact (selectedV648ConeOf_comp (Pseudofunctor.StrongTrans.vcomp eta theta) iota).trans
    (congrArg (fun X : SelectedV645Family F H =>
      selectedV648Comp X (selectedV645ConeOf iota)) (selectedV648ConeOf_comp eta theta))

theorem selectedV649AssocRightBoundary
    (eta : Pseudofunctor.StrongTrans F G)
    (theta : Pseudofunctor.StrongTrans G H)
    (iota : Pseudofunctor.StrongTrans H I) :
    selectedV645ConeOf (Pseudofunctor.StrongTrans.vcomp eta
      (Pseudofunctor.StrongTrans.vcomp theta iota)) =
      selectedV648Comp (selectedV645ConeOf eta) (selectedV648Comp
        (selectedV645ConeOf theta) (selectedV645ConeOf iota)) := by
  exact (selectedV648ConeOf_comp eta (Pseudofunctor.StrongTrans.vcomp theta iota)).trans
    (congrArg (fun X : SelectedV645Family G I =>
      selectedV648Comp (selectedV645ConeOf eta) X) (selectedV648ConeOf_comp theta iota))

/-- Localization preserves both directions of each genuine coherence
isomorphism with the required source and target transports supplied. -/
theorem selectedV649Localize_left_hom
    (eta : Pseudofunctor.StrongTrans F G) :
    HEq (selectedV647LocalizeHom (Pseudofunctor.StrongTrans.leftUnitor eta).hom)
      (selectedV649Left (selectedV645ConeOf eta)).hom := by
  apply selectedV648Hom_heq
  · exact selectedV649LeftBoundary eta
  · rfl
  · intro s a q
    rfl

theorem selectedV649Localize_left_inv
    (eta : Pseudofunctor.StrongTrans F G) :
    HEq (selectedV647LocalizeHom (Pseudofunctor.StrongTrans.leftUnitor eta).inv)
      (selectedV649Left (selectedV645ConeOf eta)).inv := by
  apply selectedV648Hom_heq
  · rfl
  · exact selectedV649LeftBoundary eta
  · intro s a q
    rfl

theorem selectedV649Localize_right_hom
    (eta : Pseudofunctor.StrongTrans F G) :
    HEq (selectedV647LocalizeHom (Pseudofunctor.StrongTrans.rightUnitor eta).hom)
      (selectedV649Right (selectedV645ConeOf eta)).hom := by
  apply selectedV648Hom_heq
  · exact selectedV649RightBoundary eta
  · rfl
  · intro s a q
    rfl

theorem selectedV649Localize_right_inv
    (eta : Pseudofunctor.StrongTrans F G) :
    HEq (selectedV647LocalizeHom (Pseudofunctor.StrongTrans.rightUnitor eta).inv)
      (selectedV649Right (selectedV645ConeOf eta)).inv := by
  apply selectedV648Hom_heq
  · rfl
  · exact selectedV649RightBoundary eta
  · intro s a q
    rfl

theorem selectedV649Localize_assoc_hom
    (eta : Pseudofunctor.StrongTrans F G)
    (theta : Pseudofunctor.StrongTrans G H)
    (iota : Pseudofunctor.StrongTrans H I) :
    HEq (selectedV647LocalizeHom (Pseudofunctor.StrongTrans.associator eta theta iota).hom)
      (selectedV649Assoc (selectedV645ConeOf eta) (selectedV645ConeOf theta)
        (selectedV645ConeOf iota)).hom := by
  apply selectedV648Hom_heq
  · exact selectedV649AssocLeftBoundary eta theta iota
  · exact selectedV649AssocRightBoundary eta theta iota
  · intro s a q
    rfl

theorem selectedV649Localize_assoc_inv
    (eta : Pseudofunctor.StrongTrans F G)
    (theta : Pseudofunctor.StrongTrans G H)
    (iota : Pseudofunctor.StrongTrans H I) :
    HEq (selectedV647LocalizeHom (Pseudofunctor.StrongTrans.associator eta theta iota).inv)
      (selectedV649Assoc (selectedV645ConeOf eta) (selectedV645ConeOf theta)
        (selectedV645ConeOf iota)).inv := by
  apply selectedV648Hom_heq
  · exact selectedV649AssocRightBoundary eta theta iota
  · exact selectedV649AssocLeftBoundary eta theta iota
  · intro s a q
    rfl

/-- The five remaining whiskering coherence laws are evaluated at
each actual site and each source object, not imposed as axioms. -/
theorem selectedV649Id_whiskerLeft {T U : SelectedV645Family F G}
    (m : SelectedV647Hom T U) :
    selectedV648WhiskerLeft (selectedV648Id F) m =
      selectedV647Comp (selectedV649Left T).hom
        (selectedV647Comp m (selectedV649Left U).inv) := by
  apply selectedV647Hom_ext
  intro s
  apply Pseudofunctor.StrongTrans.Modification.ext
  funext a
  exact Bicategory.id_whiskerLeft ((m.leg s).app a)

theorem selectedV649WhiskerRight_id {T U : SelectedV645Family F G}
    (m : SelectedV647Hom T U) :
    selectedV648WhiskerRight m (selectedV648Id G) =
      selectedV647Comp (selectedV649Right T).hom
        (selectedV647Comp m (selectedV649Right U).inv) := by
  apply selectedV647Hom_ext
  intro s
  apply Pseudofunctor.StrongTrans.Modification.ext
  funext a
  exact Bicategory.whiskerRight_id ((m.leg s).app a)

theorem selectedV649Comp_whiskerLeft (T : SelectedV645Family F G)
    (U : SelectedV645Family G H) {V V' : SelectedV645Family H I}
    (m : SelectedV647Hom V V') :
    selectedV648WhiskerLeft (selectedV648Comp T U) m =
      selectedV647Comp (selectedV649Assoc T U V).hom
        (selectedV647Comp (selectedV648WhiskerLeft T (selectedV648WhiskerLeft U m))
          (selectedV649Assoc T U V').inv) := by
  apply selectedV647Hom_ext
  intro s
  apply Pseudofunctor.StrongTrans.Modification.ext
  funext a
  exact Bicategory.comp_whiskerLeft ((T.leg s).app a) ((U.leg s).app a)
    ((m.leg s).app a)

theorem selectedV649WhiskerRight_comp {T T' : SelectedV645Family F G}
    (m : SelectedV647Hom T T') (U : SelectedV645Family G H)
    (V : SelectedV645Family H I) :
    selectedV648WhiskerRight m (selectedV648Comp U V) =
      selectedV647Comp (selectedV649Assoc T U V).inv
        (selectedV647Comp (selectedV648WhiskerRight (selectedV648WhiskerRight m U) V)
          (selectedV649Assoc T' U V).hom) := by
  apply selectedV647Hom_ext
  intro s
  apply Pseudofunctor.StrongTrans.Modification.ext
  funext a
  exact Bicategory.whiskerRight_comp ((m.leg s).app a) ((U.leg s).app a)
    ((V.leg s).app a)

theorem selectedV649Whisker_assoc (T : SelectedV645Family F G)
    {U U' : SelectedV645Family G H} (m : SelectedV647Hom U U')
    (V : SelectedV645Family H I) :
    selectedV648WhiskerRight (selectedV648WhiskerLeft T m) V =
      selectedV647Comp (selectedV649Assoc T U V).hom
        (selectedV647Comp (selectedV648WhiskerLeft T (selectedV648WhiskerRight m V))
          (selectedV649Assoc T U' V).inv) := by
  apply selectedV647Hom_ext
  intro s
  apply Pseudofunctor.StrongTrans.Modification.ext
  funext a
  exact Bicategory.whisker_assoc ((T.leg s).app a) ((m.leg s).app a)
    ((V.leg s).app a)

/-- Actual pentagon on four arbitrary compatible local transformations. -/
theorem selectedV649Pentagon (T : SelectedV645Family F G)
    (U : SelectedV645Family G H) (V : SelectedV645Family H I)
    (W : SelectedV645Family I J) :
    selectedV647Comp (selectedV648WhiskerRight (selectedV649Assoc T U V).hom W)
      (selectedV647Comp (selectedV649Assoc T (selectedV648Comp U V) W).hom
        (selectedV648WhiskerLeft T (selectedV649Assoc U V W).hom)) =
      selectedV647Comp (selectedV649Assoc (selectedV648Comp T U) V W).hom
        (selectedV649Assoc T U (selectedV648Comp V W)).hom := by
  apply selectedV647Hom_ext
  intro s
  apply Pseudofunctor.StrongTrans.Modification.ext
  funext a
  exact Bicategory.pentagon ((T.leg s).app a) ((U.leg s).app a)
    ((V.leg s).app a) ((W.leg s).app a)

/-- Actual triangle on two arbitrary compatible local transformations. -/
theorem selectedV649Triangle (T : SelectedV645Family F G)
    (U : SelectedV645Family G H) :
    selectedV647Comp (selectedV649Assoc T (selectedV648Id G) U).hom
      (selectedV648WhiskerLeft T (selectedV649Left U).hom) =
      selectedV648WhiskerRight (selectedV649Right T).hom U := by
  apply selectedV647Hom_ext
  intro s
  apply Pseudofunctor.StrongTrans.Modification.ext
  funext a
  exact Bicategory.triangle ((T.leg s).app a) ((U.leg s).app a)

end Descent
#print axioms selectedV649LeftCells_heq
#print axioms selectedV649RightCells_heq
#print axioms selectedV649AssocCells_heq
#print axioms selectedV649Left
#print axioms selectedV649Right
#print axioms selectedV649Assoc
#print axioms selectedV649LeftBoundary
#print axioms selectedV649RightBoundary
#print axioms selectedV649AssocLeftBoundary
#print axioms selectedV649AssocRightBoundary
#print axioms selectedV649Localize_left_hom
#print axioms selectedV649Localize_left_inv
#print axioms selectedV649Localize_right_hom
#print axioms selectedV649Localize_right_inv
#print axioms selectedV649Localize_assoc_hom
#print axioms selectedV649Localize_assoc_inv
#print axioms selectedV649Id_whiskerLeft
#print axioms selectedV649WhiskerRight_id
#print axioms selectedV649Comp_whiskerLeft
#print axioms selectedV649WhiskerRight_comp
#print axioms selectedV649Whisker_assoc
#print axioms selectedV649Pentagon
#print axioms selectedV649Triangle
end
end KUOS.Architecture.QiC60SharedEdgeV649
