import Ladder10
import Macro10
open R85DA R85DB R85DC R85DD R85DE R85DF R85DG Kansho10
namespace Frontier10
variable {X : Type} (f : X → Bool → X) (g : X → Bool) (o : X)
def Split (qs : List Query) :=
  ∃ x y, Here f o x ∧ Here f o y ∧
    (∀ q ∈ qs, obs f g x q = obs f g y q) ∧
    ∃ b : Bool, ∃ q ∈ qs, obs f g x (b::q) ≠ obs f g y (b::q)

theorem stopped (qs : List Query) (empty : [] ∈ qs) (h : ¬ Split f g o qs) :
    finiteResponses f g (Here f o) := by
  obtain ⟨xs,k⟩ := representatives f g qs (Here f o)
  refine ⟨xs,?_⟩
  intro x p
  obtain ⟨y,m,r,t⟩ := k x p
  refine ⟨y,m,r,?_⟩
  change ∀ w : Query, obs f g x w = obs f g y w
  have a : ∀ q ∈ qs, obs f g x q = obs f g y q := t
  clear t m
  intro w
  induction w generalizing x y with
  | nil => exact a [] empty
  | cons b w ih =>
    have u : ∀ q ∈ qs, obs f g (f x b) q = obs f g (f y b) q := by
      intro q l
      apply Classical.byContradiction
      exact fun e => h ⟨x,y,p,r,a,b,q,l,e⟩
    have stepHere : ∀ z, Here f o z → Here f o (f z b) := by
      rintro z ⟨v,rfl⟩
      exact ⟨v ++ [b], by simp [List.foldl_append]⟩
    apply ih (x := f x b) (y := f y b) <;> first | exact stepHere x p | exact stepHere y r | exact u

theorem frontierIff :
    live f g o [] ↔ ∀ qs : List Query, [] ∈ qs → Split f g o qs := by
  constructor
  · intro a qs e
    apply Classical.byContradiction
    exact fun h => (nonfinite f g o).mp a (stopped f g o qs e h)
  intro k
  apply (R85DI.escape f g o).mpr
  intro d
  obtain ⟨x,y,p,r,a,b,q,_,n⟩ := k (probes d) (includes d [] (Nat.zero_le d))
  exact ⟨x,y,p,r,fun w l => a w (includes d w l),b::q,n⟩

theorem extend (x y : Nat → X) (w : Nat → Query) (h : Ladder f g o x y w) :
    ∀ qs : List Query, [] ∈ qs → Split f g o qs :=
  compose10 _ _ _ (infiniteOfLadder f g o x y w h)
    (nonfinite f g o).mpr (frontierIff f g o).mp
end Frontier10
#print axioms Frontier10.stopped
#print axioms Frontier10.frontierIff
#print axioms Frontier10.extend
