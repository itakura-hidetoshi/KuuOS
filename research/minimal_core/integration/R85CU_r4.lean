import R85CT
import R85CTActions
namespace R85CU
variable {X Y Z A I : Type}
def extra (s : I → X → Bool) (B : I → Prop) (x : X) : Subtype B → Bool :=
  fun i => s i.val x

theorem hitIff (f : X → Y) (a : X → A) (s : I → X → Bool) (B : I → Prop) (d₀ : A) :
    (∃ d : Y × (Subtype B → Bool) → A, ∀ x, d (f x, extra s B x) = a x) ↔
      ∀ x y, f x = f y → a x ≠ a y → ∃ i, B i ∧ s i x ≠ s i y := by
  classical
  rw [R85CT.sideInfo f a (extra s B) d₀]
  constructor
  · intro h x y same ne
    apply Classical.byContradiction
    intro fail
    apply h x y same ne
    funext i
    exact Classical.byContradiction (fun e => fail ⟨i.val,i.property,e⟩)
  · intro h x y same ne eq
    obtain ⟨i,u,v⟩ := h x y same ne
    exact v (congrFun eq ⟨i,u⟩)

theorem preserveAll (f : X → Y) (g : X → Z) :
    (∀ a : X → Bool, (∃ d : Y → Bool, ∀ x, d (f x) = a x) →
      ∃ r : Z → Bool, ∀ x, r (g x) = a x) ↔ ∀ x y, g x = g y → f x = f y := by
  classical
  constructor
  · intro h x y e
    let mark : Y → Bool := fun t => decide (t = f x)
    obtain ⟨r,hr⟩ := h (fun t => mark (f t)) ⟨mark,fun _ => rfl⟩
    have m : mark (f y) = mark (f x) :=
      (hr y).symm.trans ((congrArg r e.symm).trans (hr x))
    simpa [mark,eq_comm] using m
  · rintro h a ⟨d,hd⟩
    apply (R85CT.descends g a false).mpr
    exact fun x y e => (hd x).symm.trans ((congrArg d (h x y e)).trans (hd y))

theorem cascade (f : X → Y) (g : X → Z) (k : X → I)
    (p : ∀ x y, g x = g y → f x = f y)
    (q : ∀ x y, k x = k y → g x = g y) :
    ∀ x y, k x = k y → f x = f y :=
  fun x y e => p x y (q x y e)

theorem restricted (f : X → Y) (g : X → Z) (a : X → A) (fallback : A)
    (old : ∃ d : Y → A, ∀ x, d (f x) = a x)
    (retain : ∀ x y, g x = g y → f x = f y) :
    ∃ d : Z → A, ∀ x, d (g x) = a x := by
  obtain ⟨d,h⟩ := old
  exact (R85CT.descends g a fallback).mpr (fun x y e =>
    (h x).symm.trans ((congrArg d (retain x y e)).trans (h y)))

-- Sections of the constant action family on overlapping patches.
theorem glue (U : I → X → Prop) (cover : ∀ x, ∃ i, U i x)
    (f : X → Y) (ok : X → A → Prop) (localAct : I → Y → A) (fallback : A)
    (safe : ∀ i x, U i x → ok x (localAct i (f x)))
    (agree : ∀ i j x y, U i x → U j y → f x = f y →
      localAct i (f x) = localAct j (f y)) :
    ∃ d : Y → A, ∀ x, ok x (d (f x)) := by
  apply (R85CT.Actions.feasible f ok fallback).mpr
  rintro y ⟨x,rfl⟩
  obtain ⟨i,h⟩ := cover x
  refine ⟨localAct i (f x),?_⟩
  intro z e
  obtain ⟨j,k⟩ := cover z
  rw [agree i j x z h k e.symm]
  exact safe j z k

theorem arity (B : A → Prop) :
    (∃ a : A, ∀ x, B x → a ≠ x) ↔ ∃ x, ¬ B x := by
  constructor
  · rintro ⟨a,h⟩
    exact ⟨a,fun ha => h a ha rfl⟩
  · rintro ⟨a,h⟩
    exact ⟨a,fun x hx e => h (e.symm ▸ hx)⟩

theorem noGreatest :
    ¬ ∃ B : Bool → Prop, (∃ d : Unit → Bool, ∀ x, B x → d () = x) ∧
      ∀ C : Bool → Prop, (∃ d : Unit → Bool, ∀ x, C x → d () = x) → ∀ x, C x → B x := by
  rintro ⟨B,⟨d,h⟩,big⟩
  have all (x : Bool) : B x :=
    big (fun t => x = t) ⟨fun _ => x,fun _ eq => eq⟩ x rfl
  have bad := (h true (all true)).symm.trans (h false (all false))
  contradiction

-- Only policies able to read their own announced bit are quantified.
theorem diagonal (acts : X → Option Bool → Bool) (predict : X → Option Bool)
    (safe : ∀ x b, predict x = some b → acts x (some b) = b)
    (self : X) (flip : ∀ b, acts self (some b) = !b) : predict self = none := by
  cases e : predict self with
  | none => rfl
  | some b =>
    have h := (flip b).symm.trans (safe self b e)
    cases b <;> contradiction

theorem selfIff (f : X → Y) (response : X → Bool → Bool) :
    (∃ predict : Y → Bool, ∀ x, response x (predict (f x)) = predict (f x)) ↔
    ∀ y, (∃ x, f x = y) → ∃ b, ∀ x, f x = y → response x b = b :=
  R85CT.Actions.feasible f (fun x b => response x b = b) false

theorem diagonalTotal (run : X → X → Bool)
    (closed : ∀ p : X → Bool, ∃ code, ∀ x, run code x = p x) : False := by
  obtain ⟨b,h⟩ := closed (fun x => !(run x x))
  have e := h b
  cases q : run b b <;> rw [q] at e <;> contradiction
#print axioms hitIff
#print axioms preserveAll
#print axioms cascade
#print axioms restricted
#print axioms glue
#print axioms arity
#print axioms noGreatest
#print axioms diagonal
#print axioms selfIff
#print axioms diagonalTotal
end R85CU
