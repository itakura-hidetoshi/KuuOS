import KUOS.Architecture.QiC60SharedEdgeBicategoryIncidenceV6_27
import Mathlib.CategoryTheory.Bicategory.Functor.StrictPseudofunctor

/-!
Qi v6.27 extension candidate, NOT Lean-tested.
Bundle the coordinate reindexing into mathlib's actual StrictPseudofunctor.
The original R1 declarations remain unchanged in the imported module.
Strict here means that the comparison 2-isomorphisms of the functor
are induced by equalities, not that the source or target bicategory is strict.
The support index and each original native boundary are retained.
This is not a bilimit, strictification, or higher hyperdescent theorem.
-/
namespace KUOS.Architecture.QiC60SharedEdgeV627
open CategoryTheory
open Kuu.F112.Physical
open KUOS.Architecture.QiC60SharedEdgeV623
open KUOS.Architecture.QiC60SharedEdgeV626
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 8192
set_option maxHeartbeats 12000000
noncomputable section
universe u v w u' v' w'

/-- A strict pseudofunctor is determined by its underlying prelax functor.
Its two comparison isomorphisms are fixed by the equality proofs. -/
theorem selectedV627Strict_ext {B : Type u} [Bicategory.{w,v} B]
    {C : Type u'} [Bicategory.{w',v'} C]
    {F G : StrictPseudofunctor B C}
    (h : F.toPrelaxFunctor = G.toPrelaxFunctor) : F = G := by
  cases F with
  | mk F hFc hFcmp =>
    cases G with
    | mk G hGc hGcmp =>
      cases F with
      | mk F hFi hFid =>
        cases G with
        | mk G hGi hGid =>
          cases F with
          | mk F fId fComp fWL fWR fA fL fR =>
            cases G with
            | mk G gId gComp gWL gWR gA gL gR =>
              change F = G at h
              subst G
              have hi : fId = gId := by
                funext a
                exact (hFid a).trans (hGid a).symm
              have hc : @fComp = @gComp := by
                funext a b c f g
                exact (@hFcmp a b c f g).trans (@hGcmp a b c f g).symm
              subst gId
              subst gComp
              rfl

/-- Strict structure-preserving reindexing between the actual bicategories. -/
def selectedV627StrictReindex {I J : Type} {flag : I → SelectedV623Flag}
    (ι : J → I) : StrictPseudofunctor
      (SelectedV626Object flag) (SelectedV626Object (flag ∘ ι)) :=
  StrictPseudofunctor.mk' {
    toPrelaxFunctor := PrelaxFunctor.mkOfHomFunctors
      (selectedV627ReindexObj ι) (selectedV627ReindexHom ι)
    map_id := by intro a; rfl
    map_comp := by intro a b c f g; rfl
    map₂_whisker_left := by
      intro a b c f g g' η
      change (selectedV627ReindexHom ι a c).map (Bicategory.whiskerLeft f η) =
        𝟙 _ ≫ Bicategory.whiskerLeft ((selectedV627ReindexHom ι a b).obj f)
          ((selectedV627ReindexHom ι b c).map η) ≫ 𝟙 _
      simpa only [Category.id_comp, Category.comp_id] using
        (selectedV627Reindex_whiskerLeft ι f η)
    map₂_whisker_right := by
      intro a b c f f' η g
      change (selectedV627ReindexHom ι a c).map (Bicategory.whiskerRight η g) =
        𝟙 _ ≫ Bicategory.whiskerRight ((selectedV627ReindexHom ι a b).map η)
          ((selectedV627ReindexHom ι b c).obj g) ≫ 𝟙 _
      simpa only [Category.id_comp, Category.comp_id] using
        (selectedV627Reindex_whiskerRight ι η g)
    map₂_left_unitor := by
      intro a b f
      change ((selectedV627ReindexHom ι a b).mapIso (Bicategory.leftUnitor f)).hom =
        𝟙 _ ≫ (Bicategory.leftUnitor ((selectedV627ReindexHom ι a b).obj f)).hom
      simpa only [Category.id_comp] using
        congrArg (fun k => k.hom) (selectedV627Reindex_left ι f)
    map₂_right_unitor := by
      intro a b f
      change ((selectedV627ReindexHom ι a b).mapIso (Bicategory.rightUnitor f)).hom =
        𝟙 _ ≫ (Bicategory.rightUnitor ((selectedV627ReindexHom ι a b).obj f)).hom
      simpa only [Category.id_comp] using
        congrArg (fun k => k.hom) (selectedV627Reindex_right ι f)
    map₂_associator := by
      intro a b c d f g h
      change ((selectedV627ReindexHom ι a d).mapIso
          (Bicategory.associator f g h)).hom =
        𝟙 _ ≫ (Bicategory.associator ((selectedV627ReindexHom ι a b).obj f)
          ((selectedV627ReindexHom ι b c).obj g)
          ((selectedV627ReindexHom ι c d).obj h)).hom ≫ 𝟙 _
      simpa only [Category.id_comp, Category.comp_id] using
        congrArg (fun k => k.hom) (selectedV627Reindex_assoc ι f g h)
  }

