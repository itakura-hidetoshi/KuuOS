import KUOS.Architecture.QiC60SharedEdgeNonStrictCoherenceDescentV6_49
import Mathlib.CategoryTheory.Bicategory.FunctorBicategory.Pseudo

/-!
Qi v6.50 R2: bundle the intrinsic compatible local Hom categories into
an actual mathlib bicategory for an arbitrary test bicategory.
Use a distinct object type to avoid replacing the genuine global
pseudofunctor bicategory instance. All operations and twelve laws are
the previously proved intrinsic constructions, not transported structure.
No bundled localization pseudofunctor, bicategory equivalence, weak
bilimit, hyperdescent or strictification claim.
-/
namespace KUOS.Architecture.QiC60SharedEdgeV650
open CategoryTheory Bicategory
open KUOS.Architecture.QiC60SharedEdgeV626
open KUOS.Architecture.QiC60SharedEdgeV645
open KUOS.Architecture.QiC60SharedEdgeV647
open KUOS.Architecture.QiC60SharedEdgeV648
open KUOS.Architecture.QiC60SharedEdgeV649
open scoped Pseudofunctor.StrongTrans
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 8192
set_option maxHeartbeats 16000000
noncomputable section
universe u v w

/-- The object retains the actual global endpoints; only the Hom
structure is made intrinsic to the compatible local families. -/
structure SelectedV650Object (B : Type u) [Bicategory.{w,v} B] where
  diagram : Pseudofunctor B SelectedV626GlobalObject

section Descent
variable {B : Type u} [Bicategory.{w,v} B]

/-- Genuine compatible local families and modifications form a
bicategory, with every structural operation given at the actual sites.
The twelve laws use the already proved local-category equations. -/
instance selectedV650Bicategory : Bicategory (SelectedV650Object B) where
  Hom F G := SelectedV645Family F.diagram G.diagram
  id F := selectedV648Id F.diagram
  comp T U := selectedV648Comp T U
  homCategory F G := selectedV647Category (F := F.diagram) (G := G.diagram)
  whiskerLeft := fun {_a _b _c} T {_U _V} m => selectedV648WhiskerLeft T m
  whiskerRight := fun {_a _b _c} {_T _U} m V => selectedV648WhiskerRight m V
  associator T U V := selectedV649Assoc T U V
  leftUnitor T := selectedV649Left T
  rightUnitor T := selectedV649Right T
  whiskerLeft_id := by
    intro F G H T U
    exact (selectedV648LeftFunctor T).map_id U
  whiskerLeft_comp := by
    intro F G H T U V W m n
    exact (selectedV648LeftFunctor T).map_comp m n
  id_whiskerLeft := by
    intro F G T U m
    exact selectedV649Id_whiskerLeft m
  comp_whiskerLeft := by
    intro F G H I T U V W m
    exact selectedV649Comp_whiskerLeft T U m
  id_whiskerRight := by
    intro F G H T U
    exact (selectedV648RightFunctor U).map_id T
  comp_whiskerRight := by
    intro F G H T U V m n W
    exact (selectedV648RightFunctor W).map_comp m n
  whiskerRight_id := by
    intro F G T U m
    exact selectedV649WhiskerRight_id m
  whiskerRight_comp := by
    intro F G H I T U m V W
    exact selectedV649WhiskerRight_comp m V W
  whisker_assoc := by
    intro F G H I T U V m W
    exact selectedV649Whisker_assoc T m W
  whisker_exchange := by
    intro F G H T U V W m n
    exact selectedV648Exchange m n
  pentagon := by
    intro F G H I J T U V W
    exact selectedV649Pentagon T U V W
  triangle := by
    intro F G H T U
    exact selectedV649Triangle T U

/-- The resulting Hom-category equivalence uses exactly v6.47's
localization, not a newly chosen comparison. -/
def selectedV650HomEquivalence (F G : SelectedV650Object B) :
    Pseudofunctor.StrongTrans F.diagram G.diagram ≌ (F ⟶ G) :=
  selectedV647HomCategoryEquivalence (F := F.diagram) (G := G.diagram)

theorem selectedV650Equivalence_functor (F G : SelectedV650Object B) :
    (selectedV650HomEquivalence F G).functor =
      selectedV647LocalizeFunctor (F := F.diagram) (G := G.diagram) := by
  rfl

theorem selectedV650Id_eq (F : SelectedV650Object B) :
    (𝟙 F : F ⟶ F) = selectedV648Id F.diagram := by
  rfl

theorem selectedV650Comp_eq {F G H : SelectedV650Object B}
    (T : F ⟶ G) (U : G ⟶ H) :
    T ≫ U = selectedV648Comp T U := by
  rfl

theorem selectedV650WhiskerLeft_eq {F G H : SelectedV650Object B}
    (T : F ⟶ G) {U V : G ⟶ H} (m : U ⟶ V) :
    Bicategory.whiskerLeft T m = selectedV648WhiskerLeft T m := by
  rfl

theorem selectedV650WhiskerRight_eq {F G H : SelectedV650Object B}
    {T U : F ⟶ G} (m : T ⟶ U) (V : G ⟶ H) :
    Bicategory.whiskerRight m V = selectedV648WhiskerRight m V := by
  rfl

end Descent

#print axioms SelectedV650Object
#print axioms selectedV650Bicategory
#print axioms selectedV650HomEquivalence
#print axioms selectedV650Equivalence_functor
#print axioms selectedV650Id_eq
#print axioms selectedV650Comp_eq
#print axioms selectedV650WhiskerLeft_eq
#print axioms selectedV650WhiskerRight_eq
end
end KUOS.Architecture.QiC60SharedEdgeV650
