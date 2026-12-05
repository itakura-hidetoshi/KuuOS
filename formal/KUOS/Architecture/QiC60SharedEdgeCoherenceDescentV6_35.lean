import KUOS.Architecture.QiC60SharedEdgeHorizontalDescentV6_34

/-!
Qi v6.35 R1 candidate: intrinsic unitors and associator for genuine
compatible local strong transformations. Their legs are the actual mathlib
modification isomorphisms. Prove dependent coordinate compatibility,
localization of both directions, all remaining whiskering coherences,
pentagon and triangle. No new quotient, weak bilimit, bundled bicategory
equivalence or strictification claim.
-/
namespace KUOS.Architecture.QiC60SharedEdgeV635
open CategoryTheory Bicategory
open Kuu.F112.Physical
open KUOS.Architecture.QiC60SharedEdgeV622
open KUOS.Architecture.QiC60SharedEdgeV623
open KUOS.Architecture.QiC60SharedEdgeV626
open KUOS.Architecture.QiC60SharedEdgeV627
open KUOS.Architecture.QiC60SharedEdgeV631
open KUOS.Architecture.QiC60SharedEdgeV633
open KUOS.Architecture.QiC60SharedEdgeV634
open scoped Pseudofunctor.StrongTrans
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 8192
set_option maxHeartbeats 16000000
noncomputable section
universe u v w

