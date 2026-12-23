import KUOS.Architecture.QiC60BoundedJoinsV7_71
import Mathlib.CategoryTheory.IsConnected

/-! Normal forms in each component of the C60 entrance category.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV772
open KUOS.Architecture.QiC60SharedEdgeV771
open KUOS.Architecture.QiC60SharedEdgeV746
open KUOS.Architecture.QiC60SharedEdgeV743
open KUOS.Architecture.QiC60SharedEdgeV742
open KUOS.Architecture.QiC60SharedEdgeV741
open KUOS.Architecture.QiC60SharedEdgeV740
open KUOS.Architecture.QiC60SharedEdgeV739
open KUOS.Architecture.QiC60SharedEdgeV738
open KUOS.Architecture.QiC60SharedEdgeV658
open KUOS.Architecture.QiC60SharedEdgeV737
open KUOS.Architecture.QiC60SharedEdgeV736
open KUOS.Architecture.QiC60SharedEdgeV734
open KUOS.Architecture.QiC60SharedEdgeV733
open KUOS.Architecture.QiC60SharedEdgeV732
open KUOS.Architecture.QiC60SharedEdgeV731
open KUOS.Architecture.QiC60SharedEdgeV730
open KUOS.Architecture.QiC60SharedEdgeV729
open KUOS.Architecture.QiC60SharedEdgeV728
open KUOS.Architecture.QiC60SharedEdgeV727
open KUOS.Architecture.QiC60SharedEdgeV726
open KUOS.Architecture.QiC60SharedEdgeV725
open KUOS.Architecture.QiC60SharedEdgeV717
open KUOS.Architecture.QiC60SharedEdgeV724
open KUOS.Architecture.QiC60SharedEdgeV716
open KUOS.Architecture.QiC60SharedEdgeV715
open KUOS.Architecture.QiC60SharedEdgeV723
open KUOS.Architecture.QiC60SharedEdgeV722
open KUOS.Architecture.QiC60SharedEdgeV721
open KUOS.Architecture.QiC60SharedEdgeV667
open KUOS.Architecture.QiC60SharedEdgeV709
open KUOS.Architecture.QiC60SharedEdgeV710
open KUOS.Architecture.QiC60SharedEdgeV711
open KUOS.Architecture.QiC60SharedEdgeV712
open KUOS.Architecture.QiC60SharedEdgeV713
open KUOS.Architecture.QiC60SharedEdgeV714
open CategoryTheory
open KUOS.Architecture.QiC60SharedEdgeV720
open KUOS.Architecture.QiC60SharedEdgeV719
open KUOS.Architecture.QiC60SharedEdgeV695
open KUOS.Architecture.QiC60SharedEdgeV696
open KUOS.Architecture.QiC60SharedEdgeV718
open Kuu.F112.Physical
open KUOS.Architecture.QiC60SharedEdgeV621
open KUOS.Architecture.QiC60SharedEdgeV622
open KUOS.Architecture.QiC60SharedEdgeV623
open KUOS.Architecture.QiC60SharedEdgeV665
open KUOS.Architecture.QiC60SharedEdgeV671
open KUOS.Architecture.QiC60SharedEdgeV677
open KUOS.Architecture.QiC60SharedEdgeV685
open KUOS.Architecture.QiC60SharedEdgeV688
open KUOS.Architecture.QiC60SharedEdgeV689
open KUOS.Architecture.QiC60SharedEdgeV699
open KUOS.Architecture.QiC60SharedEdgeV700
open KUOS.Architecture.QiC60SharedEdgeV701
open KUOS.Architecture.QiC60SharedEdgeV702
open KUOS.Architecture.QiC60SharedEdgeV703
open KUOS.Architecture.QiC60SharedEdgeV690
open KUOS.Architecture.QiC60SharedEdgeV704
open KUOS.Architecture.QiC60SharedEdgeV706
open KUOS.Architecture.QiC60SharedEdgeV707
open KUOS.Architecture.QiC60SharedEdgeV708
open KUOS.Architecture.QiC60SharedEdgeV656N
open CategoryTheory.Limits
set_option backward.isDefEq.respectTransparency false
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 32768
set_option maxHeartbeats 64000000
noncomputable section

variable {a b : Fin 9}
variable (A B : SelectedV688Vertex a b) (D : SelectedV721Object A B)
local notation "R₂" => selectedV722Comparison A B
local notation "E₂" => CostructuredArrow (selectedV722Comparison A B) D

