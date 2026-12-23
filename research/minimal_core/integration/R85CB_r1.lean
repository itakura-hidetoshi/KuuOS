import R85CA
namespace R85CB
open R85BE
variable {X A Y M : Type} (R : X → A → Y) (B C D : A → Prop)

abbrev Q (P : A → Prop) := Quotient (W R P)
def Valid (f : Q R B → Q R C) :=
  ∀ x, f (Quotient.mk (W R B) x) = Quotient.mk (W R C) x

def Allows := ∀ a, C a → R85CA.safe R (W R B).r a

theorem transportIff :
    Allows R B C ↔ ∃ f : Q R B → Q R C, Valid R B C f ∧
      ∀ g : Q R B → Q R C, Valid R B C g → g = f := by
  unfold Allows
  rw [R85CA.polarity]
  constructor
  · intro h
    exact universal R B (Quotient.mk (W R C))
      (fun x y e => Quotient.sound (h x y ((kernel R B x y).mpr e)))
  · rintro ⟨f,h,_⟩ x y e
    apply Quotient.exact
    exact (h x).symm.trans ((congrArg f (Quotient.sound e)).trans (h y))

theorem comp {f : Q R B → Q R C} {g : Q R C → Q R D}
    (hf : Valid R B C f) (hg : Valid R C D g) :
    Valid R B D (g ∘ f) := by
  intro x
  exact (congrArg g (hf x)).trans (hg x)

theorem agree {f g : Q R B → Q R C}
    (hf : Valid R B C f) (hg : Valid R B C g) : f = g := by
  funext z
  exact Quotient.inductionOn z (fun x => (hf x).trans (hg x).symm)

theorem roundTrip {f : Q R B → Q R C} {g : Q R C → Q R B}
    (hf : Valid R B C f) (hg : Valid R C B g) : g ∘ f = id :=
  agree R B B (comp R B C B hf hg) (fun _ => rfl)

theorem agreesWithForget (i : ∀ a, C a → B a)
    {f : Q R B → Q R C} (hf : Valid R B C f) : f = project R C i :=
  agree R B C hf (fun _ => rfl)

def Split (x y : X) := (W R B).r x y ∧ ¬ (W R C).r x y

theorem separateIff (m : X → M) :
    R85BH.Safe (profile R B) (profile R C) m ↔
      ∀ x y, Split R B C x y → m x ≠ m y := by
  constructor
  · rintro h x y ⟨b,c⟩ e
    exact c ((kernel R C x y).mpr (h x y (Prod.ext ((kernel R B x y).mp b) e)))
  · intro h x y e
    apply (kernel R C x y).mp
    apply Classical.byContradiction
    intro n
    exact h x y ⟨(kernel R B x y).mpr (congrArg Prod.fst e),n⟩ (congrArg Prod.snd e)

theorem capacityIff :
    (∃ m : X → M, ∀ x y, Split R B C x y → m x ≠ m y) ↔
    ∀ b, ∃ enc : R85BH.Fiber (profile R B) (profile R C) b → M,
      ∀ u v, enc u = enc v → u = v := by
  rw [← R85BH.minimum]
  constructor
  · rintro ⟨m,h⟩
    exact ⟨m,(separateIff R B C m).mpr h⟩
  · rintro ⟨m,h⟩
    exact ⟨m,(separateIff R B C m).mp h⟩

theorem localSplit {I : Type} (P : I → A → Prop) (x y : X) :
    Split R B (fun a => ∃ i, P i a) x y ↔ ∃ i, Split R B (P i) x y := by
  constructor
  · rintro ⟨b,n⟩
    apply Classical.byContradiction
    intro h
    apply n
    rintro a ⟨i,p⟩
    apply Classical.byContradiction
    exact fun e => h ⟨i,b,fun w => e (w a p)⟩
  · rintro ⟨i,b,n⟩
    exact ⟨b,fun w => n (fun a p => w a ⟨i,p⟩)⟩

#print axioms transportIff
#print axioms comp
#print axioms agree
#print axioms roundTrip
#print axioms agreesWithForget
#print axioms separateIff
#print axioms capacityIff
#print axioms localSplit
end R85CB
