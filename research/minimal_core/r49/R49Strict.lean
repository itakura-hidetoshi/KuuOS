/- Copyright Hidetoshi Itakura / 板倉英俊.
   Selection of a family of parallel-path observers. Each observer must be
   provided as a genuine functor. No live functor is inferred from a log. -/
import R47StrictCandidate
namespace R49Strict
open CategoryTheory
universe u v w d c z i
set_option autoImplicit false
variable {V : Type u} [Quiver.{v} V] {D : Type d} [Category.{w} D]
  {C : Type c} [Category.{z} C] {I : Type i}

def selected (r : Kuu.Relations V) (O : I → Kuu.Raw V ⥤ C)
    (useObs : I → Prop) : Kuu.Relations V :=
  fun {_ _} f g => r f g ∧ ∀ j, useObs j → (O j).map f = (O j).map g

theorem cover_iff (r : Kuu.Relations V) (O : I → Kuu.Raw V ⥤ C)
    (useObs : I → Prop) (F : Kuu.Raw V ⥤ D) :
    (∃ G : Kuu.Space V (selected r O useObs) ⥤ D,
      Kuu.project V (selected r O useObs) ⋙ G = F) ↔
    ∀ (X Y : Kuu.Raw V) (f g : X ⟶ Y), r f g → F.map f ≠ F.map g →
      ∃ j, useObs j ∧ (O j).map f ≠ (O j).map g := by
  rw [R47Strict.descent_iff]
  constructor
  · intro h X Y f g e d
    apply Classical.byContradiction
    intro no
    apply d
    apply h X Y f g
    refine ⟨e,?_⟩
    intro j hj
    exact Classical.byContradiction (fun neq => no ⟨j,hj,neq⟩)
  · intro h X Y f g he
    apply Classical.byContradiction
    intro d
    obtain ⟨j,hj,neq⟩ := h X Y f g he.1 d
    exact neq (he.2 j hj)

theorem necessary (r : Kuu.Relations V) (O : I → Kuu.Raw V ⥤ C)
    (useObs : I → Prop) (F : Kuu.Raw V ⥤ D) (j : I)
    {X Y : Kuu.Raw V} (f g : X ⟶ Y) (e : r f g) (d : F.map f ≠ F.map g)
    (sole : ∀ k, (O k).map f ≠ (O k).map g → k = j)
    (h : ∃ G : Kuu.Space V (selected r O useObs) ⥤ D,
      Kuu.project V (selected r O useObs) ⋙ G = F) : useObs j := by
  obtain ⟨k,hk,neq⟩ := (cover_iff r O useObs F).mp h X Y f g e d
  exact (sole k neq) ▸ hk

#print axioms cover_iff
#print axioms necessary
end R49Strict