theorem selectedV627StrictReindex_hom {I J : Type} {flag : I → SelectedV623Flag}
    (ι : J → I) (a b : SelectedV626Object flag) :
    (selectedV627StrictReindex (flag := flag) ι).toPrelaxFunctor.mapFunctor a b =
      selectedV627ReindexHom ι a b := rfl

theorem selectedV627StrictReindex_id {I : Type} (flag : I → SelectedV623Flag) :
    selectedV627StrictReindex (flag := flag) (id : I → I) =
      StrictPseudofunctor.id (SelectedV626Object flag) := by
  apply selectedV627Strict_ext
  rfl

theorem selectedV627StrictReindex_comp {I J K : Type} (flag : I → SelectedV623Flag)
    (ι : J → I) (κ : K → J) :
    (selectedV627StrictReindex (flag := flag) ι).comp
      (selectedV627StrictReindex (flag := flag ∘ ι) κ) =
    selectedV627StrictReindex (flag := flag) (ι ∘ κ) := by
  apply selectedV627Strict_ext
  rfl

/-- The genuine incidence arrow between site bicategories. -/
def selectedV627StrictRestrict {s t : Site} (h : s ≤ t) :
    StrictPseudofunctor (SelectedV626SiteObject s) (SelectedV626SiteObject t) :=
  selectedV627StrictReindex (flag := fun q : SelectedV623Over s => q.val)
    (selectedV623Include h)

/-- The genuine global projection, without collapsing flag coordinates. -/
def selectedV627StrictProject (s : Site) :
    StrictPseudofunctor SelectedV626GlobalObject (SelectedV626SiteObject s) :=
  selectedV627StrictReindex (flag := fun q : SelectedV623Flag => q)
    (fun q : SelectedV623Over s => q.val)

theorem selectedV627StrictRestrict_hom {s t : Site} (h : s ≤ t)
    (a b : SelectedV626SiteObject s) :
    (selectedV627StrictRestrict h).toPrelaxFunctor.mapFunctor a b =
      selectedV627RestrictHom h a b := rfl

theorem selectedV627StrictProject_hom (s : Site) (a b : SelectedV626GlobalObject) :
    (selectedV627StrictProject s).toPrelaxFunctor.mapFunctor a b =
      selectedV627ProjectHom s a b := rfl

theorem selectedV627StrictRestrict_id (s : Site) :
    selectedV627StrictRestrict (le_refl s) =
      StrictPseudofunctor.id (SelectedV626SiteObject s) := by
  apply selectedV627Strict_ext
  rfl

theorem selectedV627StrictRestrict_comp {s t u : Site} (h : s ≤ t) (k : t ≤ u) :
    (selectedV627StrictRestrict h).comp (selectedV627StrictRestrict k) =
      selectedV627StrictRestrict (le_trans h k) := by
  apply selectedV627Strict_ext
  rfl

theorem selectedV627StrictProject_restrict {s t : Site} (h : s ≤ t) :
    (selectedV627StrictProject s).comp (selectedV627StrictRestrict h) =
      selectedV627StrictProject t := by
  apply selectedV627Strict_ext
  rfl

#print axioms selectedV627Strict_ext
#print axioms selectedV627StrictReindex
#print axioms selectedV627StrictReindex_hom
#print axioms selectedV627StrictReindex_id
#print axioms selectedV627StrictReindex_comp
#print axioms selectedV627StrictRestrict
#print axioms selectedV627StrictProject
#print axioms selectedV627StrictRestrict_hom
#print axioms selectedV627StrictProject_hom
#print axioms selectedV627StrictRestrict_id
#print axioms selectedV627StrictRestrict_comp
#print axioms selectedV627StrictProject_restrict

end
end KUOS.Architecture.QiC60SharedEdgeV627
