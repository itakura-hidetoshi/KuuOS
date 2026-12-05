import KUOS.Architecture.QiC60SharedEdgeHomCategoryEquivalenceV6_33
import Mathlib.CategoryTheory.Bicategory.FunctorBicategory.Pseudo

/-!
Qi v6.34 R1 candidate: actual horizontal composition and whiskering on
compatible genuine C60 local Hom categories. Define operations at every
original site and prove overlap compatibility with dependent boundaries.
Localization preserves these operations. No bicategory-level equivalence,
weak bilimit, coherence of unitors/associators or strictification claim.
-/
namespace KUOS.Architecture.QiC60SharedEdgeV634
open CategoryTheory Bicategory
open Kuu.F112.Physical
open KUOS.Architecture.QiC60SharedEdgeV622
open KUOS.Architecture.QiC60SharedEdgeV623
open KUOS.Architecture.QiC60SharedEdgeV624
open KUOS.Architecture.QiC60SharedEdgeV626
open KUOS.Architecture.QiC60SharedEdgeV627
open KUOS.Architecture.QiC60SharedEdgeV631
open KUOS.Architecture.QiC60SharedEdgeV632
open KUOS.Architecture.QiC60SharedEdgeV633
open scoped Pseudofunctor.StrongTrans
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 8192
set_option maxHeartbeats 16000000
noncomputable section
universe u v w uA uC vC uD vD

/-- A parameterized functor respects dependent overlap equality only
with the parameter and both source-category boundaries identified. -/
theorem selectedV634Map_heq {A : Type uA}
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
variable {F G H : StrictPseudofunctor B SelectedV626GlobalObject}

/-- Projection is literally coordinate reindexing of the mathlib identity
strong transformation, including its actual naturality isomorphism. -/
theorem selectedV634Localize_id
    (F : StrictPseudofunctor B SelectedV626GlobalObject) (s : Site) :
    selectedV631Localize (Pseudofunctor.StrongTrans.id F.toPseudofunctor) s =
      Pseudofunctor.StrongTrans.id
        (F.comp (selectedV627StrictProject s)).toPseudofunctor := by
  apply selectedV631Strong_ext
  · rfl
  · intro a b f
    rfl

/-- The actual mathlib strong transformation composition projects to
the actual local composition, with the genuine naturality cells. -/
theorem selectedV634Localize_comp
    (eta : Pseudofunctor.StrongTrans F.toPseudofunctor G.toPseudofunctor)
    (theta : Pseudofunctor.StrongTrans G.toPseudofunctor H.toPseudofunctor)
    (s : Site) :
    selectedV631Localize (Pseudofunctor.StrongTrans.vcomp eta theta) s =
      Pseudofunctor.StrongTrans.vcomp (selectedV631Localize eta s)
        (selectedV631Localize theta s) := by
  apply selectedV631Strong_ext
  · rfl
  · intro a b f
    rfl

/-- The local identity has the actual site identities as its legs. -/
def selectedV634Id (F : StrictPseudofunctor B SelectedV626GlobalObject) :
    SelectedV631Family F F where
  leg s := Pseudofunctor.StrongTrans.id (F.comp (selectedV627StrictProject s)).toPseudofunctor
  app_compat := by intro s t h a; rfl
  naturality_compat := by intro s t h a b f q; rfl

/-- Compatibility of the actual sitewise composition follows from
the existing exact strong transformation descent and projection law.
The leg is defined by actual site composition, not by localization. -/
def selectedV634Comp (T : SelectedV631Family F G) (U : SelectedV631Family G H) :
    SelectedV631Family F H := by
  let Z := selectedV631ConeOf
    (Pseudofunctor.StrongTrans.vcomp (selectedV631Lift T) (selectedV631Lift U))
  have hleg (s : Site) : Z.leg s =
      Pseudofunctor.StrongTrans.vcomp (T.leg s) (U.leg s) := by
    change selectedV631Localize
      (Pseudofunctor.StrongTrans.vcomp (selectedV631Lift T) (selectedV631Lift U)) s = _
    simp only [selectedV634Localize_comp, selectedV631Lift_fac]
  exact {
    leg s := Pseudofunctor.StrongTrans.vcomp (T.leg s) (U.leg s)
    app_compat := by
      intro s t h a
      simpa only [hleg] using Z.app_compat h a
    naturality_compat := by
      intro s t h a b f q
      let P (L : (x : Site) → SelectedV631Leg F H x) : Prop :=
        HEq (((L s).naturality f).hom (selectedV623Include h q))
          (((L t).naturality f).hom q)
      have E : (fun x : Site => Z.leg x) =
          (fun x : Site => Pseudofunctor.StrongTrans.vcomp (T.leg x) (U.leg x)) :=
        funext hleg
      exact Eq.mp (congrArg P E) (Z.naturality_compat h f q) }

