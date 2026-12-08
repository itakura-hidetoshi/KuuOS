import KUOS.Architecture.QiC60SharedEdgeNonStrictHomCategoryEquivalenceV6_47
import Mathlib.CategoryTheory.Bicategory.FunctorBicategory.Pseudo

/-!
Qi v6.48 R1 candidate: arbitrary non-strict pseudofunctor endpoints.
Actual horizontal composition and whiskering on compatible genuine C60 local Hom categories. Define operations at every
original site and prove overlap compatibility with dependent boundaries.
Localization preserves these operations. No bicategory-level equivalence,
weak bilimit, coherence of unitors/associators or strictification claim.
-/
namespace KUOS.Architecture.QiC60SharedEdgeV648
open CategoryTheory Bicategory
open Kuu.F112.Physical
open KUOS.Architecture.QiC60SharedEdgeV622
open KUOS.Architecture.QiC60SharedEdgeV623
open KUOS.Architecture.QiC60SharedEdgeV624
open KUOS.Architecture.QiC60SharedEdgeV626
open KUOS.Architecture.QiC60SharedEdgeV627
open KUOS.Architecture.QiC60SharedEdgeV631
open KUOS.Architecture.QiC60SharedEdgeV645
open KUOS.Architecture.QiC60SharedEdgeV647
open scoped Pseudofunctor.StrongTrans
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 8192
set_option maxHeartbeats 16000000
noncomputable section
universe u v w uA uC vC uD vD

