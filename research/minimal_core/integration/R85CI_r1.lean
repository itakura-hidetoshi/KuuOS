import R85CH
open R85CG R85CH R85BE R85CB R85CE
namespace R85CI
variable {I X A Y : Type}

def Pinned (E F : I → I → Prop) :=
  ∀ i j, E i j → ¬ F i j → ∃ k, F i k ∧ F k j

theorem localRepair (E F : I → I → Prop) (cert : Pinned E F) : Detours E F := by
  intro i j e n
  obtain ⟨k,a,b⟩ := cert i j e n
  exact .step a (.step b (.stay _))

theorem protectedViews (E F : I → I → Prop) (inc : ∀ i j, F i j → E i j)
    (cert : Pinned E F) : ∀ P i, Visible E P i = Visible F P i :=
  (allVisibleIff E F inc).mpr (localRepair E F cert)

def joinView (u v : I → Prop) : I → Prop := fun i => u i ∨ v i
theorem reorder (u v w : I → Prop) :
    joinView (joinView u v) w = joinView (joinView u w) v := by
  funext i
  apply propext
  constructor
  · rintro ((a|b)|c)
    · exact Or.inl (Or.inl a)
    · exact Or.inr b
    · exact Or.inl (Or.inr c)
  · rintro ((a|b)|c)
    · exact Or.inl (Or.inl a)
    · exact Or.inr b
    · exact Or.inl (Or.inr c)
theorem replay (u v : I → Prop) :
    joinView (joinView u v) v = joinView u v := by
  funext i
  exact propext ⟨fun h => h.elim id Or.inr, Or.inl⟩

def receive (n m : Nat) (u v : I → Prop) :=
  if n < m then (m,joinView u v) else (n,u)

theorem oldIgnored (n m : Nat) (u v : I → Prop) (old : m ≤ n) :
    receive n m u v = (n,u) := if_neg (Nat.not_lt.mpr old)

theorem newerSubsumes (n m k : Nat) (u v w : I → Prop) (a : n < m) (b : m < k)
    (grows : sub v w) :
    receive m k (receive n m u v).2 w = receive n k u w := by
  simp only [receive, if_pos a, if_pos b, if_pos (Nat.lt_trans a b)]
  apply congrArg (Prod.mk k)
  funext i
  exact propext ⟨fun h => h.elim (fun s => s.elim Or.inl (fun t => Or.inr (grows i t))) Or.inr,
    fun h => h.elim (fun t => Or.inl (Or.inl t)) Or.inr⟩

variable (R : X → A → Y) (B C L : A → Prop)
def demand (x y : X) := ¬ (W R B).r x y

theorem more (i : sub B C) (x y : X) : demand R B x y → demand R C x y :=
  fun h e => h (forget R B i x y e)

theorem lost (i : sub B C) (x y : X) (b : (W R B).r x y) (c : demand R C x y) :
    ∃ u v : Q R C, u ≠ v ∧ project R B i u = project R B i v :=
  ⟨Quotient.mk _ x, Quotient.mk _ y,fun e => c (Quotient.exact e),(show Quotient.mk (W R B) x = Quotient.mk (W R B) y from Quotient.sound b)⟩

abbrev Data := Global (demand R B) (Q R B)
def lower (i : sub B C) (f : Data R C) : Data R B :=
  fun x y d => project R B i (f x y (more R B C i x y d))

theorem lowerId (f : Data R B) : lower R B B (fun _ a => a) f = f := by
  funext x y d
  exact projectId R B (f x y d)

theorem lowerComp (i : sub B C) (j : sub C L) (f : Data R L) :
    lower R B C i (lower R C L j f) = lower R B L (fun a h => j a (i a h)) f := by
  funext x y d
  exact (projectComp R B i j (f x y (more R C L j x y (more R B C i x y d)))).symm

#print axioms localRepair
#print axioms protectedViews
#print axioms reorder
#print axioms replay
#print axioms oldIgnored
#print axioms newerSubsumes
#print axioms more
#print axioms lost
#print axioms lowerId
#print axioms lowerComp
end R85CI
