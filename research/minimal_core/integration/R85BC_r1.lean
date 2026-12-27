import Init
namespace R85BC

variable {I X Y : Type}

def Agrees (U : I → X → Prop) (s : I → X → Y) : Prop :=
  ∀ i j x, U i x → U j x → s i x = s j x

def Restricts (U : I → X → Prop) (s : I → X → Y) (g : X → Y) : Prop :=
  ∀ i x, U i x → g x = s i x

def Exclusive (U : I → X → Prop) (s : I → X → Y) : Prop :=
  ∀ i j x y, U i x → U j y → s i x = s j y → x = y

theorem overlap {U : I → X → Prop} {s : I → X → Y} {g : X → Y}
    (r : Restricts U s g) : Agrees U s :=
  fun i j x a b => (r i x a).symm.trans (r j x b)

theorem glueUnique (U : I → X → Prop) (s : I → X → Y)
    (cover : ∀ x, ∃ i, U i x) :
    Agrees U s ↔ ∃ g, Restricts U s g ∧ ∀ h, Restricts U s h → h = g := by
  constructor
  · intro a
    let pick := fun x => Classical.choose (cover x)
    have inside : ∀ x, U (pick x) x := fun x => Classical.choose_spec (cover x)
    refine ⟨fun x => s (pick x) x, ?_, ?_⟩
    · exact fun i x hx => a (pick x) i x (inside x) hx
    · intro h r
      exact funext (fun x => r (pick x) x (inside x))
  · rintro ⟨g, r, _⟩
    exact overlap r

theorem noGlue {U : I → X → Prop} {s : I → X → Y}
    {i j : I} {x : X} (a : U i x) (b : U j x) (d : s i x ≠ s j x) :
    ¬ ∃ g, Restricts U s g := by
  rintro ⟨g, r⟩
  exact d (overlap r i j x a b)

theorem capacity {U : I → X → Prop} {s : I → X → Y} {g : X → Y}
    (cover : ∀ x, ∃ i, U i x) (r : Restricts U s g) :
    Exclusive U s ↔ ∀ x y, g x = g y → x = y := by
  constructor
  · intro e x y h
    obtain ⟨i, a⟩ := cover x
    obtain ⟨j, b⟩ := cover y
    exact e i j x y a b ((r i x a).symm.trans (h.trans (r j y b)))
  · intro e i j x y a b h
    exact e x y ((r i x a).trans (h.trans (r j y b).symm))

theorem eligible {U : I → X → Prop} {s : I → X → Y} {g : X → Y}
    (cover : ∀ x, ∃ i, U i x) (r : Restricts U s g)
    (ok : X → Y → Prop) (each : ∀ i x, U i x → ok x (s i x)) :
    ∀ x, ok x (g x) := by
  intro x
  obtain ⟨i, a⟩ := cover x
  rw [r i x a]
  exact each i x a

theorem protectedPlan (U : I → X → Prop) (s : I → X → Y)
    (cover : ∀ x, ∃ i, U i x) (ok : X → Y → Prop)
    (each : ∀ i x, U i x → ok x (s i x)) :
    (Agrees U s ∧ Exclusive U s) ↔
    ∃ g, Restricts U s g ∧ (∀ x, ok x (g x)) ∧ (∀ x y, g x = g y → x = y) := by
  constructor
  · rintro ⟨a, e⟩
    obtain ⟨g, r, _⟩ := (glueUnique U s cover).mp a
    exact ⟨g, r, eligible cover r ok each, (capacity cover r).mp e⟩
  · rintro ⟨g, r, _, h⟩
    exact ⟨overlap r, (capacity cover r).mpr h⟩

def applyPatch (p : X → Option Y) (g : X → Y) (x : X) : Y :=
  match p x with
  | none => g x
  | some v => v

theorem commute (p q : X → Option Y) (g : X → Y)
    (apart : ∀ x, p x = none ∨ q x = none) :
    applyPatch p (applyPatch q g) = applyPatch q (applyPatch p g) := by
  funext x
  cases apart x with
  | inl h => simp [applyPatch, h]
  | inr h => simp [applyPatch, h]

def commit (valid : Bool) (current staged : Y) := if valid then staged else current

theorem abortSafe (current staged : Y) : commit false current staged = current := rfl

end R85BC
#print axioms R85BC.overlap
#print axioms R85BC.glueUnique
#print axioms R85BC.noGlue
#print axioms R85BC.capacity
#print axioms R85BC.eligible
#print axioms R85BC.protectedPlan
#print axioms R85BC.commute
#print axioms R85BC.abortSafe
