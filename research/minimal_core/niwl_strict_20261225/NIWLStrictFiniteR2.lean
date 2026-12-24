import Kuu.Strict
import Kuu.F112.Physical
import Mathlib.Tactic.FinCases

/-! Finite typed experimental presentation, not a replacement foundation.
The generating relation is the independently declared generator substitution,
not equality of an evaluation. The normal form is a derived decision procedure
for this particular presentation. -/
namespace Kuu.NIWLStrictFinite
open CategoryTheory
universe u v
set_option autoImplicit false
noncomputable section
variable {V : Type u} [Quiver.{v} V]
variable (n : ∀ {x y : V}, (x ⟶ y) → (x ⟶ y))

def rel : Kuu.Relations V :=
  fun {x y} f g => ∃ e : @Quiver.Hom V _ x y, f = e.toPath ∧ g = (n e).toPath

def normal : Kuu.Raw V ⥤ Kuu.Raw V :=
  Paths.lift { obj := fun x => x, map := fun e => (n e).toPath }

theorem respects (hn : ∀ {x y : V} (e : x ⟶ y), n (n e) = n e) :
    Kuu.Respects (rel n) (normal n) := by
  intro x y f g h
  obtain ⟨e, rfl, rfl⟩ := h
  simp only [normal, Paths.lift_toPath]
  exact congrArg Quiver.Hom.toPath (hn e).symm

theorem project_normal {x y : Kuu.Raw V} (p : x ⟶ y) :
    (Kuu.project V (rel n)).map p =
      (Kuu.project V (rel n)).map ((normal n).map p) := by
  refine Paths.induction (V := V)
    (fun {a b} (f : a ⟶ b) =>
      (Kuu.project V (rel n)).map f =
        (Kuu.project V (rel n)).map ((normal n).map f)) ?_ ?_ p
  · intro v
    simp only [Functor.map_id]
  · intro u v w f e ih
    have he : (Kuu.project V (rel n)).map ((Paths.of V).map e) =
        (Kuu.project V (rel n)).map ((normal n).map ((Paths.of V).map e)) := by
      change (Kuu.project V (rel n)).map e.toPath =
        (Kuu.project V (rel n)).map ((normal n).map e.toPath)
      rw [normal, Paths.lift_toPath]
      exact Kuu.declared_replacement (rel n) ⟨e, rfl, rfl⟩
    simp only [Functor.map_comp, ih, he]

theorem exact_normal (hn : ∀ {x y : V} (e : x ⟶ y), n (n e) = n e)
    {x y : Kuu.Raw V} (p q : x ⟶ y) :
    (Kuu.project V (rel n)).map p = (Kuu.project V (rel n)).map q ↔
      (normal n).map p = (normal n).map q := by
  constructor
  · intro h
    let D := Kuu.descend (rel n) (normal n) (respects n hn)
    have hp := congrArg (fun k => D.map k) h
    change (Kuu.project V (rel n) ⋙ D).map p =
      (Kuu.project V (rel n) ⋙ D).map q at hp
    rw [Kuu.descend_spec (rel n) (normal n) (respects n hn)] at hp
    exact hp
  · intro h
    rw [project_normal n p, project_normal n q, h]

theorem replaceable_normal (hn : ∀ {x y : V} (e : x ⟶ y), n (n e) = n e)
    {x y : Kuu.Raw V} (p q : x ⟶ y) :
    Kuu.Replaceable (rel n) p q ↔ (normal n).map p = (normal n).map q :=
  (Kuu.project_exact (rel n) p q).symm.trans (exact_normal n hn p q)

open Kuu.F112.Physical
structure Site where
  dart : Dart

def ends (e : Edge) (rev : Bool) : Dart × Dart :=
  if rev then (edgeEndpoints e).swap else edgeEndpoints e

instance : Quiver Site where
  Hom x y := {t : Edge × Bool × Fin 6 // ends t.1 t.2.1 = (x.dart,y.dart)}

def labelNorm (changed : Bool) (i : Fin 6) : Fin 6 :=
  if changed then
    if i = 2 then 0 else if i = 3 then 1 else if i = 5 then 4 else i
  else
    if i = 1 then 0 else if i = 3 then 2 else if i = 5 then 4 else i

theorem labelNorm_idem (changed : Bool) (i : Fin 6) :
    labelNorm changed (labelNorm changed i) = labelNorm changed i := by
  cases changed <;> fin_cases i <;> decide

def genNorm (changed : Bool) {x y : Site} (e : x ⟶ y) : x ⟶ y :=
  ⟨(e.val.1,e.val.2.1,labelNorm changed e.val.2.2),e.property⟩

theorem genNorm_idem (changed : Bool) {x y : Site} (e : x ⟶ y) :
    genNorm changed (genNorm changed e) = genNorm changed e := by
  apply Subtype.ext
  simp only [genNorm, labelNorm_idem]

theorem physical_exact (changed : Bool) {x y : Kuu.Raw Site} (p q : x ⟶ y) :
    (Kuu.project Site (rel (genNorm changed))).map p =
      (Kuu.project Site (rel (genNorm changed))).map q ↔
      (normal (genNorm changed)).map p = (normal (genNorm changed)).map q :=
  exact_normal (genNorm changed) (genNorm_idem changed) p q

#print axioms rel
#print axioms normal
#print axioms respects
#print axioms project_normal
#print axioms exact_normal
#print axioms replaceable_normal
#print axioms ends
#print axioms labelNorm
#print axioms labelNorm_idem
#print axioms genNorm
#print axioms genNorm_idem
#print axioms physical_exact
end
end Kuu.NIWLStrictFinite
