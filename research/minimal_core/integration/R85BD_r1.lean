import R85BC
import WCore

namespace R85BD
open R85BC WCore
variable {P I X Y : Type} (S : Setoid P) (U : I → X → Prop) (s : P → I → X → Y)

def LocalW : Prop :=
  ∀ p q, S.r p q → ∀ i x, U i x → s p i x = s q i x

theorem factor (cover : ∀ x, ∃ i, U i x)
    (g : P → X → Y) (r : ∀ p, Restricts U (s p) (g p)) :
    HasPresentationQuotientFactorization S g ↔ LocalW S U s := by
  rw [presentationQuotientFactorization_iff_invariant]
  constructor
  · intro h p q a i x b
    exact (r p i x b).symm.trans ((congrFun (h p q a) x).trans (r q i x b))
  · intro h p q a
    funext x
    obtain ⟨i, b⟩ := cover x
    exact (r p i x b).trans ((h p q a i x b).trans (r q i x b).symm)

theorem descent (cover : ∀ x, ∃ i, U i x) (ok : X → Y → Prop)
    (each : ∀ p i x, U i x → ok x (s p i x)) :
    ((∀ p, Agrees U (s p) ∧ Exclusive U (s p)) ∧ LocalW S U s) ↔
    ∃ F : Quotient S → X → Y, ∀ p,
      Restricts U (s p) (F (Quotient.mk S p)) ∧
      (∀ x, ok x (F (Quotient.mk S p) x)) ∧
      (∀ x y, F (Quotient.mk S p) x = F (Quotient.mk S p) y → x = y) := by
  constructor
  · rintro ⟨a, w⟩
    have plans := fun p => (protectedPlan U (s p) cover ok (each p)).mp (a p)
    let g := fun p => Classical.choose (plans p)
    have r : ∀ p, Restricts U (s p) (g p) :=
      fun p => (Classical.choose_spec (plans p)).1
    obtain ⟨F, h⟩ := (factor S U s cover g r).mpr w
    refine ⟨F, ?_⟩
    intro p
    rw [h p]
    exact Classical.choose_spec (plans p)
  · rintro ⟨F, h⟩
    refine ⟨fun p => (protectedPlan U (s p) cover ok (each p)).mpr
      ⟨F (Quotient.mk S p), h p⟩, ?_⟩
    exact (factor S U s cover (fun p => F (Quotient.mk S p))
      (fun p => (h p).1)).mp ⟨F, fun _ => rfl⟩

theorem uniquePlan (cover : ∀ x, ∃ i, U i x)
    (F G : Quotient S → X → Y)
    (a : ∀ p, Restricts U (s p) (F (Quotient.mk S p)))
    (b : ∀ p, Restricts U (s p) (G (Quotient.mk S p))) : F = G := by
  funext z
  refine Quotient.inductionOn z ?_
  intro p
  funext x
  obtain ⟨i, t⟩ := cover x
  exact (a p i x t).trans (b p i x t).symm

theorem reverseThree (p q r : X → Option Y) (g : X → Y)
    (a : ∀ x, p x = none ∨ q x = none)
    (b : ∀ x, p x = none ∨ r x = none)
    (c : ∀ x, q x = none ∨ r x = none) :
    applyPatch p (applyPatch q (applyPatch r g)) =
    applyPatch r (applyPatch q (applyPatch p g)) := by
  rw [commute p q _ a, commute p r _ b, commute q r _ c]

end R85BD
#print axioms R85BD.factor
#print axioms R85BD.descent
#print axioms R85BD.uniquePlan
#print axioms R85BD.reverseThree