/-- A parameterized functor respects dependent overlap equality only
with the parameter and both source-category boundaries identified. -/
theorem selectedV648Map_heq {A : Type uA}
    {C : Type uC} [Category.{vC} C] {D : Type uD} [Category.{vD} D]
    (Phi : A → C ⥤ D) {x x' : A} (hx : x = x')
    {Y Z Y' Z' : C} (hy : Y = Y') (hz : Z = Z')
    {m : Y ⟶ Z} {m' : Y' ⟶ Z'} (hm : HEq m m') :
    HEq ((Phi x).map m) ((Phi x').map m') := by
  subst x'
  subst Y'
  subst Z'
  have E : m = m' := eq_of_heq hm
  subst m'
  rfl

section Descent
variable {B : Type u} [Bicategory.{w,v} B]
variable {F G H : Pseudofunctor B SelectedV626GlobalObject}

/-- Projection is literally coordinate reindexing of the mathlib identity
strong transformation, including its actual naturality isomorphism. -/
theorem selectedV648Localize_id
    (F : Pseudofunctor B SelectedV626GlobalObject) (s : Site) :
    selectedV645Localize (Pseudofunctor.StrongTrans.id F) s =
      Pseudofunctor.StrongTrans.id
        (F.comp (selectedV627StrictProject s).toPseudofunctor) := by
  apply selectedV631Strong_ext
  · rfl
  · intro a b f
    rfl

/-- The actual mathlib strong transformation composition projects to
the actual local composition, with the genuine naturality cells. -/
theorem selectedV648Localize_comp
    (eta : Pseudofunctor.StrongTrans F G)
    (theta : Pseudofunctor.StrongTrans G H)
    (s : Site) :
    selectedV645Localize (Pseudofunctor.StrongTrans.vcomp eta theta) s =
      Pseudofunctor.StrongTrans.vcomp (selectedV645Localize eta s)
        (selectedV645Localize theta s) := by
  apply selectedV631Strong_ext
  · rfl
  · intro a b f
    rfl

/-- The local identity has the actual site identities as its legs. -/
def selectedV648Id (F : Pseudofunctor B SelectedV626GlobalObject) :
    SelectedV645Family F F where
  leg s := Pseudofunctor.StrongTrans.id (F.comp (selectedV627StrictProject s).toPseudofunctor)
  app_compat := by intro s t h a; rfl
  naturality_compat := by intro s t h a b f q; rfl

/-- Compatibility of the actual sitewise composition follows from
the existing exact strong transformation descent and projection law.
The leg is defined by actual site composition, not by localization. -/
def selectedV648Comp (T : SelectedV645Family F G) (U : SelectedV645Family G H) :
    SelectedV645Family F H := by
  let Z := selectedV645ConeOf
    (Pseudofunctor.StrongTrans.vcomp (selectedV645Lift T) (selectedV645Lift U))
  have hleg (s : Site) : Z.leg s =
      Pseudofunctor.StrongTrans.vcomp (T.leg s) (U.leg s) := by
    change selectedV645Localize
      (Pseudofunctor.StrongTrans.vcomp (selectedV645Lift T) (selectedV645Lift U)) s = _
    simp only [selectedV648Localize_comp, selectedV645Lift_fac]
  exact {
    leg s := Pseudofunctor.StrongTrans.vcomp (T.leg s) (U.leg s)
    app_compat := by
      intro s t h a
      simpa only [hleg] using Z.app_compat h a
    naturality_compat := by
      intro s t h a b f q
      let P (L : (x : Site) → SelectedV645Leg F H x) : Prop :=
        HEq (((L s).naturality f).hom (selectedV623Include h q))
          (((L t).naturality f).hom q)
      have E : (fun x : Site => Z.leg x) =
          (fun x : Site => Pseudofunctor.StrongTrans.vcomp (T.leg x) (U.leg x)) :=
        funext hleg
      exact Eq.mp (congrArg P E) (Z.naturality_compat h f q) }

theorem selectedV648ConeOf_id (F : Pseudofunctor B SelectedV626GlobalObject) :
    selectedV645ConeOf (Pseudofunctor.StrongTrans.id F) =
      selectedV648Id F := by
  apply selectedV645Family_ext
  exact selectedV648Localize_id F

theorem selectedV648ConeOf_comp
    (eta : Pseudofunctor.StrongTrans F G)
    (theta : Pseudofunctor.StrongTrans G H) :
    selectedV645ConeOf (Pseudofunctor.StrongTrans.vcomp eta theta) =
      selectedV648Comp (selectedV645ConeOf eta) (selectedV645ConeOf theta) := by
  apply selectedV645Family_ext
  exact selectedV648Localize_comp eta theta

/-- Genuine left whiskering of arbitrary compatible local families.
The site modification is mathlib's actual whisker, and compatibility
uses the native coordinate functor with all dependent endpoints. -/
def selectedV648WhiskerLeft (T : SelectedV645Family F G)
    {U V : SelectedV645Family G H} (m : SelectedV647Hom U V) :
    SelectedV647Hom (selectedV648Comp T U) (selectedV648Comp T V) where
  leg s := (Pseudofunctor.StrongTrans.whiskerLeft (T.leg s) ⟨m.leg s⟩).as
  app_compat := by
    intro s t h a q
    exact selectedV648Map_heq
      (fun X : SelectedV623Local q.val (F.obj a).index (G.obj a).index =>
        nativeV622Pre X.term (selectedV624Route q.val (H.obj a).index))
      (congrFun (T.app_compat h a) q)
      (congrFun (U.app_compat h a) q)
      (congrFun (V.app_compat h a) q)
      (m.app_compat h a q)

/-- Genuine right whiskering, with the right parameter and both left
modification boundaries retained. -/
def selectedV648WhiskerRight {T U : SelectedV645Family F G}
    (m : SelectedV647Hom T U) (V : SelectedV645Family G H) :
    SelectedV647Hom (selectedV648Comp T V) (selectedV648Comp U V) where
  leg s := (Pseudofunctor.StrongTrans.whiskerRight ⟨m.leg s⟩ (V.leg s)).as
  app_compat := by
    intro s t h a q
    exact selectedV648Map_heq
      (fun X : SelectedV623Local q.val (G.obj a).index (H.obj a).index =>
        nativeV622Post (selectedV624Route q.val (F.obj a).index) X.term)
      (congrFun (V.app_compat h a) q)
      (congrFun (T.app_compat h a) q)
      (congrFun (U.app_compat h a) q)
      (m.app_compat h a q)

/-- The whiskerings are genuine functors of local Hom categories. -/
def selectedV648LeftFunctor (T : SelectedV645Family F G) :
    SelectedV645Family G H ⥤ SelectedV645Family F H where
  obj U := selectedV648Comp T U
  map m := selectedV648WhiskerLeft T m
  map_id U := by
    apply selectedV647Hom_ext
    intro s
    apply Pseudofunctor.StrongTrans.Modification.ext
    funext a
    exact Bicategory.whiskerLeft_id ((T.leg s).app a) ((U.leg s).app a)
  map_comp m n := by
    apply selectedV647Hom_ext
    intro s
    apply Pseudofunctor.StrongTrans.Modification.ext
    funext a
    exact Bicategory.whiskerLeft_comp ((T.leg s).app a) ((m.leg s).app a) ((n.leg s).app a)

def selectedV648RightFunctor (V : SelectedV645Family G H) :
    SelectedV645Family F G ⥤ SelectedV645Family F H where
  obj T := selectedV648Comp T V
  map m := selectedV648WhiskerRight m V
  map_id T := by
    apply selectedV647Hom_ext
    intro s
    apply Pseudofunctor.StrongTrans.Modification.ext
    funext a
    exact Bicategory.id_whiskerRight ((T.leg s).app a) ((V.leg s).app a)
  map_comp m n := by
    apply selectedV647Hom_ext
    intro s
    apply Pseudofunctor.StrongTrans.Modification.ext
    funext a
    exact Bicategory.comp_whiskerRight ((m.leg s).app a) ((n.leg s).app a) ((V.leg s).app a)

/-- The two actual horizontal factorizations agree at every genuine site. -/
theorem selectedV648Exchange {T T' : SelectedV645Family F G}
    {U U' : SelectedV645Family G H} (m : SelectedV647Hom T T')
    (n : SelectedV647Hom U U') :
    selectedV647Comp (selectedV648WhiskerLeft T n) (selectedV648WhiskerRight m U') =
      selectedV647Comp (selectedV648WhiskerRight m U) (selectedV648WhiskerLeft T' n) := by
  apply selectedV647Hom_ext
  intro s
  apply Pseudofunctor.StrongTrans.Modification.ext
  funext a
  exact Bicategory.whisker_exchange ((m.leg s).app a) ((n.leg s).app a)

/-- Actual horizontal composition, using the two genuine whiskerings. -/
def selectedV648Horizontal {T T' : SelectedV645Family F G}
    {U U' : SelectedV645Family G H} (m : SelectedV647Hom T T')
    (n : SelectedV647Hom U U') :
    SelectedV647Hom (selectedV648Comp T U) (selectedV648Comp T' U') :=
  selectedV647Comp (selectedV648WhiskerRight m U) (selectedV648WhiskerLeft T' n)

/-- Equality of local arrows with transported family boundaries follows
from the heterogeneous equality of every actual flag component. -/
theorem selectedV648Hom_heq {T U T' U' : SelectedV645Family F G}
    (ht : T = T') (hu : U = U')
    {m : SelectedV647Hom T U} {n : SelectedV647Hom T' U'}
    (h : ∀ (s : Site) (a : B) (q : SelectedV623Over s),
      HEq ((m.leg s).app a q) ((n.leg s).app a q)) : HEq m n := by
  subst T'
  subst U'
  apply heq_of_eq
  apply selectedV647Hom_ext
  intro s
  apply Pseudofunctor.StrongTrans.Modification.ext
  funext a q
  exact eq_of_heq (h s a q)

/-- Localization preserves left whiskering after the proved boundary
identifications. No distinct dependent endpoints are silently equated. -/
theorem selectedV648Localize_left
    (eta : Pseudofunctor.StrongTrans F G)
    {theta iota : Pseudofunctor.StrongTrans G H}
    (m : theta ⟶ iota) :
    HEq (selectedV647LocalizeHom (Pseudofunctor.StrongTrans.whiskerLeft eta m))
      (selectedV648WhiskerLeft (selectedV645ConeOf eta) (selectedV647LocalizeHom m)) := by
  apply selectedV648Hom_heq
  · exact selectedV648ConeOf_comp eta theta
  · exact selectedV648ConeOf_comp eta iota
  · intro s a q
    rfl

theorem selectedV648Localize_right
    {eta theta : Pseudofunctor.StrongTrans F G}
    (m : eta ⟶ theta)
    (iota : Pseudofunctor.StrongTrans G H) :
    HEq (selectedV647LocalizeHom (Pseudofunctor.StrongTrans.whiskerRight m iota))
      (selectedV648WhiskerRight (selectedV647LocalizeHom m) (selectedV645ConeOf iota)) := by
  apply selectedV648Hom_heq
  · exact selectedV648ConeOf_comp eta iota
  · exact selectedV648ConeOf_comp theta iota
  · intro s a q
    rfl

/-- Localization preserves the actual horizontal composite of global
modifications, with both endpoint composition identifications supplied. -/
theorem selectedV648Localize_horizontal
    {eta eta' : Pseudofunctor.StrongTrans F G}
    {theta theta' : Pseudofunctor.StrongTrans G H}
    (m : eta ⟶ eta') (n : theta ⟶ theta') :
    HEq (selectedV647LocalizeHom
      (Pseudofunctor.StrongTrans.whiskerRight m theta ≫
        Pseudofunctor.StrongTrans.whiskerLeft eta' n))
      (selectedV648Horizontal (selectedV647LocalizeHom m) (selectedV647LocalizeHom n)) := by
  apply selectedV648Hom_heq
  · exact selectedV648ConeOf_comp eta theta
  · exact selectedV648ConeOf_comp eta' theta'
  · intro s a q
    rfl

end Descent
#print axioms selectedV648Map_heq
#print axioms selectedV648Localize_id
#print axioms selectedV648Localize_comp
#print axioms selectedV648Id
#print axioms selectedV648Comp
#print axioms selectedV648ConeOf_id
#print axioms selectedV648ConeOf_comp
#print axioms selectedV648WhiskerLeft
#print axioms selectedV648WhiskerRight
#print axioms selectedV648LeftFunctor
#print axioms selectedV648RightFunctor
#print axioms selectedV648Exchange
#print axioms selectedV648Horizontal
#print axioms selectedV648Hom_heq
#print axioms selectedV648Localize_left
#print axioms selectedV648Localize_right
#print axioms selectedV648Localize_horizontal
end
end KUOS.Architecture.QiC60SharedEdgeV648
