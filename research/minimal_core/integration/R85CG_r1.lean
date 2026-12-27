import R85CF
namespace R85CG
variable {I X : Type} (E : I → I → Prop)
-- E i j means i can receive from j. A source has a persistent local record.
def seen (P : I → Prop) : Nat → I → I → Prop
  | 0, i, k => i = k ∧ P k
  | n+1, i, k => seen P n i k ∨ ∃ j, E i j ∧ seen P n j k

inductive Route : I → I → Prop where
  | stay (i) : Route i i
  | step {i j k} : E i j → Route j k → Route i k

theorem provenance (P : I → Prop) (n : Nat) (i k : I) (h : seen E P n i k) :
    Route E i k ∧ P k := by
  induction n generalizing i with
  | zero =>
    obtain ⟨rfl,p⟩ := h
    exact ⟨.stay _,p⟩
  | succ n ih =>
    rcases h with h | ⟨j,e,q⟩
    · exact ih i h
    · exact ⟨.step e (ih j q).1,(ih j q).2⟩

theorem discovery (P : I → Prop) (i k : I) :
    (∃ n, seen E P n i k) ↔ Route E i k ∧ P k := by
  constructor
  · rintro ⟨n,h⟩
    exact provenance E P n i k h
  · rintro ⟨r,p⟩
    induction r with
    | stay => exact ⟨0,rfl,p⟩
    | step e _ ih =>
      obtain ⟨n,h⟩ := ih p
      exact ⟨n+1,Or.inr ⟨_,e,h⟩⟩

theorem chain {i j k : I} (h : Route E i j) (g : Route E j k) : Route E i k := by
  induction h with
  | stay => exact g
  | step e _ ih => exact .step e (ih g)

theorem shortcuts (F : I → I → Prop) (keep : ∀ i j, E i j → F i j)
    (known : ∀ i j, F i j → Route E i j) (i k : I) :
    Route F i k ↔ Route E i k := by
  constructor
  · intro h
    induction h with
    | stay => exact .stay _
    | step e _ ih => exact chain E (known _ _ e) ih
  · intro h
    induction h with
    | stay => exact .stay _
    | step e _ ih => exact .step (keep _ _ e) ih

def Leads (P : I → Prop) (rank : I → Nat) (i : I) :=
  P i ∧ ∀ j, Route E i j → P j → rank i ≤ rank j

theorem partition (P : I → Prop) (rank : I → Nat) (i j : I)
    (a : P i) (b : P j) (ne : i ≠ j)
    (cut : ¬ Route E i j) (back : ¬ Route E j i)
    (only : ∀ k, P k → k = i ∨ k = j) :
    Leads E P rank i ∧ Leads E P rank j ∧ ¬ (∀ u v, Leads E P rank u → Leads E P rank v → u = v) := by
  have l : Leads E P rank i := by
    refine ⟨a,?_⟩
    intro k r p
    rcases only k p with h|h
    · subst k; exact Nat.le_refl _
    · exact False.elim (cut (h ▸ r))
  have m : Leads E P rank j := by
    refine ⟨b,?_⟩
    intro k r p
    rcases only k p with h|h
    · exact False.elim (back (h ▸ r))
    · subst k; exact Nat.le_refl _
  exact ⟨l,m,fun u => ne (u i j l m)⟩

open R85CE R85CF
def Visible (P : I → Prop) (i : I) (k : I) := ∃ n, seen E P n i k

theorem visibleDouble [Nonempty I] (D : X → X → Prop) (U : I → Region X)
    (P : I → Prop) (i : I) :
    (∀ a b, Covers D U (Survives (Visible E P i) a b)) ↔
    ∀ x y, D x y → ∃ a b c, (Route E i a ∧ Holds U P x y a) ∧
      (Route E i b ∧ Holds U P x y b) ∧ (Route E i c ∧ Holds U P x y c) ∧
      a ≠ b ∧ a ≠ c ∧ b ≠ c :=
  by
    rw [doubleIff]
    simp only [Holds, Visible, discovery, and_assoc]

#print axioms provenance
#print axioms discovery
#print axioms chain
#print axioms shortcuts
#print axioms partition
#print axioms visibleDouble
end R85CG
