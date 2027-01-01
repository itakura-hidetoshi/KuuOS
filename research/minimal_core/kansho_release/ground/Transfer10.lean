import Ladder10
import Macro10
open R85DA R85DB R85DC R85DD R85DE R85DF R85DG Kansho10
namespace Transfer10
variable {X : Type} (f : X → Bool → X) (g : X → Bool) (o : X)
  (x y : Nat → X) (w : Nat → Query)

theorem newWord (h : Ladder f g o x y w) (i j : Nat) (l : j < i) : w j ≠ w i := by
  intro e
  obtain ⟨_,_,a,b⟩ := h i
  have q := b j l
  rw [e] at q
  exact a q

theorem escapeFromRows (h : Ladder f g o x y w) :
    ∀ d : Nat, ∃ a b, Here f o a ∧ Here f o b ∧
      (∀ v : Query, v.length ≤ d → obs f g a v = obs f g b v) ∧
      ∃ u : Query, obs f g a u ≠ obs f g b u :=
  compose10 _ _ _ h (fun t => (nonfinite f g o).mpr (infiniteOfLadder f g o x y w t))
    (R85DI.escape f g o).mp
end Transfer10
#print axioms Transfer10.newWord
#print axioms Transfer10.escapeFromRows
