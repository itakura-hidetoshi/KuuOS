import R85CE
namespace R85CF
open R85CE
variable {X I : Type} (D : X → X → Prop) (U : I → Region X)
def Holds (P : I → Prop) (x y : X) (i : I) := P i ∧ U i x ∧ U i y
def Owner (f : X → X → I) (i : I) := ∃ x y, D x y ∧ f x y = i

theorem localSite (P : I → Prop) (f : X → X → I)
    (ok : ∀ x y, D x y → Holds U P x y (f x y)) :
    sub (Owner D f) P ∧ J D (fun _ => True) (generated U (Owner D f)) := by
  constructor
  · rintro _ ⟨x,y,d,rfl⟩
    exact (ok x y d).1
  · apply (familyIff D U _).mpr
    exact fun x y d => ⟨f x y,⟨x,y,d,rfl⟩,(ok x y d).2⟩

theorem possible [Nonempty I] (P : I → Prop) :
    (∃ f : X → X → I, ∀ x y, D x y → Holds U P x y (f x y)) ↔
    ∃ S, sub S P ∧ Covers D U S := by
  rw [repairIff]
  constructor
  · rintro ⟨f,h⟩ x y d
    exact ⟨_,h x y d⟩
  · intro c
    classical
    have h : ∀ x y, ∃ i, D x y → Holds U P x y i := by
      intro x y
      by_cases d : D x y
      · obtain ⟨i,a⟩ := c x y d
        exact ⟨i,fun _ => a⟩
      · exact ⟨Classical.choice (inferInstance : Nonempty I),fun p => False.elim (d p)⟩
    exact ⟨fun x y => Classical.choose (h x y),fun x y => Classical.choose_spec (h x y)⟩

-- Every intermediate state may have a different handoff cut for each pair.
theorem handoff {V : Type} (A B M : I → Prop) (sent current : V)
    (t now : Nat) (busy : I → Prop)
    (route : ∀ x y, D x y →
      (∃ i, Holds U A x y i ∧ M i) ∨
      ∃ i, Holds U B x y i ∧ R85BR.Valid sent current t now (busy i))
    (ready : ∀ i, B i → sent = current → t = now → ¬ busy i → M i) :
    J D (fun _ => True) (generated U M) := by
  apply (familyIff D U M).mpr
  intro x y d
  rcases route x y d with ⟨i,h,m⟩ | ⟨i,h,v⟩
  · exact ⟨i,m,h.2⟩
  · exact ⟨i,ready i h.1 v.1 v.2.1 (R85BR.exclusive _ _ _ _ _ v),h.2⟩

theorem commonRefinement (A B : I → Prop) (a : Covers D U A) (b : Covers D U B) :
    J D (fun _ => True) (fun V => generated U A V ∧ generated U B V) := by
  intro x y d u v
  exact ⟨(familyIff D U A).mpr a x y d u v,(familyIff D U B).mpr b x y d u v⟩

def Survives (P : I → Prop) (i j k : I) := P k ∧ k ≠ i ∧ k ≠ j

theorem doubleIff [Nonempty I] (P : I → Prop) :
    (∀ i j, Covers D U (Survives P i j)) ↔
    ∀ x y, D x y → ∃ a b c, Holds U P x y a ∧ Holds U P x y b ∧
      Holds U P x y c ∧ a ≠ b ∧ a ≠ c ∧ b ≠ c := by
  classical
  constructor
  · intro h x y d
    let z := Classical.choice (inferInstance : Nonempty I)
    obtain ⟨a,ha,u⟩ := h z z x y d
    obtain ⟨b,hb,v⟩ := h a a x y d
    obtain ⟨c,hc,w⟩ := h a b x y d
    exact ⟨a,b,c,⟨ha.1,u⟩,⟨hb.1,v⟩,⟨hc.1,w⟩,Ne.symm hb.2.1,
      Ne.symm hc.2.1,Ne.symm hc.2.2⟩
  · intro h i j x y d
    obtain ⟨a,b,c,ha,hb,hc,ab,ac,bc⟩ := h x y d
    by_cases l : a = i ∨ a = j
    · by_cases m : b = i ∨ b = j
      · have r : c ≠ i ∧ c ≠ j := by
          rcases l with l|l <;> rcases m with m|m
          · exact False.elim (ab (l.trans m.symm))
          · exact ⟨fun e => ac (l.trans e.symm),fun e => bc (m.trans e.symm)⟩
          · exact ⟨fun e => bc (m.trans e.symm),fun e => ac (l.trans e.symm)⟩
          · exact False.elim (ab (l.trans m.symm))
        exact ⟨c,⟨hc.1,r⟩,hc.2⟩
      · exact ⟨b,⟨hb.1,fun e => m (Or.inl e),fun e => m (Or.inr e)⟩,hb.2⟩
    · exact ⟨a,⟨ha.1,fun e => l (Or.inl e),fun e => l (Or.inr e)⟩,ha.2⟩

theorem simultaneous :
    (∀ i : Bool, Covers (fun (x y : Bool) => x ≠ y) (fun _ _ => True) (fun j => j ≠ i)) ∧
    ¬ Covers (fun (x y : Bool) => x ≠ y) (fun _ _ => True)
      (Survives (fun _ => True) false true) := by
  constructor
  · intro i x y _
    cases i
    · exact ⟨true,by decide,trivial,trivial⟩
    · exact ⟨false,by decide,trivial,trivial⟩
  · intro h
    obtain ⟨j,p,_⟩ := h false true (by decide)
    cases j with
    | false => exact p.2.1 rfl
    | true => exact p.2.2 rfl

#print axioms localSite
#print axioms possible
#print axioms handoff
#print axioms commonRefinement
#print axioms doubleIff
#print axioms simultaneous
end R85CF
