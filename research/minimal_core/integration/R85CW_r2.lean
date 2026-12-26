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
#print axioms cvNoRecovery
#print axioms allHeights
#print axioms higherNoGo
#print axioms splice
#print axioms classify
#print axioms delayedCycle
#print axioms constantReset
#print axioms noEnergyClaim
end R85CW