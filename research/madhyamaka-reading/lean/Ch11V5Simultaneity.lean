namespace Ch11V5

def SameTick (a b : Nat) : Prop := a / 10 = b / 10

theorem sameTickCanHideOrder : SameTick 11 12 ∧ (11 : Nat) < 12 := by
  change (11 : Nat) / 10 = 12 / 10 ∧ (11 : Nat) < 12
  decide

theorem sameTimeBlocksDirect {E : Type} (time : E → Nat)
    (causes : E → E → Prop)
    (prior : ∀ a b, causes a b → time a < time b)
    (a b : E) (same : time a = time b) :
    ¬ causes a b ∧ ¬ causes b a := by
  constructor
  · intro h
    exact Nat.lt_irrefl (time b) (same ▸ prior a b h)
  · intro h
    exact Nat.lt_irrefl (time a) (same.symm ▸ prior b a h)

def toyTime (e : Nat) : Nat := if e = 0 then 0 else 1

def toyCause (a b : Nat) : Prop := a = 0 ∧ (b = 1 ∨ b = 2)

theorem toyCausePrior (a b : Nat) (h : toyCause a b) : toyTime a < toyTime b := by
  rcases h with ⟨rfl, hb⟩
  rcases hb with rfl | rfl <;> decide

theorem commonCauseDespiteEqualTime :
    toyTime 1 = toyTime 2 ∧ (¬ toyCause 1 2 ∧ ¬ toyCause 2 1) ∧
      ∃ c, toyCause c 1 ∧ toyCause c 2 := by
  have eq : toyTime 1 = toyTime 2 := rfl
  have links : toyCause 0 1 ∧ toyCause 0 2 :=
    ⟨⟨rfl, Or.inl rfl⟩, ⟨rfl, Or.inr rfl⟩⟩
  exact ⟨eq, sameTimeBlocksDirect toyTime toyCause toyCausePrior 1 2 eq, 0, links⟩

#print axioms sameTickCanHideOrder
#print axioms sameTimeBlocksDirect
#print axioms toyCausePrior
#print axioms commonCauseDespiteEqualTime

end Ch11V5
