import KUOS.Architecture.QiC60SharedEdgeGlobalNativeBicategoryV6_26

/-!
Qi v6.27 R1 candidate (NOT Lean-tested).
Strict coordinate reindexing of the actual v6.26 mathlib bicategories.
All flags keep their own native boundary types. The construction uses no
quotient beyond the already existing formal five-cell quotient.
This file does not assert a bilimit, a general pseudofunctor universal
property, strictification of the original cells, or hyperdescent.
Submit only after the exact v6.26 R2 source has been independently
certified and canonically integrated.
-/
namespace KUOS.Architecture.QiC60SharedEdgeV627
open CategoryTheory
open Kuu.F112.Physical
open KUOS.Architecture.QiC60SharedEdgeV622
open KUOS.Architecture.QiC60SharedEdgeV623
open KUOS.Architecture.QiC60SharedEdgeV624
open KUOS.Architecture.QiC60SharedEdgeV625
open KUOS.Architecture.QiC60SharedEdgeV626
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 8192
set_option maxHeartbeats 12000000
noncomputable section

/-- Reindex the support, not the native cell or its boundary. -/
def selectedV627ReindexObj {I J : Type} {flag : I → SelectedV623Flag}
    (ι : J → I) (a : SelectedV626Object flag) :
    SelectedV626Object (flag ∘ ι) := ⟨a.index⟩

def selectedV627ReindexHom {I J : Type} {flag : I → SelectedV623Flag}
    (ι : J → I) (a b : SelectedV626Object flag) :
    (a ⟶ b) ⥤ (selectedV627ReindexObj ι a ⟶ selectedV627ReindexObj ι b) where
  obj X j := X (ι j)
  map f j := f (ι j)
  map_id _ := rfl
  map_comp _ _ := rfl

theorem selectedV627Reindex_identity {I J : Type} {flag : I → SelectedV623Flag}
    (ι : J → I) (a : SelectedV626Object flag) :
    (selectedV627ReindexHom ι a a).obj (𝟙 a) =
      𝟙 (selectedV627ReindexObj ι a) := rfl

theorem selectedV627Reindex_compose {I J : Type} {flag : I → SelectedV623Flag}
    (ι : J → I) {a b c : SelectedV626Object flag} (f : a ⟶ b) (g : b ⟶ c) :
    (selectedV627ReindexHom ι a c).obj (f ≫ g) =
      (selectedV627ReindexHom ι a b).obj f ≫
        (selectedV627ReindexHom ι b c).obj g := rfl

theorem selectedV627Reindex_whiskerLeft {I J : Type} {flag : I → SelectedV623Flag}
    (ι : J → I) {a b c : SelectedV626Object flag} (f : a ⟶ b)
    {g h : b ⟶ c} (η : g ⟶ h) :
    (selectedV627ReindexHom ι a c).map (Bicategory.whiskerLeft f η) =
      Bicategory.whiskerLeft ((selectedV627ReindexHom ι a b).obj f)
        ((selectedV627ReindexHom ι b c).map η) := rfl

theorem selectedV627Reindex_whiskerRight {I J : Type} {flag : I → SelectedV623Flag}
    (ι : J → I) {a b c : SelectedV626Object flag} {f g : a ⟶ b}
    (η : f ⟶ g) (h : b ⟶ c) :
    (selectedV627ReindexHom ι a c).map (Bicategory.whiskerRight η h) =
      Bicategory.whiskerRight ((selectedV627ReindexHom ι a b).map η)
        ((selectedV627ReindexHom ι b c).obj h) := rfl

theorem selectedV627Reindex_assoc {I J : Type} {flag : I → SelectedV623Flag}
    (ι : J → I) {a b c d : SelectedV626Object flag}
    (f : a ⟶ b) (g : b ⟶ c) (h : c ⟶ d) :
    (selectedV627ReindexHom ι a d).mapIso (Bicategory.associator f g h) =
      Bicategory.associator ((selectedV627ReindexHom ι a b).obj f)
        ((selectedV627ReindexHom ι b c).obj g)
        ((selectedV627ReindexHom ι c d).obj h) := rfl

theorem selectedV627Reindex_left {I J : Type} {flag : I → SelectedV623Flag}
    (ι : J → I) {a b : SelectedV626Object flag} (f : a ⟶ b) :
    (selectedV627ReindexHom ι a b).mapIso (Bicategory.leftUnitor f) =
      Bicategory.leftUnitor ((selectedV627ReindexHom ι a b).obj f) := rfl