theorem selectedV634ConeOf_id (F : StrictPseudofunctor B SelectedV626GlobalObject) :
    selectedV631ConeOf (Pseudofunctor.StrongTrans.id F.toPseudofunctor) =
      selectedV634Id F := by
  apply selectedV631Family_ext
  exact selectedV634Localize_id F

theorem selectedV634ConeOf_comp
    (eta : Pseudofunctor.StrongTrans F.toPseudofunctor G.toPseudofunctor)
    (theta : Pseudofunctor.StrongTrans G.toPseudofunctor H.toPseudofunctor) :
    selectedV631ConeOf (Pseudofunctor.StrongTrans.vcomp eta theta) =
      selectedV634Comp (selectedV631ConeOf eta) (selectedV631ConeOf theta) := by
  apply selectedV631Family_ext
  exact selectedV634Localize_comp eta theta

/-- Genuine left whiskering of arbitrary compatible local families.
The site modification is mathlib's actual whisker, and compatibility
uses the native coordinate functor with all dependent endpoints. -/
def selectedV634WhiskerLeft (T : SelectedV631Family F G)
    {U V : SelectedV631Family G H} (m : SelectedV633Hom U V) :
    SelectedV633Hom (selectedV634Comp T U) (selectedV634Comp T V) where
  leg s := (Pseudofunctor.StrongTrans.whiskerLeft (T.leg s) ⟨m.leg s⟩).as
  app_compat := by
    intro s t h a q
    exact selectedV634Map_heq
      (fun X : SelectedV623Local q.val (F.obj a).index (G.obj a).index =>
        nativeV622Pre X.term (selectedV624Route q.val (H.obj a).index))
      (congrFun (T.app_compat h a) q)
      (congrFun (U.app_compat h a) q)
      (congrFun (V.app_compat h a) q)
      (m.app_compat h a q)

/-- Genuine right whiskering, with the right parameter and both left
modification boundaries retained. -/
def selectedV634WhiskerRight {T U : SelectedV631Family F G}
    (m : SelectedV633Hom T U) (V : SelectedV631Family G H) :
    SelectedV633Hom (selectedV634Comp T V) (selectedV634Comp U V) where
  leg s := (Pseudofunctor.StrongTrans.whiskerRight ⟨m.leg s⟩ (V.leg s)).as
  app_compat := by
    intro s t h a q
    exact selectedV634Map_heq
      (fun X : SelectedV623Local q.val (G.obj a).index (H.obj a).index =>
        nativeV622Post (selectedV624Route q.val (F.obj a).index) X.term)
      (congrFun (V.app_compat h a) q)
      (congrFun (T.app_compat h a) q)
      (congrFun (U.app_compat h a) q)
      (m.app_compat h a q)

/-- The whiskerings are genuine functors of local Hom categories. -/
def selectedV634LeftFunctor (T : SelectedV631Family F G) :
    SelectedV631Family G H ⥤ SelectedV631Family F H where
  obj U := selectedV634Comp T U
  map m := selectedV634WhiskerLeft T m
  map_id U := by
    apply selectedV633Hom_ext
    intro s
    apply Pseudofunctor.StrongTrans.Modification.ext
    funext a
    exact Bicategory.whiskerLeft_id ((T.leg s).app a) ((U.leg s).app a)
  map_comp m n := by
    apply selectedV633Hom_ext
    intro s
    apply Pseudofunctor.StrongTrans.Modification.ext
    funext a
    exact Bicategory.whiskerLeft_comp ((T.leg s).app a) ((m.leg s).app a) ((n.leg s).app a)

def selectedV634RightFunctor (V : SelectedV631Family G H) :
    SelectedV631Family F G ⥤ SelectedV631Family F H where
  obj T := selectedV634Comp T V
  map m := selectedV634WhiskerRight m V
  map_id T := by
    apply selectedV633Hom_ext
    intro s
    apply Pseudofunctor.StrongTrans.Modification.ext
    funext a
    exact Bicategory.id_whiskerRight ((T.leg s).app a) ((V.leg s).app a)
  map_comp m n := by
    apply selectedV633Hom_ext
    intro s
    apply Pseudofunctor.StrongTrans.Modification.ext
    funext a
    exact Bicategory.comp_whiskerRight ((m.leg s).app a) ((n.leg s).app a) ((V.leg s).app a)

