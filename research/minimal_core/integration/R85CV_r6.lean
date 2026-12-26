import R85CU
import R85CUGuards
namespace R85CV
variable {X Y A I : Type}

theorem patchIff (U : I → X → Prop) (cover : ∀ x, ∃ i, U i x)
    (f : X → Y) (d : I → Y → A) (fallback : A) :
    (∃ g : Y → A, ∀ i x, U i x → g (f x) = d i (f x)) ↔
    ∀ i j x y, U i x → U j y → f x = f y → d i (f x) = d j (f y) := by
  constructor
  · rintro ⟨g,h⟩ i j x y a b e
    exact (h i x a).symm.trans ((congrArg g e).trans (h j y b))
  · intro h
    obtain ⟨g,hg⟩ := R85CU.glue U cover f (fun x a => ∀ j, U j x → a = d j (f x))
      d fallback (fun i x hi j hj => h i j x x hi hj rfl) h
    exact ⟨g,fun i x => hg x i⟩

def alert (f : X → Y) (a : X → A) (i : A) : Prop :=
  ∃ x y, f x = f y ∧ a x = i ∧ a x ≠ a y

def sensor [DecidableEq A] (a : X → A) (i : A) (x : X) := decide (a x = i)

theorem generate [DecidableEq A] (f : X → Y) (a : X → A) (z : A) :
    ∃ d : Y × (Subtype (alert f a) → Bool) → A,
      ∀ x, d (f x, R85CU.extra (sensor a) (alert f a) x) = a x := by
  apply (R85CU.hitIff f a (sensor a) (alert f a) z).mpr
  intro x y e n
  exact ⟨a x,⟨x,y,e,rfl,n⟩,by simp [sensor, Ne.symm n]⟩

def gate (s i l benefit expense : Nat) : Bool :=
  let k := R85CU.Guards.key s i l
  (!k.1) && k.2 && decide (expense < benefit)

theorem authorized (s i l g c : Nat) :
    gate s i l g c = true ↔ s ≠ 3 ∧ i = l ∧ c < g := by
  simp [gate, R85CU.Guards.key, and_assoc]

theorem revoked (s i l g c : Nat) (h : i ≠ l) : gate s i l g c = false := by
  simp [gate,R85CU.Guards.key,h]

def intervention (v : Bool) (b : Bool) := if v then b else !b
def blocked (v : Bool) : Prop := ¬ ∃ b, intervention v b = b

theorem secondOrder (v : Bool) : blocked v ↔ (!v) = true := by
  unfold blocked intervention
  cases v <;> decide

theorem abstain (p : Unit → Option Bool)
    (correct : ∀ v, p () = some v → (blocked v ↔ v = true)) : p () = none := by
  apply R85CU.diagonal (fun _ b => !(b.getD false)) p _ () (fun _ => rfl)
  intro x v h
  have t := (secondOrder v).symm.trans (correct v h)
  change (!v) = v
  cases v <;> simp at t

theorem delayed (r : Bool → Bool) (x : Bool) (h : ¬ ∃ y, r y = y) :
    r x ≠ x ∧ r (r x) = x := by
  have a : ∀ y, r y = !y := by
    intro y
    have n : r y ≠ y := fun e => h ⟨y,e⟩
    revert n
    generalize r y = b
    cases y <;> cases b <;> decide
  exact ⟨fun e => h ⟨x,e⟩,by rw [a,a]; exact R85CU.Guards.delayedFlip x⟩
#print axioms patchIff
#print axioms generate
#print axioms authorized
#print axioms revoked
#print axioms secondOrder
#print axioms abstain
#print axioms delayed
end R85CV