theorem selectedV627Reindex_right {I J : Type} {flag : I → SelectedV623Flag}
    (ι : J → I) {a b : SelectedV626Object flag} (f : a ⟶ b) :
    (selectedV627ReindexHom ι a b).mapIso (Bicategory.rightUnitor f) =
      Bicategory.rightUnitor ((selectedV627ReindexHom ι a b).obj f) := rfl

theorem selectedV627Reindex_horizontal {I J : Type} {flag : I → SelectedV623Flag}
    (ι : J → I) {a b c : SelectedV626Object flag} {f g : a ⟶ b} {h k : b ⟶ c}
    (η : f ⟶ g) (θ : h ⟶ k) :
    (selectedV627ReindexHom ι a c).map
      (Bicategory.whiskerRight η h ≫ Bicategory.whiskerLeft g θ) =
      Bicategory.whiskerRight ((selectedV627ReindexHom ι a b).map η)
        ((selectedV627ReindexHom ι b c).obj h) ≫
      Bicategory.whiskerLeft ((selectedV627ReindexHom ι a b).obj g)
        ((selectedV627ReindexHom ι b c).map θ) := rfl

theorem selectedV627ReindexObj_id {I : Type} {flag : I → SelectedV623Flag}
    (a : SelectedV626Object flag) :
    selectedV627ReindexObj (id : I → I) a = a := rfl

theorem selectedV627ReindexHom_id {I : Type} {flag : I → SelectedV623Flag}
    (a b : SelectedV626Object flag) :
    selectedV627ReindexHom (id : I → I) a b = 𝟭 (a ⟶ b) := rfl

theorem selectedV627ReindexObj_comp {I J K : Type} {flag : I → SelectedV623Flag}
    (ι : J → I) (κ : K → J) (a : SelectedV626Object flag) :
    selectedV627ReindexObj κ (selectedV627ReindexObj ι a) =
      selectedV627ReindexObj (ι ∘ κ) a := rfl

theorem selectedV627ReindexHom_comp {I J K : Type} {flag : I → SelectedV623Flag}
    (ι : J → I) (κ : K → J) (a b : SelectedV626Object flag) :
    selectedV627ReindexHom ι a b ⋙
      selectedV627ReindexHom κ (selectedV627ReindexObj ι a) (selectedV627ReindexObj ι b) =
      selectedV627ReindexHom (ι ∘ κ) a b := rfl

/-- Obstruction is preserved only for a coordinate retained by reindexing. -/
theorem selectedV627Reindex_noNOne {I J : Type} {flag : I → SelectedV623Flag}
    (ι : J → I) {a : SelectedV626Object flag} (X : a ⟶ a) (j : J)
    (h : nativeK5NaturalityCount (X (ι j)).term.p94cGroupWord = 1) :
    ¬ Nonempty ((selectedV627ReindexHom ι a a).obj X ⟶
      𝟙 (selectedV627ReindexObj ι a)) := by
  rintro ⟨η⟩
  exact nativeV622NoNOne (X (ι j)).term h ⟨η j⟩

/-- The full genuine incidence restriction, on actual bicategory objects. -/
def selectedV627RestrictObj {s t : Site} (h : s ≤ t)
    (a : SelectedV626SiteObject s) : SelectedV626SiteObject t :=
  selectedV627ReindexObj (selectedV623Include h) a

def selectedV627RestrictHom {s t : Site} (h : s ≤ t)
    (a b : SelectedV626SiteObject s) :
    (a ⟶ b) ⥤ (selectedV627RestrictObj h a ⟶ selectedV627RestrictObj h b) :=
  selectedV627ReindexHom (selectedV623Include h) a b

def selectedV627ProjectObj (s : Site) (a : SelectedV626GlobalObject) :
    SelectedV626SiteObject s :=
  selectedV627ReindexObj (fun q : SelectedV623Over s => q.val) a

def selectedV627ProjectHom (s : Site) (a b : SelectedV626GlobalObject) :
    (a ⟶ b) ⥤ (selectedV627ProjectObj s a ⟶ selectedV627ProjectObj s b) :=
  selectedV627ReindexHom (fun q : SelectedV623Over s => q.val) a b