/-- The two directions of each genuine native unitor respect dependent
overlap equality, without identifying distinct native boundaries. -/
theorem selectedV635LeftCells_heq {q : SelectedV623Flag} {a b : Fin 9}
    {X X' : SelectedV623Local q a b} (hx : X = X') :
    HEq (nativeV622IsoOf (.leftUnit X.term)).hom
        (nativeV622IsoOf (.leftUnit X'.term)).hom ∧
      HEq (nativeV622IsoOf (.leftUnit X.term)).inv
        (nativeV622IsoOf (.leftUnit X'.term)).inv := by
  subst X'
  exact ⟨HEq.rfl, HEq.rfl⟩

theorem selectedV635RightCells_heq {q : SelectedV623Flag} {a b : Fin 9}
    {X X' : SelectedV623Local q a b} (hx : X = X') :
    HEq (nativeV622IsoOf (.rightUnit X.term)).hom
        (nativeV622IsoOf (.rightUnit X'.term)).hom ∧
      HEq (nativeV622IsoOf (.rightUnit X.term)).inv
        (nativeV622IsoOf (.rightUnit X'.term)).inv := by
  subst X'
  exact ⟨HEq.rfl, HEq.rfl⟩

/-- All three actual associator inputs must agree on the overlap. -/
theorem selectedV635AssocCells_heq {q : SelectedV623Flag} {a b c d : Fin 9}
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
variable {F G H I J : StrictPseudofunctor B SelectedV626GlobalObject}

/-- The actual local left unitor; both directions are genuine site
modifications, with native coordinate compatibility and inverse laws. -/
def selectedV635Left (T : SelectedV631Family F G) : selectedV634Comp (selectedV634Id F) T ≅ T where
  hom := {
    leg s := (Pseudofunctor.StrongTrans.leftUnitor (T.leg s)).hom.as
    app_compat := by
      intro s t h a q
      exact (selectedV635LeftCells_heq (q := q.val) (a := (F.obj a).index)
        (b := (G.obj a).index) (congrFun (T.app_compat h a) q)).1 }
  inv := {
    leg s := (Pseudofunctor.StrongTrans.leftUnitor (T.leg s)).inv.as
    app_compat := by
      intro s t h a q
      exact (selectedV635LeftCells_heq (q := q.val) (a := (F.obj a).index)
        (b := (G.obj a).index) (congrFun (T.app_compat h a) q)).2 }
  hom_inv_id := by
    apply selectedV633Hom_ext
    intro s
    apply Pseudofunctor.StrongTrans.Modification.ext
    funext a
    exact (Bicategory.leftUnitor ((T.leg s).app a)).hom_inv_id
  inv_hom_id := by
    apply selectedV633Hom_ext
    intro s
    apply Pseudofunctor.StrongTrans.Modification.ext
    funext a
    exact (Bicategory.leftUnitor ((T.leg s).app a)).inv_hom_id

/-- The actual local right unitor; both directions are genuine site
modifications, with native coordinate compatibility and inverse laws. -/
def selectedV635Right (T : SelectedV631Family F G) : selectedV634Comp T (selectedV634Id G) ≅ T where
  hom := {
    leg s := (Pseudofunctor.StrongTrans.rightUnitor (T.leg s)).hom.as
    app_compat := by
      intro s t h a q
      exact (selectedV635RightCells_heq (q := q.val) (a := (F.obj a).index)
        (b := (G.obj a).index) (congrFun (T.app_compat h a) q)).1 }
  inv := {
    leg s := (Pseudofunctor.StrongTrans.rightUnitor (T.leg s)).inv.as
    app_compat := by
      intro s t h a q
      exact (selectedV635RightCells_heq (q := q.val) (a := (F.obj a).index)
        (b := (G.obj a).index) (congrFun (T.app_compat h a) q)).2 }
  hom_inv_id := by
    apply selectedV633Hom_ext
    intro s
    apply Pseudofunctor.StrongTrans.Modification.ext
    funext a
    exact (Bicategory.rightUnitor ((T.leg s).app a)).hom_inv_id
  inv_hom_id := by
    apply selectedV633Hom_ext
    intro s
    apply Pseudofunctor.StrongTrans.Modification.ext
    funext a
    exact (Bicategory.rightUnitor ((T.leg s).app a)).inv_hom_id

/-- The actual local associator, not transported as a chosen global
isomorphism. Every site carries the mathlib associator modification. -/
def selectedV635Assoc (T : SelectedV631Family F G) (U : SelectedV631Family G H)
    (V : SelectedV631Family H I) :
    selectedV634Comp (selectedV634Comp T U) V ≅
      selectedV634Comp T (selectedV634Comp U V) where
  hom := {
    leg s := (Pseudofunctor.StrongTrans.associator (T.leg s) (U.leg s) (V.leg s)).hom.as
    app_compat := by
      intro s t h a q
      exact (selectedV635AssocCells_heq (q := q.val) (a := (F.obj a).index)
        (b := (G.obj a).index) (c := (H.obj a).index) (d := (I.obj a).index)
        (congrFun (T.app_compat h a) q) (congrFun (U.app_compat h a) q)
        (congrFun (V.app_compat h a) q)).1 }
  inv := {
    leg s := (Pseudofunctor.StrongTrans.associator (T.leg s) (U.leg s) (V.leg s)).inv.as
    app_compat := by
      intro s t h a q
      exact (selectedV635AssocCells_heq (q := q.val) (a := (F.obj a).index)
        (b := (G.obj a).index) (c := (H.obj a).index) (d := (I.obj a).index)
        (congrFun (T.app_compat h a) q) (congrFun (U.app_compat h a) q)
        (congrFun (V.app_compat h a) q)).2 }
  hom_inv_id := by
    apply selectedV633Hom_ext
    intro s
    apply Pseudofunctor.StrongTrans.Modification.ext
    funext a
    exact (Bicategory.associator ((T.leg s).app a) ((U.leg s).app a)
      ((V.leg s).app a)).hom_inv_id
  inv_hom_id := by
    apply selectedV633Hom_ext
    intro s
    apply Pseudofunctor.StrongTrans.Modification.ext
    funext a
    exact (Bicategory.associator ((T.leg s).app a) ((U.leg s).app a)
      ((V.leg s).app a)).inv_hom_id

/-- Explicit family-boundary equalities used to compare dependent cells. -/
theorem selectedV635LeftBoundary
    (eta : Pseudofunctor.StrongTrans F.toPseudofunctor G.toPseudofunctor) :
    selectedV631ConeOf (Pseudofunctor.StrongTrans.vcomp
      (Pseudofunctor.StrongTrans.id F.toPseudofunctor) eta) =
      selectedV634Comp (selectedV634Id F) (selectedV631ConeOf eta) := by
  exact (selectedV634ConeOf_comp (Pseudofunctor.StrongTrans.id F.toPseudofunctor) eta).trans
    (congrArg (fun X : SelectedV631Family F F =>
      selectedV634Comp X (selectedV631ConeOf eta)) (selectedV634ConeOf_id F))

theorem selectedV635RightBoundary
    (eta : Pseudofunctor.StrongTrans F.toPseudofunctor G.toPseudofunctor) :
    selectedV631ConeOf (Pseudofunctor.StrongTrans.vcomp eta
      (Pseudofunctor.StrongTrans.id G.toPseudofunctor)) =
      selectedV634Comp (selectedV631ConeOf eta) (selectedV634Id G) := by
  exact (selectedV634ConeOf_comp eta (Pseudofunctor.StrongTrans.id G.toPseudofunctor)).trans
    (congrArg (fun X : SelectedV631Family G G =>
      selectedV634Comp (selectedV631ConeOf eta) X) (selectedV634ConeOf_id G))

theorem selectedV635AssocLeftBoundary
    (eta : Pseudofunctor.StrongTrans F.toPseudofunctor G.toPseudofunctor)
    (theta : Pseudofunctor.StrongTrans G.toPseudofunctor H.toPseudofunctor)
    (iota : Pseudofunctor.StrongTrans H.toPseudofunctor I.toPseudofunctor) :
    selectedV631ConeOf (Pseudofunctor.StrongTrans.vcomp
      (Pseudofunctor.StrongTrans.vcomp eta theta) iota) =
      selectedV634Comp (selectedV634Comp (selectedV631ConeOf eta)
        (selectedV631ConeOf theta)) (selectedV631ConeOf iota) := by
  exact (selectedV634ConeOf_comp (Pseudofunctor.StrongTrans.vcomp eta theta) iota).trans
    (congrArg (fun X : SelectedV631Family F H =>
      selectedV634Comp X (selectedV631ConeOf iota)) (selectedV634ConeOf_comp eta theta))

theorem selectedV635AssocRightBoundary
    (eta : Pseudofunctor.StrongTrans F.toPseudofunctor G.toPseudofunctor)
    (theta : Pseudofunctor.StrongTrans G.toPseudofunctor H.toPseudofunctor)
    (iota : Pseudofunctor.StrongTrans H.toPseudofunctor I.toPseudofunctor) :
    selectedV631ConeOf (Pseudofunctor.StrongTrans.vcomp eta
      (Pseudofunctor.StrongTrans.vcomp theta iota)) =
      selectedV634Comp (selectedV631ConeOf eta) (selectedV634Comp
        (selectedV631ConeOf theta) (selectedV631ConeOf iota)) := by
  exact (selectedV634ConeOf_comp eta (Pseudofunctor.StrongTrans.vcomp theta iota)).trans
    (congrArg (fun X : SelectedV631Family G I =>
      selectedV634Comp (selectedV631ConeOf eta) X) (selectedV634ConeOf_comp theta iota))

/-- Localization preserves both directions of each genuine coherence
isomorphism with the required source and target transports supplied. -/
theorem selectedV635Localize_left_hom
    (eta : Pseudofunctor.StrongTrans F.toPseudofunctor G.toPseudofunctor) :
    HEq (selectedV633LocalizeHom (Pseudofunctor.StrongTrans.leftUnitor eta).hom)
      (selectedV635Left (selectedV631ConeOf eta)).hom := by
  apply selectedV634Hom_heq
  · exact selectedV635LeftBoundary eta
  · rfl
  · intro s a q
    rfl

theorem selectedV635Localize_left_inv
    (eta : Pseudofunctor.StrongTrans F.toPseudofunctor G.toPseudofunctor) :
    HEq (selectedV633LocalizeHom (Pseudofunctor.StrongTrans.leftUnitor eta).inv)
      (selectedV635Left (selectedV631ConeOf eta)).inv := by
  apply selectedV634Hom_heq
  · rfl
  · exact selectedV635LeftBoundary eta
  · intro s a q
    rfl

theorem selectedV635Localize_right_hom
    (eta : Pseudofunctor.StrongTrans F.toPseudofunctor G.toPseudofunctor) :
    HEq (selectedV633LocalizeHom (Pseudofunctor.StrongTrans.rightUnitor eta).hom)
      (selectedV635Right (selectedV631ConeOf eta)).hom := by
  apply selectedV634Hom_heq
  · exact selectedV635RightBoundary eta
  · rfl
  · intro s a q
    rfl

theorem selectedV635Localize_right_inv
    (eta : Pseudofunctor.StrongTrans F.toPseudofunctor G.toPseudofunctor) :
    HEq (selectedV633LocalizeHom (Pseudofunctor.StrongTrans.rightUnitor eta).inv)
      (selectedV635Right (selectedV631ConeOf eta)).inv := by
  apply selectedV634Hom_heq
  · rfl
  · exact selectedV635RightBoundary eta
  · intro s a q
    rfl

theorem selectedV635Localize_assoc_hom
    (eta : Pseudofunctor.StrongTrans F.toPseudofunctor G.toPseudofunctor)
    (theta : Pseudofunctor.StrongTrans G.toPseudofunctor H.toPseudofunctor)
    (iota : Pseudofunctor.StrongTrans H.toPseudofunctor I.toPseudofunctor) :
    HEq (selectedV633LocalizeHom (Pseudofunctor.StrongTrans.associator eta theta iota).hom)
      (selectedV635Assoc (selectedV631ConeOf eta) (selectedV631ConeOf theta)
        (selectedV631ConeOf iota)).hom := by
  apply selectedV634Hom_heq
  · exact selectedV635AssocLeftBoundary eta theta iota
  · exact selectedV635AssocRightBoundary eta theta iota
  · intro s a q
    rfl

theorem selectedV635Localize_assoc_inv
    (eta : Pseudofunctor.StrongTrans F.toPseudofunctor G.toPseudofunctor)
    (theta : Pseudofunctor.StrongTrans G.toPseudofunctor H.toPseudofunctor)
    (iota : Pseudofunctor.StrongTrans H.toPseudofunctor I.toPseudofunctor) :
    HEq (selectedV633LocalizeHom (Pseudofunctor.StrongTrans.associator eta theta iota).inv)
      (selectedV635Assoc (selectedV631ConeOf eta) (selectedV631ConeOf theta)
        (selectedV631ConeOf iota)).inv := by
  apply selectedV634Hom_heq
  · exact selectedV635AssocRightBoundary eta theta iota
  · exact selectedV635AssocLeftBoundary eta theta iota
  · intro s a q
    rfl

/-- The five remaining whiskering coherence laws are evaluated at
each actual site and each source object, not imposed as axioms. -/
theorem selectedV635Id_whiskerLeft {T U : SelectedV631Family F G}
    (m : SelectedV633Hom T U) :
    selectedV634WhiskerLeft (selectedV634Id F) m =
      selectedV633Comp (selectedV635Left T).hom
        (selectedV633Comp m (selectedV635Left U).inv) := by
  apply selectedV633Hom_ext
  intro s
  apply Pseudofunctor.StrongTrans.Modification.ext
  funext a
  exact Bicategory.id_whiskerLeft ((m.leg s).app a)

theorem selectedV635WhiskerRight_id {T U : SelectedV631Family F G}
    (m : SelectedV633Hom T U) :
    selectedV634WhiskerRight m (selectedV634Id G) =
      selectedV633Comp (selectedV635Right T).hom
        (selectedV633Comp m (selectedV635Right U).inv) := by
  apply selectedV633Hom_ext
  intro s
  apply Pseudofunctor.StrongTrans.Modification.ext
  funext a
  exact Bicategory.whiskerRight_id ((m.leg s).app a)

theorem selectedV635Comp_whiskerLeft (T : SelectedV631Family F G)
    (U : SelectedV631Family G H) {V V' : SelectedV631Family H I}
    (m : SelectedV633Hom V V') :
    selectedV634WhiskerLeft (selectedV634Comp T U) m =
      selectedV633Comp (selectedV635Assoc T U V).hom
        (selectedV633Comp (selectedV634WhiskerLeft T (selectedV634WhiskerLeft U m))
          (selectedV635Assoc T U V').inv) := by
  apply selectedV633Hom_ext
  intro s
  apply Pseudofunctor.StrongTrans.Modification.ext
  funext a
  exact Bicategory.comp_whiskerLeft ((T.leg s).app a) ((U.leg s).app a)
    ((m.leg s).app a)

theorem selectedV635WhiskerRight_comp {T T' : SelectedV631Family F G}
    (m : SelectedV633Hom T T') (U : SelectedV631Family G H)
    (V : SelectedV631Family H I) :
    selectedV634WhiskerRight m (selectedV634Comp U V) =
      selectedV633Comp (selectedV635Assoc T U V).inv
        (selectedV633Comp (selectedV634WhiskerRight (selectedV634WhiskerRight m U) V)
          (selectedV635Assoc T' U V).hom) := by
  apply selectedV633Hom_ext
  intro s
  apply Pseudofunctor.StrongTrans.Modification.ext
  funext a
  exact Bicategory.whiskerRight_comp ((m.leg s).app a) ((U.leg s).app a)
    ((V.leg s).app a)

theorem selectedV635Whisker_assoc (T : SelectedV631Family F G)
    {U U' : SelectedV631Family G H} (m : SelectedV633Hom U U')
    (V : SelectedV631Family H I) :
    selectedV634WhiskerRight (selectedV634WhiskerLeft T m) V =
      selectedV633Comp (selectedV635Assoc T U V).hom
        (selectedV633Comp (selectedV634WhiskerLeft T (selectedV634WhiskerRight m V))
          (selectedV635Assoc T U' V).inv) := by
  apply selectedV633Hom_ext
  intro s
  apply Pseudofunctor.StrongTrans.Modification.ext
  funext a
  exact Bicategory.whisker_assoc ((T.leg s).app a) ((m.leg s).app a)
    ((V.leg s).app a)

/-- Actual pentagon on four arbitrary compatible local transformations. -/
theorem selectedV635Pentagon (T : SelectedV631Family F G)
    (U : SelectedV631Family G H) (V : SelectedV631Family H I)
    (W : SelectedV631Family I J) :
    selectedV633Comp (selectedV634WhiskerRight (selectedV635Assoc T U V).hom W)
      (selectedV633Comp (selectedV635Assoc T (selectedV634Comp U V) W).hom
        (selectedV634WhiskerLeft T (selectedV635Assoc U V W).hom)) =
      selectedV633Comp (selectedV635Assoc (selectedV634Comp T U) V W).hom
        (selectedV635Assoc T U (selectedV634Comp V W)).hom := by
  apply selectedV633Hom_ext
  intro s
  apply Pseudofunctor.StrongTrans.Modification.ext
  funext a
  exact Bicategory.pentagon ((T.leg s).app a) ((U.leg s).app a)
    ((V.leg s).app a) ((W.leg s).app a)

/-- Actual triangle on two arbitrary compatible local transformations. -/
theorem selectedV635Triangle (T : SelectedV631Family F G)
    (U : SelectedV631Family G H) :
    selectedV633Comp (selectedV635Assoc T (selectedV634Id G) U).hom
      (selectedV634WhiskerLeft T (selectedV635Left U).hom) =
      selectedV634WhiskerRight (selectedV635Right T).hom U := by
  apply selectedV633Hom_ext
  intro s
  apply Pseudofunctor.StrongTrans.Modification.ext
  funext a
  exact Bicategory.triangle ((T.leg s).app a) ((U.leg s).app a)

end Descent
#print axioms selectedV635LeftCells_heq
#print axioms selectedV635RightCells_heq
#print axioms selectedV635AssocCells_heq
#print axioms selectedV635Left
#print axioms selectedV635Right
#print axioms selectedV635Assoc
#print axioms selectedV635LeftBoundary
#print axioms selectedV635RightBoundary
#print axioms selectedV635AssocLeftBoundary
#print axioms selectedV635AssocRightBoundary
#print axioms selectedV635Localize_left_hom
#print axioms selectedV635Localize_left_inv
#print axioms selectedV635Localize_right_hom
#print axioms selectedV635Localize_right_inv
#print axioms selectedV635Localize_assoc_hom
#print axioms selectedV635Localize_assoc_inv
#print axioms selectedV635Id_whiskerLeft
#print axioms selectedV635WhiskerRight_id
#print axioms selectedV635Comp_whiskerLeft
#print axioms selectedV635WhiskerRight_comp
#print axioms selectedV635Whisker_assoc
#print axioms selectedV635Pentagon
#print axioms selectedV635Triangle
end
end KUOS.Architecture.QiC60SharedEdgeV635