local notation "N₂" => selectedV743Normal A B D

theorem selectedV772Local : selectedV743Local A B D := by
  intro X Y Z f g _ _
  exact (selectedV746Square D f g).mpr (selectedV771Global D f g)

theorem selectedV772Peak {X T U : E₂} (f : X ⟶ T) (g : X ⟶ U)
    (ht : N₂ T) (hu : N₂ U) : ∃ e : T ≅ U, f ≫ e.hom = g := by
  obtain ⟨W,i,j,h⟩ := (selectedV746Square D f g).mpr (selectedV771Global D f g)
  letI := ht W i
  letI := hu W j
  refine ⟨asIso i ≪≫ (asIso j).symm, ?_⟩
  change f ≫ i ≫ inv j = g
  rw [← Category.assoc, h, Category.assoc, IsIso.hom_inv_id, Category.comp_id]

/-- Transport a map to a normal object through a zigzag, retaining actual arrows. -/
theorem selectedV772Transport {T X Y : E₂} (ht : N₂ T) (h : Zigzag X Y) :
    Nonempty (X ⟶ T) → Nonempty (Y ⟶ T) := by
  induction h with
  | refl => exact id
  | tail _ step ih =>
    intro hx
    obtain ⟨f⟩ := ih hx
    unfold Zag at step
    rcases step with hg | hg
    · obtain ⟨g⟩ := hg
      obtain ⟨W,i,j,_⟩ := (selectedV746Square D f g).mpr (selectedV771Global D f g)
      letI := ht W i
      exact ⟨j ≫ inv i⟩
    · obtain ⟨g⟩ := hg
      exact ⟨g ≫ f⟩

theorem selectedV772Component {T X : E₂} (ht : N₂ T) :
    Zigzag X T ↔ ∃! _f : X ⟶ T, True := by
  constructor
  · intro h
    obtain ⟨f⟩ := selectedV772Transport A B D ht h.symm ⟨𝟙 T⟩
    refine ⟨f,trivial,?_⟩
    intro g _
    obtain ⟨e,he⟩ := selectedV772Peak A B D g f ht ht
    rw [selectedV743Thin A B D e.hom (𝟙 T) rfl, Category.comp_id] at he
    exact he
  · rintro ⟨f,_⟩
    exact Zigzag.of_hom f

theorem selectedV772NormalForms {X Y T U : E₂} (f : X ⟶ T) (g : Y ⟶ U)
    (ht : N₂ T) (hu : N₂ U) : Zigzag X Y ↔ Nonempty (T ≅ U) := by
  constructor
  · intro h
    obtain ⟨k⟩ := selectedV772Transport A B D ht h ⟨f⟩
    obtain ⟨e,_⟩ := selectedV772Peak A B D k g ht hu
    exact ⟨e⟩
  · rintro ⟨e⟩
    exact (Zigzag.of_hom (f ≫ e.hom)).trans (Zigzag.of_inv g)

theorem selectedV772Single : selectedV743Single A B D ↔ IsPreconnected E₂ := by
  constructor
  · intro hs
    apply zigzag_isPreconnected
    intro X Y
    obtain ⟨T,⟨f⟩,ht⟩ := selectedV743Reach A B D X
    obtain ⟨U,⟨g⟩,hu⟩ := selectedV743Reach A B D Y
    exact (selectedV772NormalForms A B D f g ht hu).mpr (hs T U ht hu)
  · intro hp T U ht hu
    letI := hp
    exact (selectedV772NormalForms A B D (𝟙 T) (𝟙 U) ht hu).mp
      (isPreconnected_zigzag T U)

theorem selectedV772Entrance : Nonempty E₂ ↔
    ∀ P : Polygon, ∃ V, Nonempty (selectedV738Cone A B D P V) := by
  rw [← selectedV738Entrance A B D]
  constructor
  · rintro ⟨X⟩
    exact ⟨X.left,⟨X.hom⟩⟩
  · rintro ⟨U,⟨f⟩⟩
    exact ⟨CostructuredArrow.mk f⟩

theorem selectedV772Empty : IsEmpty E₂ ↔
    ∃ P : Polygon, ∀ V, IsEmpty (selectedV738Cone A B D P V) := by
  classical
  rw [← not_nonempty_iff, selectedV772Entrance A B D]
  simp only [not_forall, not_exists, not_nonempty_iff]

