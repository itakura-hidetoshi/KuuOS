import R85BQ
namespace R85BR
open R85BQ
variable {N V : Type}

def Valid (tag live : V) (issued now : Nat) (busy : Prop) :=
  tag = live ∧ issued = now ∧ ¬ busy

theorem exclusive (tag live : V) (i j : Nat) (busy : Prop)
    (h : Valid tag live i j busy) : ¬ busy := h.2.2

theorem invalid (tag live : V) (i j : Nat) (busy : Prop)
    (bad : tag ≠ live ∨ i ≠ j ∨ busy) : ¬ Valid tag live i j busy := by
  intro h
  rcases bad with a | b | c
  · exact a h.1
  · exact b h.2.1
  · exact h.2.2 c

theorem reserve (w : N → Prop) (x y : N) (tag live : V) (i j : Nat)
    (busy : N → Prop) (h : Valid tag live i j (busy x))
    (pair : ∀ z, w z → z = x ∨ z = y) :
    Covered w (fun z => Valid tag live i j (busy z)) :=
  lend w _ x y h pair

theorem loss (w : N → Prop) (x y : N) (tag live : V) (i j : Nat)
    (busy : N → Prop) (a : w x) (b : w y) (ne : x ≠ y)
    (bad : tag ≠ live ∨ i ≠ j ∨ (busy x ∧ busy y)) :
    ¬ Covered w (fun z => Valid tag live i j (busy z)) := by
  refine blocked w (fun z => Valid tag live i j (busy z)) x y a b ne ?_ ?_
  · apply invalid
    rcases bad with u | v | t
    · exact Or.inl u
    · exact Or.inr (Or.inl v)
    · exact Or.inr (Or.inr t.1)
  · apply invalid
    rcases bad with u | v | t
    · exact Or.inl u
    · exact Or.inr (Or.inl v)
    · exact Or.inr (Or.inr t.2)

theorem budget (monitor own backup limit : Nat) :
    monitor + own + backup ≤ limit ↔
      monitor + own ≤ limit ∧ backup ≤ limit - (monitor + own) := by
  omega

theorem doubleCount (limit : Nat) (pos : 0 < limit) :
    ∃ a b : Nat, a ≤ limit ∧ b ≤ limit ∧ ¬ a + b ≤ limit := by
  exact ⟨limit, limit, Nat.le_refl _, Nat.le_refl _, by omega⟩

end R85BR
#print axioms R85BR.exclusive
#print axioms R85BR.invalid
#print axioms R85BR.reserve
#print axioms R85BR.loss
#print axioms R85BR.budget
#print axioms R85BR.doubleCount