theorem selectedV627RestrictHom_eq {s t : Site} (h : s ≤ t)
    (a b : SelectedV626SiteObject s) :
    selectedV627RestrictHom h a b = selectedV623Restrict h a.index b.index := rfl

theorem selectedV627ProjectHom_eq (s : Site) (a b : SelectedV626GlobalObject) :
    selectedV627ProjectHom s a b = selectedV625Project s a.index b.index := rfl

theorem selectedV627RestrictObj_id (s : Site) (a : SelectedV626SiteObject s) :
    selectedV627RestrictObj (le_refl s) a = a := rfl

theorem selectedV627RestrictHom_id (s : Site) (a b : SelectedV626SiteObject s) :
    selectedV627RestrictHom (le_refl s) a b = 𝟭 (a ⟶ b) := rfl

theorem selectedV627RestrictObj_comp {s t u : Site} (h : s ≤ t) (k : t ≤ u)
    (a : SelectedV626SiteObject s) :
    selectedV627RestrictObj k (selectedV627RestrictObj h a) =
      selectedV627RestrictObj (le_trans h k) a := rfl

theorem selectedV627RestrictHom_comp {s t u : Site} (h : s ≤ t) (k : t ≤ u)
    (a b : SelectedV626SiteObject s) :
    selectedV627RestrictHom h a b ⋙ selectedV627RestrictHom k
      (selectedV627RestrictObj h a) (selectedV627RestrictObj h b) =
      selectedV627RestrictHom (le_trans h k) a b := rfl

theorem selectedV627ProjectObj_restrict {s t : Site} (h : s ≤ t)
    (a : SelectedV626GlobalObject) :
    selectedV627RestrictObj h (selectedV627ProjectObj s a) =
      selectedV627ProjectObj t a := rfl

theorem selectedV627ProjectHom_restrict {s t : Site} (h : s ≤ t)
    (a b : SelectedV626GlobalObject) :
    selectedV627ProjectHom s a b ⋙ selectedV627RestrictHom h
      (selectedV627ProjectObj s a) (selectedV627ProjectObj s b) =
      selectedV627ProjectHom t a b := rfl

theorem selectedV627GlobalFaces_obj_reflect {a b : SelectedV626GlobalObject}
    (X Y : a ⟶ b) : X = Y ↔ ∀ p : Polygon,
      (selectedV627ProjectHom (Site.face p) a b).obj X =
        (selectedV627ProjectHom (Site.face p) a b).obj Y :=
  selectedV625Faces_obj_reflect X Y

theorem selectedV627GlobalFaces_hom_reflect {a b : SelectedV626GlobalObject}
    {X Y : a ⟶ b} (f g : X ⟶ Y) : f = g ↔ ∀ p : Polygon,
      (selectedV627ProjectHom (Site.face p) a b).map f =
        (selectedV627ProjectHom (Site.face p) a b).map g :=
  selectedV625Faces_hom_reflect f g

#print axioms selectedV627ReindexObj
#print axioms selectedV627ReindexHom
#print axioms selectedV627Reindex_identity
#print axioms selectedV627Reindex_compose
#print axioms selectedV627Reindex_whiskerLeft
#print axioms selectedV627Reindex_whiskerRight
#print axioms selectedV627Reindex_assoc
#print axioms selectedV627Reindex_left
#print axioms selectedV627Reindex_right
#print axioms selectedV627Reindex_horizontal
#print axioms selectedV627ReindexObj_id
#print axioms selectedV627ReindexHom_id
#print axioms selectedV627ReindexObj_comp
#print axioms selectedV627ReindexHom_comp
#print axioms selectedV627Reindex_noNOne
#print axioms selectedV627RestrictObj
#print axioms selectedV627RestrictHom
#print axioms selectedV627ProjectObj
#print axioms selectedV627ProjectHom
#print axioms selectedV627RestrictHom_eq
#print axioms selectedV627ProjectHom_eq
#print axioms selectedV627RestrictObj_id
#print axioms selectedV627RestrictHom_id
#print axioms selectedV627RestrictObj_comp
#print axioms selectedV627RestrictHom_comp
#print axioms selectedV627ProjectObj_restrict
#print axioms selectedV627ProjectHom_restrict
#print axioms selectedV627GlobalFaces_obj_reflect
#print axioms selectedV627GlobalFaces_hom_reflect

end
end KUOS.Architecture.QiC60SharedEdgeV627