/-- The two actual horizontal factorizations agree at every genuine site. -/
theorem selectedV634Exchange {T T' : SelectedV631Family F G}
    {U U' : SelectedV631Family G H} (m : SelectedV633Hom T T')
    (n : SelectedV633Hom U U') :
    selectedV633Comp (selectedV634WhiskerLeft T n) (selectedV634WhiskerRight m U') =
      selectedV633Comp (selectedV634WhiskerRight m U) (selectedV634WhiskerLeft T' n) := by
  apply selectedV633Hom_ext
  intro s
  apply Pseudofunctor.StrongTrans.Modification.ext
  funext a
  exact Bicategory.whisker_exchange ((m.leg s).app a) ((n.leg s).app a)

/-- Actual horizontal composition, using the two genuine whiskerings. -/
def selectedV634Horizontal {T T' : SelectedV631Family F G}
    {U U' : SelectedV631Family G H} (m : SelectedV633Hom T T')
    (n : SelectedV633Hom U U') :
    SelectedV633Hom (selectedV634Comp T U) (selectedV634Comp T' U') :=
  selectedV633Comp (selectedV634WhiskerRight m U) (selectedV634WhiskerLeft T' n)

/-- Equality of local arrows with transported family boundaries follows
from the heterogeneous equality of every actual flag component. -/
theorem selectedV634Hom_heq {T U T' U' : SelectedV631Family F G}
    (ht : T = T') (hu : U = U')
    {m : SelectedV633Hom T U} {n : SelectedV633Hom T' U'}
    (h : ∀ (s : Site) (a : B) (q : SelectedV623Over s),
      HEq ((m.leg s).app a q) ((n.leg s).app a q)) : HEq m n := by
  subst T'
  subst U'
  apply heq_of_eq
  apply selectedV633Hom_ext
  intro s
  apply Pseudofunctor.StrongTrans.Modification.ext
  funext a q
  exact eq_of_heq (h s a q)

/-- Localization preserves left whiskering after the proved boundary
identifications. No distinct dependent endpoints are silently equated. -/
theorem selectedV634Localize_left
    (eta : Pseudofunctor.StrongTrans F.toPseudofunctor G.toPseudofunctor)
    {theta iota : Pseudofunctor.StrongTrans G.toPseudofunctor H.toPseudofunctor}
    (m : theta ⟶ iota) :
    HEq (selectedV633LocalizeHom (Pseudofunctor.StrongTrans.whiskerLeft eta m))
      (selectedV634WhiskerLeft (selectedV631ConeOf eta) (selectedV633LocalizeHom m)) := by
  apply selectedV634Hom_heq
  · exact selectedV634ConeOf_comp eta theta
  · exact selectedV634ConeOf_comp eta iota
  · intro s a q
    rfl

theorem selectedV634Localize_right
    {eta theta : Pseudofunctor.StrongTrans F.toPseudofunctor G.toPseudofunctor}
    (m : eta ⟶ theta)
    (iota : Pseudofunctor.StrongTrans G.toPseudofunctor H.toPseudofunctor) :
    HEq (selectedV633LocalizeHom (Pseudofunctor.StrongTrans.whiskerRight m iota))
      (selectedV634WhiskerRight (selectedV633LocalizeHom m) (selectedV631ConeOf iota)) := by
  apply selectedV634Hom_heq
  · exact selectedV634ConeOf_comp eta iota
  · exact selectedV634ConeOf_comp theta iota
  · intro s a q
    rfl

/-- Localization preserves the actual horizontal composite of global
modifications, with both endpoint composition identifications supplied. -/
theorem selectedV634Localize_horizontal
    {eta eta' : Pseudofunctor.StrongTrans F.toPseudofunctor G.toPseudofunctor}
    {theta theta' : Pseudofunctor.StrongTrans G.toPseudofunctor H.toPseudofunctor}
    (m : eta ⟶ eta') (n : theta ⟶ theta') :
    HEq (selectedV633LocalizeHom
      (Pseudofunctor.StrongTrans.whiskerRight m theta ≫
        Pseudofunctor.StrongTrans.whiskerLeft eta' n))
      (selectedV634Horizontal (selectedV633LocalizeHom m) (selectedV633LocalizeHom n)) := by
  apply selectedV634Hom_heq
  · exact selectedV634ConeOf_comp eta theta
  · exact selectedV634ConeOf_comp eta' theta'
  · intro s a q
    rfl

end Descent
#print axioms selectedV634Map_heq
#print axioms selectedV634Localize_id
#print axioms selectedV634Localize_comp
#print axioms selectedV634Id
#print axioms selectedV634Comp
#print axioms selectedV634ConeOf_id
#print axioms selectedV634ConeOf_comp
#print axioms selectedV634WhiskerLeft
#print axioms selectedV634WhiskerRight
#print axioms selectedV634LeftFunctor
#print axioms selectedV634RightFunctor
#print axioms selectedV634Exchange
#print axioms selectedV634Horizontal
#print axioms selectedV634Hom_heq
#print axioms selectedV634Localize_left
#print axioms selectedV634Localize_right
#print axioms selectedV634Localize_horizontal
end
end KUOS.Architecture.QiC60SharedEdgeV634