theorem selectedV772Connected : IsConnected E₂ ↔
    Nonempty E₂ ∧ selectedV743Single A B D := by
  rw [selectedV772Single A B D]
  constructor
  · intro h
    letI := h
    exact ⟨inferInstance,inferInstance⟩
  · rintro ⟨hn,hp⟩
    letI := hn
    letI := hp
    exact zigzag_isConnected (fun X Y => isPreconnected_zigzag X Y)

theorem selectedV772Terminal (hc : IsConnected E₂) :
    ∃ T : E₂, N₂ T ∧ Nonempty (IsTerminal T) := by
  obtain ⟨⟨X⟩,hs⟩ := (selectedV772Connected A B D).mp hc
  obtain ⟨T,_,ht⟩ := selectedV743Reach A B D X
  exact ⟨T,ht,selectedV743Terminal A B D T ht hs (selectedV772Local A B D)⟩

theorem selectedV772Adjunction : (∃ G, Nonempty ((R₂) ⊣ G)) ↔
    ∀ Y : SelectedV721Object A B, IsConnected (CostructuredArrow R₂ Y) :=
  (selectedV771Adjunction (A := A) (B := B)).trans
    (forall_congr' fun Y => (selectedV772Connected A B Y).symm)

def selectedV772Right (hc : ∀ Y : SelectedV721Object A B, IsConnected (CostructuredArrow R₂ Y)) :
    SelectedV721Object A B ⥤ SelectedV688Space selectedV688GlobalH A B :=
  Classical.choose ((selectedV772Adjunction A B).mpr hc)

def selectedV772Adj (hc : ∀ Y : SelectedV721Object A B, IsConnected (CostructuredArrow R₂ Y)) : R₂ ⊣ selectedV772Right A B hc :=
  Classical.choice (Classical.choose_spec ((selectedV772Adjunction A B).mpr hc))


theorem selectedV772Unit (hc : ∀ Y : SelectedV721Object A B, IsConnected (CostructuredArrow R₂ Y))
    {X Y : SelectedV688Space selectedV688GlobalH A B} (f : X ⟶ Y) :
    f ≫ (selectedV772Adj A B hc).unit.app Y = (selectedV772Adj A B hc).unit.app X ≫ (selectedV772Right A B hc).map ((R₂).map f) :=
  (selectedV772Adj A B hc).unit.naturality f

theorem selectedV772Counit (hc : ∀ Y : SelectedV721Object A B, IsConnected (CostructuredArrow R₂ Y))
    {X Y : SelectedV721Object A B} (f : X ⟶ Y) :
    (R₂).map ((selectedV772Right A B hc).map f) ≫ (selectedV772Adj A B hc).counit.app Y = (selectedV772Adj A B hc).counit.app X ≫ f :=
  (selectedV772Adj A B hc).counit.naturality f

theorem selectedV772Triangles (hc : ∀ Y : SelectedV721Object A B, IsConnected (CostructuredArrow R₂ Y))
    (X : SelectedV688Space selectedV688GlobalH A B)
    (Y : SelectedV721Object A B) :
    (R₂).map ((selectedV772Adj A B hc).unit.app X) ≫ (selectedV772Adj A B hc).counit.app ((R₂).obj X) = 𝟙 ((R₂).obj X) ∧
    (selectedV772Adj A B hc).unit.app ((selectedV772Right A B hc).obj Y) ≫ (selectedV772Right A B hc).map ((selectedV772Adj A B hc).counit.app Y) = 𝟙 ((selectedV772Right A B hc).obj Y) :=
  ⟨(selectedV772Adj A B hc).left_triangle_components X,(selectedV772Adj A B hc).right_triangle_components Y⟩

#print axioms selectedV772Local
#print axioms selectedV772Peak
#print axioms selectedV772Transport
#print axioms selectedV772Component
#print axioms selectedV772NormalForms
#print axioms selectedV772Single
#print axioms selectedV772Entrance
#print axioms selectedV772Empty
#print axioms selectedV772Connected
#print axioms selectedV772Terminal
#print axioms selectedV772Adjunction
#print axioms selectedV772Right
#print axioms selectedV772Adj
#print axioms selectedV772Unit
#print axioms selectedV772Counit
#print axioms selectedV772Triangles
end
end KUOS.Architecture.QiC60SharedEdgeV772
