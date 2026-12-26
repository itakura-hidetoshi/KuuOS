import R85CTSite
import Mathlib.CategoryTheory.Types.Basic
open CategoryTheory
namespace R85CT.Extension
universe u v w z
variable {C : Type u} {D : Type v} [Category.{w} C] [Category.{z} D]
  (F : C ⥤ D) (R : D ⥤ C) (e : F ⋙ R ≅ 𝟭 C)
  {X Y : C} (f : X ⟶ Y)

-- State cancellation on literal endpoints to avoid reducibility of functor objects.
theorem cancelBack {P Q : C} (i : P ≅ X) (j : Q ≅ Y) (t : P ⟶ Q)
    (n : t ≫ j.hom = i.hom ≫ f) :
    f = i.inv ≫ t ≫ j.hom := by
  rw [n, Iso.inv_hom_id_assoc]

theorem cancelLeft {P Q : C} (i : P ≅ X) (j : Q ≅ Y) (t : P ⟶ Q) (s : Q ⟶ P)
    (n : t ≫ j.hom = i.hom ≫ f) (m : t ≫ s = 𝟙 P) :
    ∃ k : Y ⟶ X, f ≫ k = 𝟙 X := by
  refine ⟨j.inv ≫ s ≫ i.hom,?_⟩
  rw [cancelBack f i j t n]
  simp only [Category.assoc,Iso.hom_inv_id_assoc]
  rw [← Category.assoc t, m, Category.id_comp, Iso.inv_hom_id]

theorem cancelIso {P Q : C} (i : P ≅ X) (j : Q ≅ Y) (t : P ⟶ Q) [IsIso t]
    (n : t ≫ j.hom = i.hom ≫ f) : IsIso f := by
  rw [cancelBack f i j t n]
  infer_instance

include e in
theorem back :
    f = (e.app X).inv ≫ R.map (F.map f) ≫ (e.app Y).hom := by
  exact cancelBack f (e.app X) (e.app Y) (R.map (F.map f)) (e.hom.naturality f)

include e in
theorem reflectLeft (g : F.obj Y ⟶ F.obj X) (h : F.map f ≫ g = 𝟙 (F.obj X)) :
    ∃ k : Y ⟶ X, f ≫ k = 𝟙 X := by
  have m : R.map (F.map f) ≫ R.map g = 𝟙 (R.obj (F.obj X)) := by
    rw [← R.map_comp,h,R.map_id]
  exact cancelLeft f (e.app X) (e.app Y) (R.map (F.map f)) (R.map g)
    (e.hom.naturality f) m

theorem noGlobalReturn (lost : ¬ IsIso f) [IsIso (F.map f)] :
    ¬ Nonempty (F ⋙ R ≅ 𝟭 C) := by
  rintro ⟨iso⟩
  apply lost
  let j : R.obj (F.obj X) ≅ R.obj (F.obj Y) := R.mapIso (asIso (F.map f))
  exact cancelIso (P := R.obj (F.obj X)) (Q := R.obj (F.obj Y))
    f (iso.app X) (iso.app Y) j.hom (iso.hom.naturality f)

theorem noLeftReturn (lost : ¬ ∃ k : Y ⟶ X, f ≫ k = 𝟙 X)
    (g : F.obj Y ⟶ F.obj X) (h : F.map f ≫ g = 𝟙 (F.obj X)) :
    ¬ Nonempty (F ⋙ R ≅ 𝟭 C) := by
  rintro ⟨iso⟩
  exact lost (reflectLeft F R iso f g h)

theorem noFaithfulReplay {a b : X ⟶ Y} (ne : a ≠ b) (same : F.map a = F.map b) :
    ¬ Nonempty (F ⋙ R ≅ 𝟭 C) := by
  rintro ⟨iso⟩
  apply ne
  exact (back F R iso a).trans ((congrArg (fun t : F.obj X ⟶ F.obj Y =>
    (iso.app X).inv ≫ R.map t ≫ (iso.app Y).hom) same).trans (back F R iso b).symm)

-- The map is irreversible on all outputs, yet admits a left inverse.
theorem oneSided : (∃ r : Bool → Unit, ∀ x : Unit, r ((fun _ : Unit => true) x) = x) ∧
    ¬ Function.Surjective (fun _ : Unit => true) := by
  refine ⟨⟨fun _ => (),fun x => by cases x; rfl⟩,?_⟩
  intro h
  obtain ⟨x,hx⟩ := h false
  contradiction

theorem queueReplay :
    R85CS.replay (.flush 5) [none,none,none,none,none,some 0] = true := by decide

theorem rowSavings (n : Nat) : 2400 + 30*n < 31*n ↔ 2400 < n := by omega

noncomputable def value (p c : ℝ) := p + binary p / Real.log 2 - c
noncomputable def limit (x y a b : ℝ) :=
  (x-y) + (err x y + err (1-x) (1-y)) / Real.log 2 - (a-b)

theorem valueBound (x y a b : ℝ) (hx : 0 < x) (hy : 0 < y) (xx : x < 1) (yy : y < 1) :
    value x a - value y b ≤ limit x y a b := by
  have h := div_le_div_of_nonneg_right (binaryError x y hx hy xx yy)
    (Real.log_nonneg (by linarith : (1:ℝ) ≤ 2))
  rw [sub_div] at h
  unfold value limit
  linarith

theorem scoreGuard (x y a b E : ℝ) (hx : 0 < x) (hy : 0 < y) (xx : x < 1) (yy : y < 1)
    (ab : limit x y a b ≤ E) (ba : limit y x b a ≤ E)
    (far : value y b < 3/5-E ∨ 3/5+E < value y b) :
    (3/5 ≤ value x a ↔ 3/5 ≤ value y b) :=
  R85CS.decision _ _ _ ((valueBound x y a b hx hy xx yy).trans ab)
    ((valueBound y x b a hy hx yy xx).trans ba) far
#print axioms cancelBack
#print axioms cancelLeft
#print axioms cancelIso
#print axioms back
#print axioms reflectLeft
#print axioms noGlobalReturn
#print axioms noLeftReturn
#print axioms noFaithfulReplay
#print axioms oneSided
#print axioms queueReplay
#print axioms rowSavings
#print axioms valueBound
#print axioms scoreGuard
end R85CT.Extension
