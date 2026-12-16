/- UNCHECKED bridge candidate. Intended root ed5567ae9f4c3a20feb13e1f3262a9612581534e.
   Requires the actual Kuu project and mathlib. No execution authority. -/
import Kuu.Strict
namespace R47Strict
open CategoryTheory Kuu
universe u v d w c z
set_option autoImplicit false
variable {V : Type u} [Quiver.{v} V] {D : Type d} [Category.{w} D]
  {C : Type c} [Category.{z} C]

def restricted (r : Kuu.Relations V) (O : Kuu.Raw V ⥤ C) : Kuu.Relations V :=
  fun {_ _} f g => r f g ∧ O.map f = O.map g

theorem descent_iff (r : Kuu.Relations V) (F : Kuu.Raw V ⥤ D) :
    (∃ G : Kuu.Space V r ⥤ D, Kuu.project V r ⋙ G = F) ↔ Kuu.Respects r F := by
  constructor
  · rintro ⟨G,h⟩ X Y f g e
    have a : (Kuu.project V r ⋙ G).map f = (Kuu.project V r ⋙ G).map g :=
      congrArg (fun t : (Kuu.project V r).obj X ⟶ (Kuu.project V r).obj Y => G.map t)
        (Kuu.declared_replacement r e)
    rw [h] at a
    exact a
  · exact fun h => ⟨Kuu.descend r F h, Kuu.descend_spec r F h⟩

theorem repair (r : Kuu.Relations V) (O : Kuu.Raw V ⥤ C) (F : Kuu.Raw V ⥤ D) :
    (∃ G : Kuu.Space V (restricted r O) ⥤ D,
      Kuu.project V (restricted r O) ⋙ G = F) ↔
    ∀ (X Y : Kuu.Raw V) (f g : X ⟶ Y), r f g → F.map f ≠ F.map g → O.map f ≠ O.map g := by
  rw [descent_iff]
  constructor
  · exact fun h X Y f g e d a => d (h X Y f g ⟨e,a⟩)
  · intro h X Y f g e
    exact Classical.byContradiction (fun d => h X Y f g e.1 d e.2)

theorem comparisons (r : Kuu.Relations V) (O : Kuu.Raw V ⥤ C)
    {F G H : Kuu.Space V (restricted r O) ⥤ D}
    (a : Kuu.project V (restricted r O) ⋙ F ⟶ Kuu.project V (restricted r O) ⋙ G)
    (b : Kuu.project V (restricted r O) ⋙ G ⟶ Kuu.project V (restricted r O) ⋙ H) :
    Kuu.descendComparison (restricted r O) (a ≫ b) =
      Kuu.descendComparison (restricted r O) a ≫ Kuu.descendComparison (restricted r O) b :=
  Kuu.descendComparison_comp (restricted r O) a b
#print axioms descent_iff
#print axioms repair
#print axioms comparisons
end R47Strict
