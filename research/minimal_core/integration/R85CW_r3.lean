import R85CV
namespace R85CW

variable {X Y A I : Type}

-- The F3 eliminator, with its two propositions generalized.
theorem cvNoRecovery {P Q : Prop} {Y : Type} (f : Bool → Y)
    (eq : f false = f true) (h : P ∧ ¬ Q) :
    ¬ ∃ d : Y → Prop, ∀ b : Bool, d (f b) = (if b then P else Q) := by
  rintro ⟨d,k⟩
  exact h.2 (((k false).symm.trans ((congrArg d eq).trans (k true))).mpr h.1)


structure Tower where
  Core : Nat → Type
  Ext : Nat → Type
  up : ∀ n, Ext n → Ext (n+1)
  back : ∀ n, Core (n+1) → Core n

theorem allHeights (T : Tower) (base : Nat)
    (h : Nonempty (T.Ext base) ∧ ¬ Nonempty (T.Core base)) (k : Nat) :
    Nonempty (T.Ext (base+k)) ∧ ¬ Nonempty (T.Core (base+k)) := by
  induction k with
  | zero => exact h
  | succ k ih =>
    obtain ⟨⟨x⟩,n⟩ := ih
    refine ⟨⟨T.up _ x⟩,?_⟩
    rintro ⟨e⟩
    exact n ⟨T.back _ e⟩

theorem higherNoGo (T : Tower)
    (h : Nonempty (T.Ext 13) ∧ ¬ Nonempty (T.Core 13)) (k : Nat)
    (f : Bool → Y) (eq : f false = f true) :
    ¬ ∃ d : Y → Prop, ∀ b : Bool, d (f b) =
      (if b then Nonempty (T.Ext (13+k)) else Nonempty (T.Core (13+k))) :=
  cvNoRecovery f eq (allHeights T 13 h k)

def period (r : List (Bool → Bool)) (x : Bool) :=
  r.foldl (fun b f => f b) x

theorem splice (r s : List (Bool → Bool)) (x : Bool) :
    period (r ++ s) x = period s (period r x) := by
  simp [period,List.foldl_append]

theorem classify (r : List (Bool → Bool)) :
    (∀ b, period r b = b) ∨ (∀ b, period r b = !b) ∨
    ∃ c, ∀ b, period r b = c := by
  generalize period r = f
  cases h : f false <;> cases k : f true
  · exact Or.inr (Or.inr ⟨false,by intro b; cases b <;> assumption⟩)
  · exact Or.inl (by intro b; cases b <;> assumption)
  · exact Or.inr (Or.inl (by intro b; cases b <;> assumption))
  · exact Or.inr (Or.inr ⟨true,by intro b; cases b <;> assumption⟩)

theorem delayedCycle (x : Nat → Bool) (d : Nat) (r : List (Bool → Bool))
    (law : ∀ t, x (t+d) = period r (x t)) (none : ¬ ∃ b, period r b = b) (t : Nat) :
    x (t+d) ≠ x t ∧ x (t+d+d) = x t := by
  rw [law (t+d),law t]
  exact R85CV.delayed (period r) (x t) none

theorem constantReset (r s : List (Bool → Bool)) (c x : Bool) :
    period (r ++ ((fun _ => c) :: s)) x = period s c := by
  rw [splice]
  rfl

theorem noEnergyClaim (net : Nat → Bool) (a b : Nat) (different : net a ≠ net b) :
    ¬ ∃ d : Unit → Bool, ∀ cost, d () = net cost :=
  R85CT.noGo (fun _ => ()) net a b rfl different id

def block (r : Nat → Bool → Bool) (d : Nat) (t : Nat) : Nat → List (Bool → Bool)
  | 0 => []
  | n+1 => block r d t n ++ [r (t+n*d)]

theorem blockLaw (x : Nat → Bool) (r : Nat → Bool → Bool) (d : Nat)
    (h : ∀ t, x (t+d) = r t (x t)) (t n : Nat) :
    x (t+n*d) = period (block r d t n) (x t) := by
  induction n with
  | zero => simp [block,period]
  | succ n ih =>
    rw [Nat.succ_mul,← Nat.add_assoc,h,ih,block,splice]
    rfl

theorem periodicBlock (r : Nat → Bool → Bool) (p d : Nat)
    (h : ∀ t, r (t+p) = r t) (t n : Nat) :
    block r d (t+p*d) n = block r d t n := by
  have shift : ∀ a k, r (a+p*k) = r a := by
    intro a k
    induction k with
    | zero => simp
    | succ k ih => rw [Nat.mul_succ,← Nat.add_assoc,h,ih]
  induction n with
  | zero => rfl
  | succ n ih =>
    rw [block,block r d t (n+1),ih,Nat.add_right_comm t (p*d) (n*d),shift]

theorem returnBound (x : Nat → Bool) (r : Nat → Bool → Bool) (p d : Nat)
    (h : ∀ t, x (t+d) = r t (x t)) (hp : ∀ t, r (t+p) = r t) (t : Nat) :
    x (t+p*d+p*d+p*d) = x (t+p*d) := by
  have tri : ∀ (f : Bool → Bool) b, f (f (f b)) = f b := by
    intro f b
    cases a : f false <;> cases k : f true <;> cases b <;> simp [a,k]
  rw [blockLaw x r d h (t+p*d+p*d) p,blockLaw x r d h (t+p*d) p,
    blockLaw x r d h t p,periodicBlock r p d hp (t+p*d),periodicBlock r p d hp t]
  exact tri _ _

#print axioms cvNoRecovery
#print axioms allHeights
#print axioms higherNoGo
#print axioms splice
#print axioms classify
#print axioms delayedCycle
#print axioms constantReset
#print axioms noEnergyClaim
#print axioms blockLaw
#print axioms periodicBlock
#print axioms returnBound
end R85CW